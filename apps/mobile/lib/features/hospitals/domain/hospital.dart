class Hospital {
  const Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.distanceLabel,
    required this.facilities,
    required this.openStatus,
    required this.isSample,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final String distanceLabel;
  final List<String> facilities;
  final String openStatus;
  final bool isSample;
}
