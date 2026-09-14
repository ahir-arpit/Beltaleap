import 'package:salon_app/model/user_model.dart';

/// Main Permission Service for Beautyleap App
/// Evaluates both Role Permissions and Admin Control flags according to Beautyleap Spec.
class PermissionService {
  final UserModel user;

  PermissionService(this.user);

  /// Roles that automatically bypass the role permission layer
  static const Set<String> _bypassRoles = {
    'owner',
    'admin',
    'superadmin',
    'salon_owner',
  };

  /// Checks if user has specific role permission.
  /// Owner/Admin roles automatically bypass role permissions.
  bool hasPermission(String permission) {
    final role = user.role.toLowerCase().trim();
    if (_bypassRoles.contains(role)) {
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
