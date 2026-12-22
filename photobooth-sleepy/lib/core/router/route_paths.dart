/// Path route mobile. Path menu web dari `GET /menus/me` dipetakan ke sini di Task 3.
abstract final class RoutePaths {
  /// Layar sementara selama sesi tersimpan dipulihkan lewat `GET /auth/me`.
  static const splash = '/splash';

  // Publik
  static const home = '/';
  static const about = '/about';
  static const packages = '/paket';
  static const templates = '/templates';
  static const templatePreview = '/templates/:id';
  static const photobooth = '/photobooth';

  /// Hasil composite setelah semua slot terisi (Task 6).
  static const photoboothResult = '/photobooth/result';
  static const sharedResult = '/hasil/:token';

  // Hanya untuk yang belum login
  static const login = '/login';
  static const register = '/register';

  // Wajib login
  static const gallery = '/galeri';

  // Admin dan Super Admin
  static const editor = '/editor';
  static const myTemplates = '/editor/templates';

  // Super Admin
  static const superAdmin = '/super-admin';
  static const users = '/super-admin/users';
  static const roles = '/super-admin/roles';
  static const menus = '/super-admin/menus';
  static const managePackages = '/super-admin/packages';
  static const manageTemplates = '/super-admin/templates';
  static const historyLog = '/super-admin/history-log';

  static String sharedResultFor(String token) => '/hasil/${Uri.encodeComponent(token)}';

  /// Editor untuk template yang sudah ada.
  static String editorFor(String id) => Uri(path: editor, queryParameters: {'template': id}).toString();

  static String templatePreviewFor(String id) => '/templates/${Uri.encodeComponent(id)}';

  /// Photobooth langsung dengan template terpilih; dibaca layar photobooth di Task 5.
  static String photoboothWithTemplate(String id) =>
      Uri(path: photobooth, queryParameters: {'template': id}).toString();
}
