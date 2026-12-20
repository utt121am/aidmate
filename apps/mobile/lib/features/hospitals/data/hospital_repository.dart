import '../domain/hospital.dart';

abstract class HospitalRepository {
  Future<List<Hospital>> getNearbyHospitals({String? query});
}

class MockHospitalRepository implements HospitalRepository {
  static const _all = [
    Hospital(
      id: 'h1',
      name: 'City Care Hospital (Sample)',
      address: 'Demo Address, Ward 1, Sample City',
      phone: '+91 00000 00001',
      distanceLabel: 'Distance unavailable (sample)',
      facilities: ['Emergency', 'General'],
      openStatus: 'Hours unavailable (sample)',
      isSample: true,
    ),
    Hospital(
      id: 'h2',
      name: 'Green Valley Clinic (Sample)',
      address: 'Demo Road, Sample District',
      phone: '+91 00000 00002',
      distanceLabel: 'Distance unavailable (sample)',
      facilities: ['Clinic', 'First aid'],
      openStatus: 'Hours unavailable (sample)',
      isSample: true,
    ),
    Hospital(
      id: 'h3',
      name: 'Community Health Center (Sample)',
      address: 'Sample Block, Near Main Market',
      phone: '+91 00000 00003',
      distanceLabel: 'Distance unavailable (sample)',
      facilities: ['Primary care'],
      openStatus: 'Hours unavailable (sample)',
      isSample: true,
    ),
  ];

  @override
  Future<List<Hospital>> getNearbyHospitals({String? query}) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final q = (query ?? '').trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((h) => h.name.toLowerCase().contains(q) || h.address.toLowerCase().contains(q)).toList();
  }
}
