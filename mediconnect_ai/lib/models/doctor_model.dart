class DoctorModel {
  final String id;
  final String hospitalId;
  final String name;
  final String department;
  final String qualification;
  final int experienceYears;
  final double consultationFee;
  final double rating;
  final int reviewCount;
  final bool isAvailableToday;
  final String nextAvailableLabel;
  final List<String> languages;
  final String bio;
  final List<String> availableSlots;

  const DoctorModel({
    required this.id,
    required this.hospitalId,
    required this.name,
    required this.department,
    required this.qualification,
    required this.experienceYears,
    required this.consultationFee,
    required this.rating,
    required this.reviewCount,
    required this.isAvailableToday,
    required this.nextAvailableLabel,
    required this.languages,
    required this.bio,
    required this.availableSlots,
  });
}
