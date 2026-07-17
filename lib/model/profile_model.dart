class ProfileModel {
  final String? name;
  final String? email;
  final String? phone;
  final String? location;
  final String? image;

  ProfileModel({
    this.name,
    this.email,
    this.phone,
    this.location,
    this.image,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['owner']?['name']?.toString(),
      email: json['owner']?['email']?.toString(),
      phone: json['owner']?['phone']?.toString(),
      location: json['address']?['country']?.toString(),
      image: json['profileImage']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'owner': {
        'name': name,
        'email': email,
        'phone': phone,
      },
      'address': {
        'country': location,
      },
      'profileImage': image,
    };
  }
}