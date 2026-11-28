import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../models/hospital_model.dart';

/// Clearly labeled synthetic demonstration data for Phase 2 UI foundation.
/// Replaced by Spring Boot + FastAPI live data in Phases 4 and 5.
class DemoData {
  DemoData._();

  static const String demoBannerText =
      'DEMO MODE — Synthetic healthcare data for UI preview';

  static const List<HospitalModel> hospitals = [
    HospitalModel(
      id: 'hosp-1',
      name: 'MediConnect Super Specialty Hospital',
      branchName: 'Indiranagar Main Campus',
      city: 'Bengaluru',
      address: '100 Feet Road, Indiranagar, Bengaluru 560038',
      phone: '+91 80 4000 1122',
      rating: 4.8,
    ),
    HospitalModel(
      id: 'hosp-2',
      name: 'MediConnect Heart & Ortho Clinic',
      branchName: 'Jayanagar Branch',
      city: 'Bengaluru',
      address: '4th Block, Jayanagar, Bengaluru 560011',
      phone: '+91 80 4000 3344',
      rating: 4.7,
    ),
    HospitalModel(
      id: 'hosp-3',
      name: 'MediConnect Care Center',
      branchName: 'Whitefield Branch',
      city: 'Bengaluru',
      address: 'ITPL Main Road, Whitefield, Bengaluru 560066',
      phone: '+91 80 4000 5566',
      rating: 4.6,
    ),
  ];

  static const List<DepartmentModel> departments = [
    DepartmentModel(id: 'dept-1', name: 'Cardiology', iconName: 'heart', doctorCount: 8),
    DepartmentModel(id: 'dept-2', name: 'General Medicine', iconName: 'stethoscope', doctorCount: 12),
    DepartmentModel(id: 'dept-3', name: 'Orthopedics', iconName: 'bone', doctorCount: 6),
    DepartmentModel(id: 'dept-4', name: 'Pediatrics', iconName: 'child', doctorCount: 7),
    DepartmentModel(id: 'dept-5', name: 'Dermatology', iconName: 'skin', doctorCount: 5),
    DepartmentModel(id: 'dept-6', name: 'Neurology', iconName: 'brain', doctorCount: 4),
  ];

  static const List<DoctorModel> doctors = [
    DoctorModel(
      id: 'doc-1',
      hospitalId: 'hosp-1',
      name: 'Dr. Ananya Rao',
      department: 'Cardiology',
      qualification: 'MBBS, MD, DM (Cardiology)',
      experienceYears: 14,
      consultationFee: 800,
      rating: 4.9,
      reviewCount: 312,
      isAvailableToday: true,
      nextAvailableLabel: 'Today, 10:30 AM',
      languages: ['English', 'Kannada', 'Hindi'],
      bio: 'Senior Interventional Cardiologist specializing in preventive heart care, hypertension, and non-invasive diagnostics.',
      availableSlots: ['10:30 AM', '11:00 AM', '11:30 AM', '04:00 PM', '04:30 PM', '05:15 PM'],
    ),
    DoctorModel(
      id: 'doc-2',
      hospitalId: 'hosp-1',
      name: 'Dr. Vikram Mehta',
      department: 'General Medicine',
      qualification: 'MBBS, MD (Internal Medicine)',
      experienceYears: 11,
      consultationFee: 500,
      rating: 4.8,
      reviewCount: 428,
      isAvailableToday: true,
      nextAvailableLabel: 'Today, 11:15 AM',
      languages: ['English', 'Hindi'],
      bio: 'Internal medicine specialist focused on diabetes, thyroid disorders, fever evaluation, and chronic disease management.',
      availableSlots: ['11:15 AM', '12:00 PM', '03:30 PM', '04:15 PM', '06:00 PM'],
    ),
    DoctorModel(
      id: 'doc-3',
      hospitalId: 'hosp-1',
      name: 'Dr. Karthik Shetty',
      department: 'Orthopedics',
      qualification: 'MBBS, MS (Ortho)',
      experienceYears: 9,
      consultationFee: 700,
      rating: 4.7,
      reviewCount: 195,
      isAvailableToday: true,
      nextAvailableLabel: 'Today, 02:30 PM',
      languages: ['English', 'Kannada'],
      bio: 'Orthopedic & sports injury surgeon with expertise in arthroscopy, joint preservation, and spine care.',
      availableSlots: ['02:30 PM', '03:00 PM', '03:45 PM', '05:00 PM'],
    ),
    DoctorModel(
      id: 'doc-4',
      hospitalId: 'hosp-2',
      name: 'Dr. Priya Nair',
      department: 'Pediatrics',
      qualification: 'MBBS, MD (Pediatrics)',
      experienceYears: 12,
      consultationFee: 600,
      rating: 4.9,
      reviewCount: 274,
      isAvailableToday: false,
      nextAvailableLabel: 'Tomorrow, 09:30 AM',
      languages: ['English', 'Hindi', 'Kannada'],
      bio: 'Consultant pediatrician dedicated to child immunization, growth monitoring, and respiratory care.',
      availableSlots: ['09:30 AM', '10:00 AM', '10:45 AM', '11:30 AM'],
    ),
    DoctorModel(
      id: 'doc-5',
      hospitalId: 'hosp-3',
      name: 'Dr. Arjun Kulkarni',
      department: 'Dermatology',
      qualification: 'MBBS, DDVL, MD',
      experienceYears: 8,
      consultationFee: 650,
      rating: 4.7,
      reviewCount: 162,
      isAvailableToday: true,
      nextAvailableLabel: 'Today, 04:45 PM',
      languages: ['English', 'Kannada', 'Hindi'],
      bio: 'Clinical dermatologist treating eczema, acne, allergy profiles, and pediatric skin conditions.',
      availableSlots: ['04:45 PM', '05:15 PM', '05:45 PM'],
    ),
  ];

  static List<AppointmentModel> initialAppointments() {
    final now = DateTime.now();
    return [
      AppointmentModel(
        id: 'APT-2026-1042',
        hospitalId: 'hosp-1',
        hospitalName: 'MediConnect Super Specialty Hospital',
        doctorId: 'doc-1',
        doctorName: 'Dr. Ananya Rao',
        department: 'Cardiology',
        dateTime: DateTime(now.year, now.month, now.day, 16, 0),
        slotLabel: '04:00 PM',
        tokenNumber: 'C-14',
        estimatedWaitMinutes: 18,
        consultationFee: 800,
        isPaid: true,
        bookingChannel: 'AI Chat',
        status: AppointmentStatus.confirmed,
        qrPayload: 'MEDICONNECT|APT-2026-1042|hosp-1|C-14',
      ),
      AppointmentModel(
        id: 'APT-2026-0988',
        hospitalId: 'hosp-1',
        hospitalName: 'MediConnect Super Specialty Hospital',
        doctorId: 'doc-2',
        doctorName: 'Dr. Vikram Mehta',
        department: 'General Medicine',
        dateTime: now.subtract(const Duration(days: 9)),
        slotLabel: '11:15 AM',
        tokenNumber: 'G-07',
        estimatedWaitMinutes: 0,
        consultationFee: 500,
        isPaid: true,
        bookingChannel: 'Manual',
        status: AppointmentStatus.completed,
        qrPayload: 'MEDICONNECT|APT-2026-0988|hosp-1|G-07',
      ),
    ];
  }
}
