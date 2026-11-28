enum AppointmentStatus {
  confirmed,
  checkedIn,
  completed,
  cancelled,
  rescheduled,
}

class AppointmentModel {
  final String id;
  final String hospitalId;
  final String hospitalName;
  final String doctorId;
  final String doctorName;
  final String department;
  final DateTime dateTime;
  final String slotLabel;
  final String tokenNumber;
  final int estimatedWaitMinutes;
  final double consultationFee;
  final bool isPaid;
  final String bookingChannel; // Manual, AI Chat, AI Voice, WhatsApp
  final AppointmentStatus status;
  final String qrPayload;

  const AppointmentModel({
    required this.id,
    required this.hospitalId,
    required this.hospitalName,
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.dateTime,
    required this.slotLabel,
    required this.tokenNumber,
    required this.estimatedWaitMinutes,
    required this.consultationFee,
    required this.isPaid,
    required this.bookingChannel,
    required this.status,
    required this.qrPayload,
  });

  AppointmentModel copyWith({
    DateTime? dateTime,
    String? slotLabel,
    AppointmentStatus? status,
    bool? isPaid,
  }) {
    return AppointmentModel(
      id: id,
      hospitalId: hospitalId,
      hospitalName: hospitalName,
      doctorId: doctorId,
      doctorName: doctorName,
      department: department,
      dateTime: dateTime ?? this.dateTime,
      slotLabel: slotLabel ?? this.slotLabel,
      tokenNumber: tokenNumber,
      estimatedWaitMinutes: estimatedWaitMinutes,
      consultationFee: consultationFee,
      isPaid: isPaid ?? this.isPaid,
      bookingChannel: bookingChannel,
      status: status ?? this.status,
      qrPayload: qrPayload,
    );
  }
}
