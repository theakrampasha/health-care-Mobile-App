import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/booking_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/status_badge.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;

  const DoctorDetailScreen({super.key, required this.doctorId});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  int _selectedDayOffset = 0;
  String? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final hospitalProv = context.watch<HospitalProvider>();
    final doctor = hospitalProv.findDoctorById(widget.doctorId);

    if (doctor == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Doctor Profile')),
        body: const Center(child: Text('Doctor not found.')),
      );
    }

    final selectedDate =
        DateTime.now().add(Duration(days: _selectedDayOffset));

    return Scaffold(
      appBar: AppBar(title: const Text('Doctor Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                    child: Text(
                      doctor.name.replaceAll('Dr. ', '').substring(0, 1),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          doctor.department,
                          style: const TextStyle(
                            color: AppTheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.qualification,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppTheme.mutedText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Experience',
                  value: '${doctor.experienceYears} yrs',
                  icon: Icons.workspace_premium_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'Rating',
                  value: '${doctor.rating} (${doctor.reviewCount})',
                  icon: Icons.star_outline_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'Fee',
                  value: '₹${doctor.consultationFee.toInt()}',
                  icon: Icons.payments_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'About Doctor',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            doctor.bio,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.mutedText, height: 1.5),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: doctor.languages
                .map((lang) =>
                    StatusBadge(label: lang, color: AppTheme.primary))
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Select Date',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(4, (offset) {
              final d = DateTime.now().add(Duration(days: offset));
              final selected = _selectedDayOffset == offset;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: offset < 3 ? 8 : 0),
                  child: ChoiceChip(
                    label: Column(
                      children: [
                        Text(DateFormat('EEE').format(d)),
                        Text(
                          DateFormat('dd MMM').format(d),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() {
                      _selectedDayOffset = offset;
                      _selectedSlot = null;
                    }),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          Text(
            'Available Time Slots',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: doctor.availableSlots.map((slot) {
              final isSelected = _selectedSlot == slot;
              return ChoiceChip(
                label: Text(slot),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedSlot = slot),
              );
            }).toList(),
          ),
        ],
      ),
      bottomSheet: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _selectedSlot == null
                ? null
                : () {
                    final appt = context
                        .read<BookingProvider>()
                        .bookDemoAppointment(
                          hospital: hospitalProv.selectedHospital,
                          doctor: doctor,
                          date: selectedDate,
                          slotLabel: _selectedSlot!,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Booked ${appt.id} (Token ${appt.tokenNumber})'),
                      ),
                    );
                    context.go('/patient/bookings');
                  },
            child: Text(
              _selectedSlot == null
                  ? 'Select a Slot to Book'
                  : 'Confirm Booking • ₹${doctor.consultationFee.toInt()}',
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primary, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall
                  ?.copyWith(color: AppTheme.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
