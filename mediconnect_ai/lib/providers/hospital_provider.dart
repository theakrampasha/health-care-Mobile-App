import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';

class HospitalProvider extends ChangeNotifier {
  HospitalModel _selectedHospital = DemoData.hospitals.first;
  String _selectedDepartment = 'All';
  String _searchQuery = '';
  bool _availableTodayOnly = false;

  List<HospitalModel> get hospitals => DemoData.hospitals;
  List<DepartmentModel> get departments => DemoData.departments;
  HospitalModel get selectedHospital => _selectedHospital;
  String get selectedDepartment => _selectedDepartment;
  String get searchQuery => _searchQuery;
  bool get availableTodayOnly => _availableTodayOnly;

  List<DoctorModel> get filteredDoctors {
    return DemoData.doctors.where((doc) {
      final matchesDept =
          _selectedDepartment == 'All' || doc.department == _selectedDepartment;
      final matchesQuery = _searchQuery.isEmpty ||
          doc.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.department.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesToday = !_availableTodayOnly || doc.isAvailableToday;
      return matchesDept && matchesQuery && matchesToday;
    }).toList();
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
    for (final doc in DemoData.doctors) {
      if (doc.id == id) return doc;
    }
    return null;
  }
}
