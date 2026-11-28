import 'package:flutter/foundation.dart';
import '../core/constants/demo_data.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../services/demo_persistence_service.dart';
import '../services/hospital_api_service.dart';
import '../widgets/sync_status_chip.dart';

class HospitalProvider extends ChangeNotifier {
  final HospitalApiService? _api;
  final DemoPersistenceService _demoStore;

  HospitalProvider({
    this._api,
    DemoPersistenceService? demoStore,
  }) : _demoStore = demoStore ?? DemoPersistenceService();

  List<HospitalModel> _hospitals = List.of(DemoData.hospitals);
  List<DepartmentModel> _departments = List.of(DemoData.departments);
  List<DoctorModel> _doctors = List.of(DemoData.doctors);
  HospitalModel _selectedHospital = DemoData.hospitals.first;
  String _selectedDepartment = 'All';
  String _searchQuery = '';
  bool _availableTodayOnly = false;
  bool _isLoading = false;
  bool _isLive = false;
  SyncStatus _syncStatus = SyncStatus.demoMode;
  DateTime? _lastUpdated;

  List<HospitalModel> get hospitals => List.unmodifiable(_hospitals);
  List<DepartmentModel> get departments => List.unmodifiable(_departments);
  List<DepartmentModel> get activeDepartments =>
      _departments.where((d) => d.isActive).toList();
  List<DoctorModel> get allDoctors => List.unmodifiable(_doctors);
  HospitalModel get selectedHospital => _selectedHospital;
  String get selectedDepartment => _selectedDepartment;
  String get searchQuery => _searchQuery;
  bool get availableTodayOnly => _availableTodayOnly;
  bool get isLoading => _isLoading;
  bool get isLive => _isLive;
  SyncStatus get syncStatus => _syncStatus;
  DateTime? get lastUpdated => _lastUpdated;

  /// Patient-facing filtered doctors: excludes inactive doctors & inactive departments.
  List<DoctorModel> get filteredDoctors {
    final activeDeptNames =
        _departments.where((d) => d.isActive).map((d) => d.name).toSet();

    return _doctors.where((doc) {
      if (!doc.isActive) return false;
      if (_departments.isNotEmpty && !activeDeptNames.contains(doc.department)) {
        return false;
      }
      final matchesDept =
          _selectedDepartment == 'All' || doc.department == _selectedDepartment;
      final matchesQuery = _searchQuery.isEmpty ||
          doc.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.department.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.qualification.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesToday = !_availableTodayOnly || doc.isAvailableToday;
      return matchesDept && matchesQuery && matchesToday;
    }).toList();
  }

  Future<void> switchToDemoMode() async {
    _isLive = false;
    _syncStatus = SyncStatus.demoMode;
    await initDemoState();
    if (kDebugMode) {
      debugPrint(
          '[PROVIDER] Switched to Demo Mode. Active doctors=${filteredDoctors.length}');
    }
    notifyListeners();
  }

