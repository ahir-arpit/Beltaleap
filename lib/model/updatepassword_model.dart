class UpdatePasswordModel {
  final String currentPassword;
  final String newPassword;
  final String? confirmPassword;

  UpdatePasswordModel({
    required this.currentPassword,
    required this.newPassword,
    this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      "currentPassword": currentPassword,
      "newPassword": newPassword,
    };
  }
}
