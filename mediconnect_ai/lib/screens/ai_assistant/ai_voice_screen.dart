import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/status_badge.dart';

enum VoiceState { listening, processing, speaking }

class AiVoiceScreen extends StatefulWidget {
  const AiVoiceScreen({super.key});

  @override
  State<AiVoiceScreen> createState() => _AiVoiceScreenState();
}

class _AiVoiceScreenState extends State<AiVoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbController;
  VoiceState _voiceState = VoiceState.listening;
  String _language = 'English';
  bool _isMuted = false;
  bool _showBookedCard = false;

  String _transcript = 'Listening... "Book a cardiology appointment today"';
  String _aiResponse =
      'I found Dr. Ananya Rao available at 4:00 PM today. Shall I confirm?';

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  void _cycleDemoState(String doctorName, String slotLabel) {
    setState(() {
      if (_voiceState == VoiceState.listening) {
        _voiceState = VoiceState.processing;
        _transcript = '"Yes, please confirm $slotLabel with $doctorName"';
      } else if (_voiceState == VoiceState.processing) {
        _voiceState = VoiceState.speaking;
        _aiResponse =
            'Your appointment with $doctorName at $slotLabel is confirmed (Demo). Token C-18.';
        _showBookedCard = true;
      } else {
        _voiceState = VoiceState.listening;
        _aiResponse =
            'I found $doctorName available at $slotLabel today. Shall I confirm?';
        _showBookedCard = false;
      }
    });
  }

  String get _statusLabel {
    switch (_voiceState) {
      case VoiceState.listening:
        return 'Listening...';
      case VoiceState.processing:
        return 'Processing with Supervisor Agent...';
      case VoiceState.speaking:
        return 'Speaking';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeDocs = context.watch<HospitalProvider>().filteredDoctors;
    final activeDoc = activeDocs.isNotEmpty ? activeDocs.first : null;
    final docName = activeDoc?.name ?? 'No active doctor';
    final docSlot = (activeDoc != null && activeDoc.availableSlots.isNotEmpty)
        ? activeDoc.availableSlots.first
        : '4:00 PM';

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.darkBackground,
        foregroundColor: Colors.white,
        title: const Text('AI Voice Assistant'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: AppTheme.darkSurface,
              value: _language,
              style: const TextStyle(color: Colors.white),
              items: const ['English', 'Kannada', 'Hindi']
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _language = v);
              },
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              StatusBadge(label: _statusLabel, color: AppTheme.accent),
              const Spacer(),

              // Animated AI Orb
              GestureDetector(
                onTap: () => _cycleDemoState(docName, docSlot),
                child: AnimatedBuilder(
                  animation: _orbController,
                  builder: (context, child) {
                    final scale = 1.0 + (_orbController.value * 0.14);
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 156,
                        height: 156,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              AppTheme.primary,
                              AppTheme.accent,
                              AppTheme.secondary,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accent.withValues(alpha: 0.45),
                              blurRadius: 36,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                          size: 58,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Audio Waveform Bars
              AnimatedBuilder(
                animation: _orbController,
                builder: (context, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(12, (i) {
                      final h = 10 +
                          24 *
                              (0.5 +
                                  0.5 *
                                      sin(_orbController.value * pi * 2 + i));
                      return Container(
                        width: 4,
                        height: _isMuted ? 6 : h,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  );
                },
              ),
              const Spacer(),

              // Live Transcription & AI Response
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You ($_language):',
                      style: const TextStyle(
                          color: AppTheme.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(_transcript,
                        style: const TextStyle(color: Colors.white)),
                    const Divider(color: Colors.white12, height: 20),
                    const Text(
                      'MediConnect AI:',
                      style: TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(_aiResponse,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),

              if (_showBookedCard) ...[
                const SizedBox(height: 12),
                Card(
                  color: AppTheme.success.withValues(alpha: 0.16),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_rounded,
                        color: AppTheme.success),
                    title: Text(
                      'Confirmed: $docName • $docSlot',
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      'Token C-18 (Demo)',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    heroTag: 'mute',
                    backgroundColor: AppTheme.darkSurface,
                    foregroundColor: Colors.white,
                    onPressed: () => setState(() => _isMuted = !_isMuted),
                    child: Icon(
                        _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded),
                  ),
                  FloatingActionButton.extended(
                    heroTag: 'sim',
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    onPressed: () => _cycleDemoState(docName, docSlot),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Simulate Step'),
                  ),
                  FloatingActionButton(
                    heroTag: 'end',
                    backgroundColor: AppTheme.error,
                    foregroundColor: Colors.white,
                    onPressed: () => context.pop(),
                    child: const Icon(Icons.call_end_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