  Future<void> initDemoState() async {
    if (_isLive) return;
    final saved = await _demoStore.loadDemoState();
    if (saved == null) {
      if (kDebugMode) {
        debugPrint('[REPOSITORY] No saved demo state; using default seed.');
      }
      return;
    }
    try {
      final hList = (saved['hospitals'] as List?)
          ?.map((e) => HospitalModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final dList = (saved['departments'] as List?)
          ?.map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final docList = (saved['doctors'] as List?)
          ?.map((e) => DoctorModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (hList != null && hList.isNotEmpty) {
        _hospitals = hList;
        _selectedHospital = _hospitals.first;
      }
      if (dList != null && dList.isNotEmpty) _departments = dList;
      if (docList != null && docList.isNotEmpty) _doctors = docList;
      _recomputeDepartmentCounts();
      _lastUpdated = DateTime.now();
      if (kDebugMode) {
        debugPrint(
            '[REPOSITORY] Loaded saved demo state: doctors=${_doctors.length}');
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _persistDemoState() async {
    if (_isLive) return;
    await _demoStore.saveDemoState({
      'hospitals': _hospitals.map((h) => h.toJson()).toList(),
      'departments': _departments.map((d) => d.toJson()).toList(),
      'doctors': _doctors.map((d) => d.toJson()).toList(),
    });
    if (kDebugMode) {
      debugPrint(
          '[REPOSITORY] Demo state persisted locally: doctors=${_doctors.length}');
    }
  }

  Future<void> loadFromBackend() async {
    if (_api == null) return;
    _isLoading = true;
    _syncStatus = SyncStatus.synchronizing;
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
        _syncStatus = SyncStatus.liveSynced;
        _lastUpdated = DateTime.now();
      }
    } catch (_) {
      _isLive = false;
      _syncStatus = SyncStatus.offline;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<({int slotId, String label})>> fetchSlotsForDoctor(
      String doctorId, String dateIso) async {
    final doc = findDoctorById(doctorId);
    if (doc != null && !doc.isActive) return [];
    if (doc != null && doc.leaveDates.contains(dateIso)) return [];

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

    if (doc == null) return [];
    if (doc.availableDates.isNotEmpty && !doc.availableDates.contains(dateIso)) {
      return [];
    }
    final openSlots = doc.availableSlots
        .where((s) => !doc.blockedSlots.contains(s))
        .toList();
    return List.generate(
      openSlots.length,
      (i) => (slotId: i + 1, label: openSlots[i]),
    );
  }

  // --- Shared Admin Mutations (Demo Mode with Local Persistence) ---

  Future<void> updateHospitalInfo(HospitalModel updated) async {
    final idx = _hospitals.indexWhere((h) => h.id == updated.id);
    if (idx != -1) {
      _hospitals[idx] = updated;
    }
    if (_selectedHospital.id == updated.id) {
      _selectedHospital = updated;
    }
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  Future<void> addDepartment(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _departments.add(DepartmentModel(
      id: 'dept-${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      iconName: 'medical',
      doctorCount: 0,
      isActive: true,
    ));
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  Future<void> toggleDepartmentActive(String deptId, bool active) async {
    final idx = _departments.indexWhere((d) => d.id == deptId);
    if (idx == -1) return;
    _departments[idx] = _departments[idx].copyWith(isActive: active);
    if (!active && _selectedDepartment == _departments[idx].name) {
      _selectedDepartment = 'All';
    }
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  Future<void> addDoctor(DoctorModel doctor) async {
    if (!_departments.any((d) => d.name == doctor.department)) {
      _departments.add(DepartmentModel(
        id: 'dept-${DateTime.now().millisecondsSinceEpoch}',
        name: doctor.department,
        iconName: 'medical',
        doctorCount: 1,
        isActive: true,
      ));
    }
    _doctors.insert(0, doctor);
    _recomputeDepartmentCounts();
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  Future<void> updateDoctor(DoctorModel updated) async {
    final idx = _doctors.indexWhere((d) => d.id == updated.id);
    if (idx == -1) return;
    _doctors[idx] = updated;
    _recomputeDepartmentCounts();
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  Future<void> toggleDoctorActive(String doctorId, bool active) async {
    final idx = _doctors.indexWhere((d) => d.id == doctorId);
    if (idx == -1) return;
    _doctors[idx] = _doctors[idx].copyWith(
      isActive: active,
      isAvailableToday: active ? _doctors[idx].isAvailableToday : false,
    );
    _recomputeDepartmentCounts();
    _lastUpdated = DateTime.now();
    await _persistDemoState();
    notifyListeners();
  }

  void _recomputeDepartmentCounts() {
    _departments = _departments.map((dept) {
      final count = _doctors
          .where((d) => d.isActive && d.department == dept.name)
          .length;
      return dept.copyWith(doctorCount: count);
    }).toList();
  }

  Future<void> resetDemoData() async {
    _hospitals = List.of(DemoData.hospitals);
    _departments = List.of(DemoData.departments);
    _doctors = List.of(DemoData.doctors);
    _selectedHospital = _hospitals.first;
    _selectedDepartment = 'All';
    _syncStatus = SyncStatus.demoMode;
    _lastUpdated = DateTime.now();
    await _demoStore.clearDemoState();
    notifyListeners();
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
