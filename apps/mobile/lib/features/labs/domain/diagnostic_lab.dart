class DiagnosticLab {
  const DiagnosticLab({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.distanceLabel,
    required this.tests,
    required this.openStatus,
    required this.homeCollection,
    required this.isSample,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final String distanceLabel;
  final List<String> tests;
  final String openStatus;
  final bool homeCollection;
  final bool isSample;
}
