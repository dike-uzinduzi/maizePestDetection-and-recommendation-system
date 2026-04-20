class Farm {
  final String farmId;
  final String farmerId;
  final String farmName;
  final String locationDescription;
  final String gpsCoordinates;
  final double fieldSize;
  final String maizeVariety;
  final String plantingDate;

  Farm({
    required this.farmId,
    required this.farmerId,
    required this.farmName,
    required this.locationDescription,
    required this.gpsCoordinates,
    required this.fieldSize,
    required this.maizeVariety,
    required this.plantingDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'farmId': farmId,
      'farmerId': farmerId,
      'farmName': farmName,
      'locationDescription': locationDescription,
      'gpsCoordinates': gpsCoordinates,
      'fieldSize': fieldSize,
      'maizeVariety': maizeVariety,
      'plantingDate': plantingDate,
    };
  }

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      farmId: json['farmId'],
      farmerId: json['farmerId'],
      farmName: json['farmName'],
      locationDescription: json['locationDescription'],
      gpsCoordinates: json['gpsCoordinates'] ?? '',
      fieldSize: (json['fieldSize'] as num).toDouble(),
      maizeVariety: json['maizeVariety'],
      plantingDate: json['plantingDate'],
    );
  }
}