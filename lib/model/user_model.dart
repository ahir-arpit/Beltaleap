class UserModel {

  final int id;

  final String name;

  final String salonName;

  final String phone;

  final String email;

  final String? avatarUrl;

  final String language;

  UserModel({
    required this.id,
    required this.name,
    required this.salonName,
    required this.phone,
    required this.email,
    this.avatarUrl,
    required this.language,
  });

  factory UserModel.fromJson(
    Map<String, dynamic> json,
  ) {

    return UserModel(

      id: 0,

      name:
          (json['name'] ?? '')
              .toString(),

      salonName:
          (json['salonName'] ??
                  json['businessName'] ??
                  '')
              .toString(),

      phone:
          (json['phone'] ?? '')
              .toString(),

      email:
          (json['email'] ?? '')
              .toString(),

      avatarUrl:
          json['profileImage']
              ?.toString(),

      language:
          (json['language'] ??
                  'en')
              .toString(),
    );
  }

  String get initial {

    return name.isNotEmpty
        ? name[0].toUpperCase()
        : 'U';
  }
}