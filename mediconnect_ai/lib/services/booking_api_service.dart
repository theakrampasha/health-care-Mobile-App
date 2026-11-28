import '../models/appointment_model.dart';
import 'api_client.dart';

class BookingApiService {
  final ApiClient _client;

  BookingApiService(this._client);

  Future<AppointmentModel> bookAppointment({
    required int patientId,
    required int doctorId,
    required int slotId,
    required String doctorName,
    required String hospitalName,
    required String department,
    required String idempotencyKey,
  }) async {
    final res = await _client.dio.post<Map<String, dynamic>>(
      '/appointments',
      data: {
        'patientId': patientId,
        'doctorId': doctorId,
        'slotId': slotId,
        'bookingChannel': 'MANUAL',
        'idempotencyKey': idempotencyKey,
      },
    );
    return _mapAppointment(
      res.data ?? {},
      doctorName: doctorName,
      hospitalName: hospitalName,
      department: department,
    );
  }

  Future<List<AppointmentModel>> fetchPatientAppointments(int patientId) async {
    final res = await _client.dio
        .get<List<dynamic>>('/appointments/patient/$patientId');
    final list = res.data ?? [];
    return list
        .map((raw) => _mapAppointment(raw as Map<String, dynamic>))
        .toList();
  }

  Future<void> cancelAppointment(int appointmentId) async {
    await _client.dio.post<void>('/appointments/$appointmentId/cancel');
  }

  AppointmentModel _mapAppointment(
    Map<String, dynamic> j, {
    String doctorName = 'Doctor',
    String hospitalName = 'MediConnect Hospital',
    String department = 'Consultation',
  }) {
    final statusStr = (j['status'] as String? ?? 'CONFIRMED').toUpperCase();
    final status = switch (statusStr) {
      'CANCELLED' => AppointmentStatus.cancelled,
      'RESCHEDULED' => AppointmentStatus.rescheduled,
      'COMPLETED' => AppointmentStatus.completed,
      'CHECKED_IN' => AppointmentStatus.checkedIn,
      _ => AppointmentStatus.confirmed,
    };

    final code = j['bookingCode'] as String? ?? j['id'].toString();
    final token = j['tokenNumber'] as String? ?? 'T-01';
    final hospId = j['hospitalId']?.toString() ?? '1';
    final dateStr = j['appointmentDate'] as String? ?? '';
    final timeStr = (j['slotTime'] as String? ?? '10:00:00').substring(0, 5);

    return AppointmentModel(
      id: j['id'].toString(),
      hospitalId: hospId,
      hospitalName: hospitalName,
      doctorId: j['doctorId']?.toString() ?? '1',
      doctorName: doctorName,
      department: department,
      dateTime: DateTime.tryParse(dateStr) ?? DateTime.now(),
      slotLabel: timeStr,
      tokenNumber: token,
      estimatedWaitMinutes: 15,
      consultationFee: (j['consultationFee'] as num?)?.toDouble() ?? 0,
      isPaid: j['paid'] as bool? ?? false,
      bookingChannel: j['bookingChannel'] as String? ?? 'MANUAL',
      status: status,
      qrPayload: 'MEDICONNECT|$code|$hospId|$token',
    );
  }
}
