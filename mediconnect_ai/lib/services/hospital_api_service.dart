import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import 'api_client.dart';

class HospitalApiService {
  final ApiClient _client;

  HospitalApiService(this._client);

  Future<List<HospitalModel>> fetchHospitals() async {
    final res = await _client.dio.get<List<dynamic>>('/hospitals');
    final list = res.data ?? [];
    return list.map((raw) {
      final j = raw as Map<String, dynamic>;
      return HospitalModel(
        id: j['id'].toString(),
        name: j['name'] as String,
        branchName: j['city'] as String,
        city: j['city'] as String,
        address: j['city'] as String,
        phone: j['phone'] as String,
        rating: 4.8,
      );
    }).toList();
  }

  Future<List<DepartmentModel>> fetchDepartments(int hospitalId) async {
    final res = await _client.dio
        .get<List<dynamic>>('/hospitals/$hospitalId/departments');
    final list = res.data ?? [];
    return list.map((raw) {
      final j = raw as Map<String, dynamic>;
      return DepartmentModel(
        id: j['id'].toString(),
        name: j['name'] as String,
        iconName: 'medical',
        doctorCount: 1,
      );
    }).toList();
  }

  Future<List<DoctorModel>> fetchDoctors(int hospitalId,
      {Map<String, String>? deptNames}) async {
    final res = await _client.dio.get<List<dynamic>>(
      '/doctors',
      queryParameters: {'hospitalId': hospitalId},
    );
    final list = res.data ?? [];
    return list.map((raw) {
      final j = raw as Map<String, dynamic>;
      final deptId = j['departmentId'].toString();
      return DoctorModel(
        id: j['id'].toString(),
        hospitalId: j['hospitalId'].toString(),
        name: j['fullName'] as String,
        department: deptNames?[deptId] ?? 'Specialist',
        qualification: j['qualification'] as String,
        experienceYears: (j['experienceYears'] as num).toInt(),
        consultationFee: (j['consultationFee'] as num).toDouble(),
        rating: 4.8,
        reviewCount: 100,
        isAvailableToday: j['availableToday'] as bool? ?? true,
        nextAvailableLabel: (j['availableToday'] as bool? ?? true)
            ? 'Available Today'
            : 'Next Day',
        languages: (j['languages'] as String? ?? 'English').split(','),
        bio: j['bio'] as String? ?? '',
        availableSlots: const [],
      );
    }).toList();
  }

  Future<List<({int slotId, String label})>> fetchAvailableSlots({
    required int hospitalId,
    required int doctorId,
    required String dateIso,
  }) async {
    final res = await _client.dio.get<List<dynamic>>(
      '/doctors/$doctorId/slots',
      queryParameters: {'hospitalId': hospitalId, 'date': dateIso},
    );
    final list = res.data ?? [];
    return list.map((raw) {
      final j = raw as Map<String, dynamic>;
      final startTime = (j['startTime'] as String).substring(0, 5);
      return (slotId: (j['id'] as num).toInt(), label: startTime);
    }).toList();
  }
}
