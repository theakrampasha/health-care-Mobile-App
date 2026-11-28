import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../models/hospital_model.dart';

class BookingProvider extends ChangeNotifier {
  final List<AppointmentModel> _appointments = DemoData.initialAppointments();

  List<AppointmentModel> get appointments => List.unmodifiable(_appointments);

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

  void cancelAppointment(String id) {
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

  void markPaidDemo(String id) {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _appointments[idx] = _appointments[idx].copyWith(isPaid: true);
      notifyListeners();
    }
  }
}
