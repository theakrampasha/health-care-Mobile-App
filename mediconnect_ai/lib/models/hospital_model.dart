class HospitalModel {
  final String id;
  final String name;
  final String branchName;
  final String city;
  final String address;
  final String phone;
  final double rating;
  final bool is24x7;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.branchName,
    required this.city,
    required this.address,
    required this.phone,
    required this.rating,
    this.is24x7 = true,
  });
}

class DepartmentModel {
  final String id;
  final String name;
  final String iconName;
  final int doctorCount;

  const DepartmentModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.doctorCount,
  });
}
