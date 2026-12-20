import '../domain/diagnostic_lab.dart';

abstract class LabRepository {
  Future<List<DiagnosticLab>> getNearbyLabs({String? query});
}

class MockLabRepository implements LabRepository {
  static const _all = [
    DiagnosticLab(
      id: 'l1',
      name: 'City Path Lab (Sample)',
      address: 'Demo Address, Ward 2, Sample City',
      phone: '+91 00000 10001',
      distanceLabel: 'Distance unavailable (sample)',
      tests: ['Blood Test', 'Urine Test', 'Pathology'],
      openStatus: 'Hours unavailable (sample)',
      homeCollection: true,
      isSample: true,
    ),
    DiagnosticLab(
      id: 'l2',
      name: 'Metro Imaging & Diagnostics (Sample)',
      address: 'Demo Avenue, Sample District',
      phone: '+91 00000 10002',
      distanceLabel: 'Distance unavailable (sample)',
      tests: ['X-Ray', 'Ultrasound', 'MRI', 'ECG'],
      openStatus: 'Hours unavailable (sample)',
      homeCollection: false,
      isSample: true,
    ),
    DiagnosticLab(
      id: 'l3',
      name: 'Care Health Lab (Sample)',
      address: 'Sample Block, Near Central Road',
      phone: '+91 00000 10003',
      distanceLabel: 'Distance unavailable (sample)',
      tests: ['Blood Test', 'Diabetes', 'Thyroid', 'ECG'],
      openStatus: 'Hours unavailable (sample)',
      homeCollection: true,
      isSample: true,
    ),
    DiagnosticLab(
      id: 'l4',
      name: 'Community Diagnostic Point (Sample)',
      address: 'Demo Market Lane, Sample Town',
      phone: '+91 00000 10004',
      distanceLabel: 'Distance unavailable (sample)',
      tests: ['Blood Test', 'Urine Test', 'X-Ray'],
      openStatus: 'Hours unavailable (sample)',
      homeCollection: false,
      isSample: true,
    ),
  ];

  @override
  Future<List<DiagnosticLab>> getNearbyLabs({String? query}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final q = (query ?? '').trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((lab) {
      return lab.name.toLowerCase().contains(q) ||
          lab.address.toLowerCase().contains(q) ||
          lab.tests.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }
}
