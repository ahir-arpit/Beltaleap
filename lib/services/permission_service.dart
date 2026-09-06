import 'package:salon_app/model/user_model.dart';

/// Main Permission Service for Beautyleap App
/// Evaluates both Role Permissions and Admin Control flags according to Beautyleap Spec.
class PermissionService {
  final UserModel user;

  PermissionService(this.user);

  /// Checks if user has specific role permission.
  /// Owner role automatically bypasses role permissions.
  bool hasPermission(String permission) {
    // Owner bypasses role permission layer
    if (user.role.toLowerCase().trim() == 'owner') {
      return true;
    }

    return user.permissions[permission] == true;
  }

  /// Checks if admin control is enabled for a given feature.
  /// Admin controls default to true if unspecified.
  bool isAdminControlEnabled(String control) {
    return user.adminControls[control] != false;
  }

  /// Dual-layer access evaluation: Role Permission + Admin Control.
  bool canAccess(
    String permission, {
    String? adminControl,
  }) {
    // 1. Check role permission first
    if (!hasPermission(permission)) {
      return false;
    }

    // 2. Check admin control layer if specified
    if (adminControl != null) {
      if (!isAdminControlEnabled(adminControl)) {
        return false;
      }
    }

    return true;
  }
}
