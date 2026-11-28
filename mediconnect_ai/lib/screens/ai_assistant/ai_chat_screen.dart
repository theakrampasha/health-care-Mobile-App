import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/chat_message_model.dart';
import '../../providers/ai_chat_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/status_badge.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    _textController.clear();
    context.read<AiChatProvider>().sendMessage(text);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatProv = context.watch<AiChatProvider>();
    final hospitalProv = context.read<HospitalProvider>();
    final bookingProv = context.read<BookingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.14),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('MediConnect AI', style: TextStyle(fontSize: 16)),
                Text(
                  chatProv.escalatedToHuman
                      ? 'Human Receptionist Requested'
                      : 'Supervisor Agent • Online',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.secondary),
                ),
              ],
            ),
          ],
        ),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: chatProv.selectedLanguage,
              items: const ['English', 'Kannada', 'Hindi']
                  .map((l) => DropdownMenuItem(
                        value: l,
                        child: Text(l, style: const TextStyle(fontSize: 12)),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) chatProv.setLanguage(val);
              },
            ),
          ),
          IconButton(
            tooltip: 'Talk to Human Receptionist',
            onPressed: () => _send('Connect me to human receptionist'),
            icon: const Icon(Icons.support_agent_rounded),
          ),
          IconButton(
            tooltip: 'Clear Conversation',
            onPressed: chatProv.clearChat,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: DemoBanner(),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount:
                  chatProv.messages.length + (chatProv.isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatProv.messages.length && chatProv.isTyping) {
                  return const _TypingBubble();
                }
                final msg = chatProv.messages[index];
                final isUser = msg.sender == ChatSender.user;
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.84,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser
                          ? AppTheme.primary
                          : Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser
                          ? null
                          : Border.all(
                              color: Colors.grey.withValues(alpha: 0.22)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: TextStyle(
                            color: isUser ? Colors.white : null,
                            height: 1.4,
                          ),
                        ),
                        if (msg.cardType ==
                                ChatCardType.doctorRecommendation &&
                            msg.recommendedDoctor != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.recommendedDoctor!.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${msg.recommendedDoctor!.department} • ₹${msg.recommendedDoctor!.consultationFee.toInt()}',
                                  style: const TextStyle(
                                      fontSize: 12, color: AppTheme.mutedText),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: (msg.suggestedSlots ?? [])
                                      .map(
                                        (slot) => ActionChip(
                                          label: Text(slot),
                                          onPressed: () {
                                            final doc = msg.recommendedDoctor!;
                                            bookingProv.bookDemoAppointment(
                                              hospital:
                                                  hospitalProv.selectedHospital,
                                              doctor: doc,
                                              date: DateTime.now(),
                                              slotLabel: slot,
                                              channel: 'AI Chat',
                                            );
                                            chatProv.confirmSlotInChat(
                                                doc, slot);
                                          },
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (msg.cardType == ChatCardType.bookingConfirmation &&
                            msg.recommendedDoctor != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                      AppTheme.success.withValues(alpha: 0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const StatusBadge(
                                  label: 'CONFIRMED • DEMO',
                                  color: AppTheme.success,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${msg.recommendedDoctor!.name} • ${msg.selectedSlot}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                Text('Ref: ${msg.bookingReference}'),
                                const SizedBox(height: 8),
                                FilledButton.tonal(
                                  onPressed: () =>
                                      context.go('/patient/bookings'),
                                  child: const Text('View QR Pass & Pay'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Quick Suggestions
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                'Book Cardiologist today',
                'Check my token status',
                'Human receptionist',
              ]
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(s, style: const TextStyle(fontSize: 12)),
                        onPressed: () => _send(s),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          // Input Row
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => context.push('/patient/ai-voice'),
                    icon: const Icon(Icons.mic_rounded),
                    tooltip: 'Voice Assistant',
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Ask MediConnect AI...',
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () => _send(_textController.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text('MediConnect AI is checking verified tools...'),
      ),
    );
  }
}
