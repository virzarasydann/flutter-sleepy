abstract final class RoutePaths {
  static const splash = '/splash';

  static const home = '/';
  static const about = '/about';
  static const packages = '/paket';
  static const templates = '/templates';
  static const templatePreview = '/templates/:id';
  static const photobooth = '/photobooth';

  static const photoboothResult = '/photobooth/result';
  static const sharedResult = '/hasil/:token';

  static const login = '/login';
  static const register = '/register';

  static const gallery = '/galeri';

  static const editor = '/editor';
  static const myTemplates = '/editor/templates';

  static const superAdmin = '/super-admin';
  static const users = '/super-admin/users';
  static const roles = '/super-admin/roles';
  static const menus = '/super-admin/menus';
  static const managePackages = '/super-admin/packages';
  static const manageTemplates = '/super-admin/templates';
  static const historyLog = '/super-admin/history-log';

  static String sharedResultFor(String token) => '/hasil/${Uri.encodeComponent(token)}';

  static String editorFor(String id) => Uri(path: editor, queryParameters: {'template': id}).toString();

  static String templatePreviewFor(String id) => '/templates/${Uri.encodeComponent(id)}';

  static String photoboothWithTemplate(String id) =>
      Uri(path: photobooth, queryParameters: {'template': id}).toString();
}
