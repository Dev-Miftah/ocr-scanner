abstract final class AppRoutes {
  static const library = '/';
  static const settings = '/settings';
  static const about = '/settings/about';
  static const quickOcr = '/ocr';
  static const languages = '/languages';
  static const scan = '/scan';
  static const editor = '/editor';
  static const crop = '/editor/crop';
  static const document = '/document';

  static String documentPath(String id) => '$document/$id';
}
