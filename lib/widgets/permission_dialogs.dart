import 'package:flutter/material.dart';
import 'package:salon_app/model/user_model.dart';
import 'package:salon_app/services/permission_service.dart';

/// Reusable Permission and Access Control Dialogs
class PermissionDialogs {
  /// Shows a modal when a feature has been disabled by Admin Controls
  static void showFeatureDisabled(BuildContext context, {String? featureName}) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: Color(0xFFEF4444),
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Feature Disabled',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                featureName != null
                    ? '$featureName has been disabled by an administrator.'
                    : 'This feature has been disabled by an administrator. Please contact your owner or admin for access.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9333EA),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Understood',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows a modal when a user lacks role permissions
  static void showAccessDenied(BuildContext context, {String? permissionName}) {
    showAccessDeniedDialog(
      context,
      message: permissionName != null
          ? 'You do not have permission to $permissionName.'
          : 'You do not have permission to access this feature. Please contact your manager or owner.',
    );
  }

  /// Shows exact Access Denied dialog with red warning circle, 25px header, blueGrey message, and #A83FFF button
  static void showAccessDeniedDialog(
    BuildContext context, {
    required String message,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          contentPadding: const EdgeInsets.fromLTRB(
            24,
            28,
            24,
            24,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red,
                  size: 45,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Access Denied',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: 90,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA83FFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Standalone top-level function for Access Denied dialog
void showAccessDeniedDialog(
  BuildContext context, {
  required String message,
}) {
  PermissionDialogs.showAccessDeniedDialog(context, message: message);
}

/// Standalone top-level function for Feature Disabled dialog
void showFeatureDisabledDialog(
  BuildContext context, {
  required String message,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'Feature Disabled',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

/// Best solution: Reusable checkPermission helper method
bool checkPermission({
  required BuildContext context,
  required UserModel user,
  required String permission,
  String? adminControl,
  required String deniedMessage,
  required String disabledMessage,
}) {
  final service = PermissionService(user);

  if (!service.hasPermission(permission)) {
    showAccessDeniedDialog(
      context,
      message: deniedMessage,
    );
    return false;
  }

  if (adminControl != null && !service.isAdminControlEnabled(adminControl)) {
    showFeatureDisabledDialog(
      context,
      message: disabledMessage,
    );
    return false;
  }

  return true;
}
