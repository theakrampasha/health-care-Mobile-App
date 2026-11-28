import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';
import '../services/booking_api_service.dart';

class BookingProvider extends ChangeNotifier {
  final BookingApiService? _api;

  BookingProvider({this._api});

  List<AppointmentModel> _appointments = DemoData.initialAppointments();
  bool _isLoading = false;
  String? _errorMessage;

  List<AppointmentModel> get appointments => List.unmodifiable(_appointments);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<AppointmentModel> get upcomingAppointments => _appointments
      .where((a) =>
          a.status == AppointmentStatus.confirmed ||
          a.status == AppointmentStatus.checkedIn ||
          a.status == AppointmentStatus.rescheduled)
      .toList();

  List<AppointmentModel> get historyAppointments => _appointments
      .where((a) =>
          a.status == AppointmentStatus.completed ||
          a.status == AppointmentStatus.cancelled)
      .toList();

  Future<void> loadPatientAppointments(int? patientId) async {
    if (_api == null || patientId == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _appointments = await _api.fetchPatientAppointments(patientId);
    } on DioException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AppointmentModel?> bookLiveOrDemo({
    required HospitalModel hospital,
    required DoctorModel doctor,
    required DateTime date,
    required int slotId,
    required String slotLabel,
    int? patientId,
    bool isLive = false,
  }) async {
    final docIdInt = int.tryParse(doctor.id);
    if (isLive && _api != null && patientId != null && docIdInt != null) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final created = await _api.bookAppointment(
          patientId: patientId,
          doctorId: docIdInt,
          slotId: slotId,
          doctorName: doctor.name,
          hospitalName: hospital.name,
          department: doctor.department,
          idempotencyKey: 'app-${DateTime.now().millisecondsSinceEpoch}',
        );
        _appointments.insert(0, created);
        _isLoading = false;
        notifyListeners();
        return created;
      } on DioException catch (e) {
        _isLoading = false;
        _errorMessage = e.response?.data is Map
            ? (e.response!.data['message']?.toString() ?? 'Booking failed')
            : 'Booking failed';
        notifyListeners();
        return null;
      }
    }

    return bookDemoAppointment(
      hospital: hospital,
      doctor: doctor,
      date: date,
      slotLabel: slotLabel,
    );
  }

  AppointmentModel bookDemoAppointment({
    required HospitalModel hospital,
    required DoctorModel doctor,
    required DateTime date,
    required String slotLabel,
    String channel = 'Manual',
  }) {
    final tokenNum = '${doctor.department[0]}-${15 + _appointments.length}';
    final id = 'APT-2026-${1050 + _appointments.length}';
    final appointment = AppointmentModel(
      id: id,
      hospitalId: hospital.id,
      hospitalName: hospital.name,
      doctorId: doctor.id,
      doctorName: doctor.name,
      department: doctor.department,
      dateTime: date,
      slotLabel: slotLabel,
      tokenNumber: tokenNum,
      estimatedWaitMinutes: 15,
      consultationFee: doctor.consultationFee,
      isPaid: false,
      bookingChannel: channel,
      status: AppointmentStatus.confirmed,
      qrPayload: 'MEDICONNECT|$id|${hospital.id}|$tokenNum',
    );
    _appointments.insert(0, appointment);
    notifyListeners();
    return appointment;
  }

  Future<void> cancelAppointment(String id, {bool isLive = false}) async {
    final idInt = int.tryParse(id);
    if (isLive && _api != null && idInt != null) {
      try {
        await _api.cancelAppointment(idInt);
      } catch (_) {}
    }
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _appointments[idx] =
          _appointments[idx].copyWith(status: AppointmentStatus.cancelled);
      notifyListeners();
    }
  }

  void rescheduleAppointment(String id, String newSlot) {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _appointments[idx] = _appointments[idx].copyWith(
        slotLabel: newSlot,
        status: AppointmentStatus.rescheduled,
      );
      notifyListeners();
    }
  }
}
