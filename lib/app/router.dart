import 'package:go_router/go_router.dart';
import 'package:ocr_kit/ocr_kit.dart';
import 'package:ocr_scanner/app/routes.dart';
import 'package:ocr_scanner/features/editor/presentation/crop_screen.dart';
import 'package:ocr_scanner/features/editor/presentation/editor_screen.dart';
import 'package:ocr_scanner/features/languages/presentation/languages_screen.dart';
import 'package:ocr_scanner/features/library/presentation/document_screen.dart';
import 'package:ocr_scanner/features/library/presentation/library_screen.dart';
import 'package:ocr_scanner/features/ocr/presentation/quick_ocr_screen.dart';
import 'package:ocr_scanner/features/scanner/presentation/camera_screen.dart';
import 'package:ocr_scanner/features/settings/presentation/about_screen.dart';
import 'package:ocr_scanner/features/settings/presentation/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.library,
        builder: (_, _) => const LibraryScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (_, _) => const SettingsScreen(),
            routes: [GoRoute(path: 'about', builder: (_, _) => const AboutScreen())],
          ),
          GoRoute(path: 'languages', builder: (_, _) => const LanguagesScreen()),
          GoRoute(
            path: 'scan',
            builder: (_, state) => CameraScreen(returnToEditor: state.extra == true),
          ),
          GoRoute(
            path: 'editor',
            builder: (_, _) => const EditorScreen(),
            routes: [
              GoRoute(
                path: 'crop',
                builder: (_, state) => CropScreen(pageId: state.extra! as String),
              ),
            ],
          ),
          GoRoute(
            path: 'document/:id',
            builder: (_, state) => DocumentScreen(
              documentId: state.pathParameters['id']!,
              initialOsd: state.extra as OsdResult?,
            ),
          ),
          GoRoute(
            path: 'ocr',
            builder: (_, state) => QuickOcrScreen(imagePath: state.extra! as String),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
