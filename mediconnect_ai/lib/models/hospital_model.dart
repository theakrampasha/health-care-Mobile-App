class HospitalModel {
  final String id;
  final String name;
  final String branchName;
  final String city;
  final String address;
  final String phone;
  final String whatsappNumber;
  final String email;
  final String description;
  final String logoLabel;
  final String openingHours;
  final String closingHours;
  final List<String> workingDays;
  final List<String> facilities;
  final List<String> supportedLanguages;
  final String receptionistContact;
  final double rating;
  final bool is24x7;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.branchName,
    required this.city,
    required this.address,
    required this.phone,
    this.whatsappNumber = '+91 80 4000 1122',
    this.email = 'care@mediconnect-demo.local',
    this.description =
        'Multi-specialty hospital with 24x7 emergency care and Agentic AI assistance.',
    this.logoLabel = 'MC',
    this.openingHours = '08:00 AM',
    this.closingHours = '08:00 PM',
    this.workingDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    this.facilities = const ['24x7 Emergency', 'Pharmacy', 'Diagnostics Lab', 'ICU'],
    this.supportedLanguages = const ['English', 'Kannada', 'Hindi'],
    this.receptionistContact = '+91 80 4000 1100',
    required this.rating,
    this.is24x7 = true,
  });

  HospitalModel copyWith({
    String? name,
    String? branchName,
    String? address,
    String? phone,
    String? whatsappNumber,
    String? email,
    String? description,
    String? logoLabel,
    String? openingHours,
    String? closingHours,
    String? receptionistContact,
  }) {
    return HospitalModel(
      id: id,
      name: name ?? this.name,
      branchName: branchName ?? this.branchName,
      city: city,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      description: description ?? this.description,
      logoLabel: logoLabel ?? this.logoLabel,
      openingHours: openingHours ?? this.openingHours,
      closingHours: closingHours ?? this.closingHours,
      workingDays: workingDays,
      facilities: facilities,
      supportedLanguages: supportedLanguages,
      receptionistContact: receptionistContact ?? this.receptionistContact,
      rating: rating,
      is24x7: is24x7,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'branchName': branchName,
        'city': city,
        'address': address,
        'phone': phone,
        'whatsappNumber': whatsappNumber,
        'email': email,
        'description': description,
        'logoLabel': logoLabel,
        'openingHours': openingHours,
        'closingHours': closingHours,
        'workingDays': workingDays,
        'facilities': facilities,
        'supportedLanguages': supportedLanguages,
        'receptionistContact': receptionistContact,
        'rating': rating,
        'is24x7': is24x7,
      };

  factory HospitalModel.fromJson(Map<String, dynamic> j) => HospitalModel(
        id: j['id'] as String,
        name: j['name'] as String,
        branchName: j['branchName'] as String? ?? '',
        city: j['city'] as String? ?? '',
        address: j['address'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        whatsappNumber: j['whatsappNumber'] as String? ?? '+91 80 4000 1122',
        email: j['email'] as String? ?? 'care@mediconnect-demo.local',
        description: j['description'] as String? ?? '',
        logoLabel: j['logoLabel'] as String? ?? 'MC',
        openingHours: j['openingHours'] as String? ?? '08:00 AM',
        closingHours: j['closingHours'] as String? ?? '08:00 PM',
        workingDays: List<String>.from(
            j['workingDays'] ?? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']),
        facilities: List<String>.from(
            j['facilities'] ?? const ['24x7 Emergency', 'Pharmacy']),
        supportedLanguages: List<String>.from(
            j['supportedLanguages'] ?? const ['English', 'Kannada', 'Hindi']),
        receptionistContact:
            j['receptionistContact'] as String? ?? '+91 80 4000 1100',
        rating: (j['rating'] as num?)?.toDouble() ?? 4.8,
        is24x7: j['is24x7'] as bool? ?? true,
      );
}

class DepartmentModel {
  final String id;
  final String name;
  final String iconName;
  final int doctorCount;
  final bool isActive;

  const DepartmentModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.doctorCount,
    this.isActive = true,
  });

  DepartmentModel copyWith({String? name, int? doctorCount, bool? isActive}) {
    return DepartmentModel(
      id: id,
      name: name ?? this.name,
      iconName: iconName,
      doctorCount: doctorCount ?? this.doctorCount,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconName': iconName,
        'doctorCount': doctorCount,
        'isActive': isActive,
      };

  factory DepartmentModel.fromJson(Map<String, dynamic> j) => DepartmentModel(
        id: j['id'] as String,
        name: j['name'] as String,
        iconName: j['iconName'] as String? ?? 'medical',
        doctorCount: (j['doctorCount'] as num?)?.toInt() ?? 0,
        isActive: j['isActive'] as bool? ?? true,
      );
}
