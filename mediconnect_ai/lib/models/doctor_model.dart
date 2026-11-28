class DoctorModel {
  final String id;
  final String hospitalId;
  final String name;
  final String department;
  final String qualification;
  final int experienceYears;
  final double consultationFee;
  final int consultationDurationMinutes;
  final double rating;
  final int reviewCount;
  final bool isAvailableToday;
  final bool isActive;
  final String nextAvailableLabel;
  final String workingHoursLabel;
  final List<String> workingDays;
  final List<String> breakTimes;
  final List<String> leaveDates;
  final List<String> blockedSlots;
  final List<String> availableDates;
  final List<String> languages;
  final String bio;
  final String? photoUrl;
  final List<String> availableSlots;

  const DoctorModel({
    required this.id,
    required this.hospitalId,
    required this.name,
    required this.department,
    required this.qualification,
    required this.experienceYears,
    required this.consultationFee,
    this.consultationDurationMinutes = 15,
    required this.rating,
    required this.reviewCount,
    required this.isAvailableToday,
    this.isActive = true,
    required this.nextAvailableLabel,
    this.workingHoursLabel = '09:00 AM - 06:00 PM',
    this.workingDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    this.breakTimes = const ['01:00 PM - 02:00 PM'],
    this.leaveDates = const [],
    this.blockedSlots = const [],
    this.availableDates = const [],
    required this.languages,
    required this.bio,
    this.photoUrl,
    required this.availableSlots,
  });

  DoctorModel copyWith({
    String? name,
    String? department,
    String? qualification,
    int? experienceYears,
    double? consultationFee,
    int? consultationDurationMinutes,
    bool? isAvailableToday,
    bool? isActive,
    String? nextAvailableLabel,
    String? workingHoursLabel,
    List<String>? workingDays,
    List<String>? breakTimes,
    List<String>? leaveDates,
    List<String>? blockedSlots,
    List<String>? availableDates,
    List<String>? languages,
    String? bio,
    String? photoUrl,
    List<String>? availableSlots,
  }) {
    return DoctorModel(
      id: id,
      hospitalId: hospitalId,
      name: name ?? this.name,
      department: department ?? this.department,
      qualification: qualification ?? this.qualification,
      experienceYears: experienceYears ?? this.experienceYears,
      consultationFee: consultationFee ?? this.consultationFee,
      consultationDurationMinutes:
          consultationDurationMinutes ?? this.consultationDurationMinutes,
      rating: rating,
      reviewCount: reviewCount,
      isAvailableToday: isAvailableToday ?? this.isAvailableToday,
      isActive: isActive ?? this.isActive,
      nextAvailableLabel: nextAvailableLabel ?? this.nextAvailableLabel,
      workingHoursLabel: workingHoursLabel ?? this.workingHoursLabel,
      workingDays: workingDays ?? this.workingDays,
      breakTimes: breakTimes ?? this.breakTimes,
      leaveDates: leaveDates ?? this.leaveDates,
      blockedSlots: blockedSlots ?? this.blockedSlots,
      availableDates: availableDates ?? this.availableDates,
      languages: languages ?? this.languages,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      availableSlots: availableSlots ?? this.availableSlots,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hospitalId': hospitalId,
        'name': name,
        'department': department,
        'qualification': qualification,
        'experienceYears': experienceYears,
        'consultationFee': consultationFee,
        'consultationDurationMinutes': consultationDurationMinutes,
        'rating': rating,
        'reviewCount': reviewCount,
        'isAvailableToday': isAvailableToday,
        'isActive': isActive,
        'nextAvailableLabel': nextAvailableLabel,
        'workingHoursLabel': workingHoursLabel,
        'workingDays': workingDays,
        'breakTimes': breakTimes,
        'leaveDates': leaveDates,
        'blockedSlots': blockedSlots,
        'availableDates': availableDates,
        'languages': languages,
        'bio': bio,
        'photoUrl': photoUrl,
        'availableSlots': availableSlots,
      };

  factory DoctorModel.fromJson(Map<String, dynamic> j) => DoctorModel(
        id: j['id'] as String,
        hospitalId: j['hospitalId'] as String? ?? 'hosp-1',
        name: j['name'] as String,
        department: j['department'] as String,
        qualification: j['qualification'] as String? ?? 'MBBS, MD',
        experienceYears: (j['experienceYears'] as num?)?.toInt() ?? 5,
        consultationFee: (j['consultationFee'] as num?)?.toDouble() ?? 500,
        consultationDurationMinutes:
            (j['consultationDurationMinutes'] as num?)?.toInt() ?? 15,
        rating: (j['rating'] as num?)?.toDouble() ?? 4.8,
        reviewCount: (j['reviewCount'] as num?)?.toInt() ?? 0,
        isAvailableToday: j['isAvailableToday'] as bool? ?? true,
        isActive: j['isActive'] as bool? ?? true,
        nextAvailableLabel:
            j['nextAvailableLabel'] as String? ?? 'Available Today',
        workingHoursLabel:
            j['workingHoursLabel'] as String? ?? '09:00 AM - 06:00 PM',
        workingDays: List<String>.from(
            j['workingDays'] ?? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']),
        breakTimes: List<String>.from(
            j['breakTimes'] ?? const ['01:00 PM - 02:00 PM']),
        leaveDates: List<String>.from(j['leaveDates'] ?? const []),
        blockedSlots: List<String>.from(j['blockedSlots'] ?? const []),
        availableDates: List<String>.from(j['availableDates'] ?? const []),
        languages: List<String>.from(j['languages'] ?? const ['English']),
        bio: j['bio'] as String? ?? '',
        photoUrl: j['photoUrl'] as String?,
        availableSlots: List<String>.from(j['availableSlots'] ?? const []),
      );
}
