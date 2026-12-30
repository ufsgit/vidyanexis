/// Lightweight session context decoupled from [BuildContext] and [Provider].
///
/// Used by [HttpRequest] to read the active `menuId` without touching the widget tree.
class AppSessionContext {
  AppSessionContext._();

  static int _activeMenuId = 3;

  static int get activeMenuId => _activeMenuId;

  static void setActiveMenuId(int menuId) {
    _activeMenuId = menuId;
  }
}
