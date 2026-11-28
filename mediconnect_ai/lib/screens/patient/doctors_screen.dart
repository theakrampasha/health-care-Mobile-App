import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/doctor_card.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hospitalProv = context.watch<HospitalProvider>();
    final doctors = hospitalProv.filteredDoctors;

    return Scaffold(
      appBar: AppBar(title: const Text('Find Doctors')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: hospitalProv.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search doctor name or specialization...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Available Today'),
                  selected: hospitalProv.availableTodayOnly,
                  onSelected: hospitalProv.toggleAvailableToday,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: hospitalProv.selectedDepartment == 'All',
                          onSelected: (_) =>
                              hospitalProv.selectDepartment('All'),
                        ),
                        const SizedBox(width: 6),
                        ...hospitalProv.activeDepartments.map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(d.name),
                              selected:
                                  hospitalProv.selectedDepartment == d.name,
                              onSelected: (_) =>
                                  hospitalProv.selectDepartment(d.name),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: doctors.isEmpty
                ? const Center(
                    child: Text('No doctors match your current filters.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: doctors.length,
                    itemBuilder: (context, index) {
                      final doc = doctors[index];
                      return DoctorCard(
                        doctor: doc,
                        onTap: () => context.push('/patient/doctor/${doc.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
