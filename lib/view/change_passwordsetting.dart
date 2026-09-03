import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:salon_app/controller/password_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool hideCurrent = true;
  bool hideNew = true;
  bool hideConfirm = true;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Watch the controller so UI rebuilds on state change
    final controller = context.watch<UpdatePasswordController>();

    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.purple, Colors.pink],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.key, color: Colors.white),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Change Password",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Update your account password",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// Form Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Security Information",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ✅ Current Password with eye toggle
                    TextField(
                      controller: currentController,
                      obscureText: hideCurrent,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: "Current Password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hideCurrent
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => hideCurrent = !hideCurrent),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ✅ New Password with eye toggle
                    TextField(
                      controller: newController,
                      obscureText: hideNew,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: "New Password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hideNew
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => hideNew = !hideNew),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ✅ Confirm Password with eye toggle
                    TextField(
                      controller: confirmController,
                      obscureText: hideConfirm,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: "Confirm Password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hideConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () =>
                              setState(() => hideConfirm = !hideConfirm),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Password Requirements Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF2F8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFCE7F3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.shield_outlined, size: 16, color: Color(0xFF752FED)),
                              SizedBox(width: 8),
                              Text(
                                "Password Requirements",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildRequirementItem(
                            "At least 6 characters",
                            newController.text.length >= 6,
                          ),
                          _buildRequirementItem(
                            "Passwords match",
                            newController.text.isNotEmpty &&
                                newController.text == confirmController.text,
                          ),
                          _buildRequirementItem(
                            "Different from current password",
                            newController.text.isNotEmpty &&
                                currentController.text.isNotEmpty &&
                                newController.text != currentController.text,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ✅ Show loading indicator while updating
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () async {
                                final pwdCtrl = context.read<UpdatePasswordController>();
                                final messenger = ScaffoldMessenger.of(context);
                                await pwdCtrl.updatePassword(
                                  currentPassword: currentController.text.trim(),
                                  newPassword: newController.text.trim(),
                                  confirmPassword: confirmController.text.trim(),
                                );

                                if (pwdCtrl.successMessage != null) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(pwdCtrl.successMessage!),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } else if (pwdCtrl.errorMessage != null) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(pwdCtrl.errorMessage!),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        icon: controller.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle),
                        label: Text(
                          controller.isLoading
                              ? "Updating..."
                              : "Update Password",
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementItem(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 14,
            color: isMet ? Colors.green.shade600 : const Color(0xFF9CA3AF),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isMet ? Colors.green.shade700 : const Color(0xFF6B7280),
              fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}