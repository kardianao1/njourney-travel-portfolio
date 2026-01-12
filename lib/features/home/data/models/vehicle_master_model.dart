class VehicleMasterModel {
  final int id;
  final String model;      // Sesuaikan dengan JSON: "model"
  final String carType;    // Sesuaikan dengan JSON: "car_type"
  final String? thumbnail;

  VehicleMasterModel({
    required this.id, 
    required this.model, 
    required this.carType, 
    this.thumbnail
  });

  factory VehicleMasterModel.fromJson(Map<String, dynamic> json) {
    return VehicleMasterModel(
      id: json['id'] ?? 0,
      model: json['model'] ?? "Unknown Model",
      carType: json['car_type'] ?? "Standard",
      thumbnail: json['thumbnail'],
    );
  }
}