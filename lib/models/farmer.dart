class Farmer {
  final String farmerId;
  final String fullName;
  final String phoneNumber;
  final String district;
  final String preferredLanguage;
  final String email;
  final String dateRegistered;

  Farmer({
    required this.farmerId,
    required this.fullName,
    required this.phoneNumber,
    required this.district,
    required this.preferredLanguage,
    required this.email,
    required this.dateRegistered,
  });

  Map<String, dynamic> toJson() {
    return {
      'farmerId': farmerId,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'district': district,
      'preferredLanguage': preferredLanguage,
      'email': email,
      'dateRegistered': dateRegistered,
    };
  }

  factory Farmer.fromJson(Map<String, dynamic> json) {
    return Farmer(
      farmerId: json['farmerId'],
      fullName: json['fullName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      district: json['district'] ?? '',
      preferredLanguage: json['preferredLanguage'] ?? '',
      email: json['email'] ?? '',
      dateRegistered: json['dateRegistered'] ?? '',
    );
  }
}