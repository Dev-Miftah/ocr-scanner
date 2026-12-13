import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/core/errors/app_failure.dart';
import 'package:ocr_scanner/core/errors/error_reporter.dart';
import 'package:ocr_scanner/core/l10n/l10n.dart';
import 'package:ocr_scanner/core/widgets/failure_view.dart';
import 'package:ocr_scanner/core/widgets/quad_overlay_painter.dart';
import 'package:ocr_scanner/features/scanner/data/live_edge_detector.dart';
import 'package:ocr_scanner/features/scanner/domain/auto_capture_tracker.dart';
import 'package:ocr_scanner/features/scanner/presentation/scan_session_controller.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_controller.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const new({this.returnToEditor = false, super.key});

  // Opened from the editor to add pages: finishing pops back instead of opening a new editor.
  final bool returnToEditor;

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
  static const List<FlashMode> _flashModes = [
    FlashMode.off,
    FlashMode.auto,
    FlashMode.always,
    FlashMode.torch,
  ];

  final _detector = LiveEdgeDetector();
  final _tracker = AutoCaptureTracker();

  CameraController? _controller;
  AppFailure? _failure;
  Quad? _liveQuad;
  var _sensorTurns = 0;
  FlashMode _flash = FlashMode.off;
  var _capturing = false;
  var _shutterFlash = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The outline is mapped from sensor to portrait coordinates; keep the UI portrait.
    unawaited(SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
    unawaited(_open());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(SystemChrome.setPreferredOrientations(const []));
    unawaited(_controller?.dispose());
    _detector.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive && controller != null) {
      _controller = null;
      unawaited(controller.dispose());
      setState(() {});
    } else if (state == AppLifecycleState.resumed && controller == null && _failure == null) {
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw const CameraUnavailableFailure();
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      await _applyFlash(controller, _flash);
      _sensorTurns = camera.sensorOrientation ~/ 90;
      setState(() {
        _controller = controller;
        _failure = null;
      });
      await controller.startImageStream(_onFrame);
    } on CameraException catch (e, stack) {
      reportError(e, stack, context: 'while opening the camera');
      if (!mounted) return;
      setState(() {
        _failure = e.code.startsWith('CameraAccess')
            ? const CameraPermissionFailure()
            : UnexpectedFailure(e.description ?? e.code);
      });
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  void _onFrame(CameraImage image) {
    if (_detector.isBusy || _capturing) return;
    final luminance = image.planes.first;
    unawaited(
      _detector
          .detect((
            plane: luminance.bytes,
            width: image.width,
            height: image.height,
            rowStride: luminance.bytesPerRow,
          ))
          .then(_onOutline),
    );
  }

  void _onOutline(Quad? sensorQuad) {
    if (!mounted || _capturing) return;
    final quad = sensorQuad?.rotated(_sensorTurns);
    final previous = _liveQuad;
    // Smooth jitter between frames without lagging behind real movement.
    setState(() => _liveQuad = quad == null || previous == null ? quad : previous.lerp(quad, 0.6));
    if (ref.read(settingsControllerProvider).autoCapture && _tracker.update(quad)) {
      unawaited(_capture());
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (_capturing || controller == null || !controller.value.isInitialized) return;
    final hint = _liveQuad;
    setState(() => _capturing = true);
    try {
      if (controller.value.isStreamingImages) await controller.stopImageStream();
      final photo = await controller.takePicture();
      unawaited(HapticFeedback.mediumImpact());
      _flashShutter();
      unawaited(
        ref.read(scanSessionControllerProvider.notifier).addCapture(photo.path, hint: hint),
      );
    } on CameraException catch (e, stack) {
      reportError(e, stack, context: 'while taking a photo');
      if (mounted) context.showFailure(UnexpectedFailure(e.description ?? e.code));
    } finally {
      if (mounted) setState(() => _capturing = false);
      if (identical(controller, _controller) && !controller.value.isStreamingImages) {
        await controller.startImageStream(_onFrame);
      }
    }
  }

  void _flashShutter() {
    setState(() => _shutterFlash = true);
    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _shutterFlash = false);
    });
  }

  Future<void> _cycleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next = _flashModes[(_flashModes.indexOf(_flash) + 1) % _flashModes.length];
    await _applyFlash(controller, next);
    if (mounted) setState(() => _flash = next);
  }

  // Devices without a flash unit throw; the button then simply has no effect.
  static Future<void> _applyFlash(CameraController controller, FlashMode mode) async {
    try {
      await controller.setFlashMode(mode);
    } on CameraException {
      return;
    }
  }

  void _finish() {
    final session = ref.read(scanSessionControllerProvider);
    if (widget.returnToEditor || (session.pages.isEmpty && !session.isBusy)) {
      context.pop();
    } else {
      context.pushReplacement(AppRoutes.editor);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(scanSessionControllerProvider);
    final autoCapture = ref.watch(settingsControllerProvider.select((s) => s.autoCapture));
    final hasCaptures = session.pages.isNotEmpty || session.isBusy;

    return PopScope(
      // Never drop captured pages silently: leaving goes to the editor instead.
      canPop: widget.returnToEditor || !hasCaptures,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(
                flash: _flash,
                autoCapture: autoCapture,
                enabled: _controller != null,
                onClose: () => Navigator.maybePop(context),
                onFlash: _cycleFlash,
                onAutoCapture: () {
                  _tracker.reset();
                  unawaited(
                    ref
                        .read(settingsControllerProvider.notifier)
                        .setAutoCapture(enabled: !autoCapture),
                  );
                },
              ),
              Expanded(child: _buildPreview(context)),
              SizedBox(
                height: 28,
                child: autoCapture && _controller != null
                    ? Text(
                        _liveQuad == null ? l10n.cameraLooking : l10n.cameraHoldSteady,
                        style: const TextStyle(color: Colors.white70),
                      )
                    : null,
              ),
              _BottomBar(
                pageCount: session.pages.length,
                lastPagePath: session.pages.lastOrNull?.sourcePath,
                processing: session.isBusy,
                capturing: _capturing,
                captureProgress: autoCapture ? _tracker.progress : null,
                onCapture: _controller == null ? null : _capture,
                onDone: hasCaptures ? _finish : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final failure = _failure;
    if (failure != null) {
      return Theme(
        data: ThemeData.dark(),
        child: FailureView(
          failure: failure,
          onRetry: failure is CameraUnavailableFailure
              ? null
              : () {
                  setState(() => _failure = null);
                  unawaited(_open());
                },
        ),
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: AspectRatio(
        aspectRatio: 1 / controller.value.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(controller),
            CustomPaint(
              painter: QuadOverlayPainter(
                quad: _liveQuad,
                color: Theme.of(context).colorScheme.primaryContainer,
                scrim: const Color(0x33000000),
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _shutterFlash ? 0.8 : 0,
                duration: const Duration(milliseconds: 80),
                child: const ColoredBox(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({
    required this.flash,
    required this.autoCapture,
    required this.enabled,
    required this.onClose,
    required this.onFlash,
    required this.onAutoCapture,
  });

  final FlashMode flash;
  final bool autoCapture;
  final bool enabled;
  final VoidCallback onClose;
  final VoidCallback onFlash;
  final VoidCallback onAutoCapture;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, label) = switch (flash) {
      FlashMode.off => (AppIcons.flashOff, l10n.cameraFlashOff),
      FlashMode.auto => (AppIcons.flashAuto, l10n.cameraFlashAuto),
      FlashMode.always => (AppIcons.flashOn, l10n.cameraFlashOn),
      FlashMode.torch => (AppIcons.torch, l10n.cameraTorch),
    };
    return IconTheme(
      data: const IconThemeData(color: Colors.white),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            icon: const Icon(AppIcons.close),
            onPressed: onClose,
          ),
          const Spacer(),
          IconButton(tooltip: label, icon: Icon(icon), onPressed: enabled ? onFlash : null),
          IconButton(
            tooltip: l10n.cameraAutoCapture,
            isSelected: autoCapture,
            icon: const Icon(AppIcons.autoCaptureOff),
            selectedIcon: const Icon(AppIcons.autoCaptureOn),
            onPressed: onAutoCapture,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const new({
    required this.pageCount,
    required this.lastPagePath,
    required this.processing,
    required this.capturing,
    required this.captureProgress,
    required this.onCapture,
    required this.onDone,
  });

  final int pageCount;
  final String? lastPagePath;
  final bool processing;
  final bool capturing;
  final double? captureProgress;
  final VoidCallback? onCapture;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final last = lastPagePath;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 56,
            child: last == null
                ? (processing ? const Center(child: CircularProgressIndicator()) : null)
                : Badge.count(
                    count: pageCount,
                    child: InkWell(
                      onTap: onDone,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(last),
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          cacheWidth: 168,
                        ),
                      ),
                    ),
                  ),
          ),
          const Spacer(),
          Semantics(
            button: true,
            label: l10n.cameraCapture,
            child: SizedBox.square(
              dimension: 80,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (captureProgress != null)
                    CircularProgressIndicator(
                      value: captureProgress,
                      strokeWidth: 4,
                      color: scheme.primaryContainer,
                      backgroundColor: Colors.white24,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Material(
                      shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 4)),
                      color: capturing ? Colors.white54 : Colors.white,
                      child: InkWell(customBorder: const CircleBorder(), onTap: onCapture),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 56,
            child: IconButton.filled(
              tooltip: l10n.actionDone,
              onPressed: onDone,
              icon: const Icon(AppIcons.check),
            ),
          ),
        ],
      ),
    );
  }
}
