import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../services/hospital_api_service.dart';

class HospitalProvider extends ChangeNotifier {
  final HospitalApiService? _api;

  HospitalProvider({this._api});

  List<HospitalModel> _hospitals = DemoData.hospitals;
  List<DepartmentModel> _departments = DemoData.departments;
  List<DoctorModel> _doctors = DemoData.doctors;
  HospitalModel _selectedHospital = DemoData.hospitals.first;
  String _selectedDepartment = 'All';
  String _searchQuery = '';
  bool _availableTodayOnly = false;
  bool _isLoading = false;
  bool _isLive = false;

  List<HospitalModel> get hospitals => _hospitals;
  List<DepartmentModel> get departments => _departments;
  HospitalModel get selectedHospital => _selectedHospital;
  String get selectedDepartment => _selectedDepartment;
  String get searchQuery => _searchQuery;
  bool get availableTodayOnly => _availableTodayOnly;
  bool get isLoading => _isLoading;
  bool get isLive => _isLive;

  List<DoctorModel> get filteredDoctors {
    return _doctors.where((doc) {
      final matchesDept =
          _selectedDepartment == 'All' || doc.department == _selectedDepartment;
      final matchesQuery = _searchQuery.isEmpty ||
          doc.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.department.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesToday = !_availableTodayOnly || doc.isAvailableToday;
      return matchesDept && matchesQuery && matchesToday;
    }).toList();
  }

  Future<void> loadFromBackend() async {
    if (_api == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final hosp = await _api.fetchHospitals();
      if (hosp.isNotEmpty) {
        _hospitals = hosp;
        _selectedHospital = hosp.first;
        final hospId = int.tryParse(_selectedHospital.id) ?? 1;
        final depts = await _api.fetchDepartments(hospId);
        _departments = depts;
        final deptMap = {for (final d in depts) d.id: d.name};
        _doctors = await _api.fetchDoctors(hospId, deptNames: deptMap);
        _isLive = true;
      }
    } catch (_) {
      _isLive = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<({int slotId, String label})>> fetchSlotsForDoctor(
      String doctorId, String dateIso) async {
    final docIdInt = int.tryParse(doctorId);
    final hospIdInt = int.tryParse(_selectedHospital.id);
    if (_api != null && _isLive && docIdInt != null && hospIdInt != null) {
      try {
        return await _api.fetchAvailableSlots(
          hospitalId: hospIdInt,
          doctorId: docIdInt,
          dateIso: dateIso,
        );
      } catch (_) {}
    }
    final doc = findDoctorById(doctorId);
    if (doc == null) return [];
    return List.generate(
      doc.availableSlots.length,
      (i) => (slotId: i + 1, label: doc.availableSlots[i]),
    );
  }

  void selectHospital(HospitalModel hospital) {
    _selectedHospital = hospital;
    notifyListeners();
  }

  void selectDepartment(String department) {
    _selectedDepartment = department;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleAvailableToday(bool value) {
    _availableTodayOnly = value;
    notifyListeners();
  }

  DoctorModel? findDoctorById(String id) {
    for (final doc in _doctors) {
      if (doc.id == id) return doc;
    }
    return null;
  }
}
