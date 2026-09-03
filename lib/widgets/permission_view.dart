import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';

/// Reusable Permission View Widget matching Beautyleap specifications.
///
/// Hides child UI elements automatically if the current user lacks the required
/// role permission or if the relevant Admin Control is set to `false`.
class PermissionView extends StatelessWidget {
  final String permission;
  final String? adminControl;
  final Widget child;

  const PermissionView({
    super.key,
    required this.permission,
    this.adminControl,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    if (user == null) {
      return const SizedBox.shrink();
    }

    if (!user.canAccess(
      permission,
      adminControl: adminControl,
    )) {
      return const SizedBox.shrink();
    }

    return child;
  }
}
