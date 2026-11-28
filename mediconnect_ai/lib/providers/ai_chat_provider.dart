import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/chat_message_model.dart';
import '../models/doctor_model.dart';

class AiChatProvider extends ChangeNotifier {
  String _selectedLanguage = 'English';
  bool _isTyping = false;
  bool _escalatedToHuman = false;
  final List<ChatMessageModel> _messages = [
    ChatMessageModel(
      id: 'm-1',
      sender: ChatSender.ai,
      text:
          'Hello! I am MediConnect AI Assistant (Demo Mode). I can help you find doctors, check real-time slots, book or reschedule appointments, and check your queue token.',
      timestamp: DateTime.now(),
    ),
  ];

  String get selectedLanguage => _selectedLanguage;
  bool get isTyping => _isTyping;
  bool get escalatedToHuman => _escalatedToHuman;
  List<ChatMessageModel> get messages => List.unmodifiable(_messages);

  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    _messages.add(ChatMessageModel(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      sender: ChatSender.user,
      text: trimmed,
      timestamp: DateTime.now(),
    ));
    _isTyping = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 700));
    _isTyping = false;

    final lower = trimmed.toLowerCase();
    if (lower.contains('chest pain') ||
        lower.contains('emergency') ||
        lower.contains('bleeding')) {
      _escalatedToHuman = true;
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'If you are experiencing urgent or severe symptoms, please call emergency services (108 / 112) or visit the nearest Emergency Department immediately. I am connecting you to our hospital reception desk now.',
        timestamp: DateTime.now(),
        cardType: ChatCardType.humanEscalation,
      ));
    } else if (lower.contains('human') || lower.contains('reception')) {
      _escalatedToHuman = true;
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'I have created a support handoff ticket and paused automated responses. A hospital receptionist will join this conversation shortly.',
        timestamp: DateTime.now(),
        cardType: ChatCardType.humanEscalation,
      ));
    } else if (lower.contains('cardio') ||
        lower.contains('heart') ||
        lower.contains('book') ||
        lower.contains('doctor')) {
      final DoctorModel doc = DemoData.doctors.first;
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'I found ${doc.name} (${doc.department}) available today at MediConnect Super Specialty Hospital. Please select a verified slot to confirm:',
        timestamp: DateTime.now(),
        cardType: ChatCardType.doctorRecommendation,
        recommendedDoctor: doc,
        suggestedSlots: doc.availableSlots.take(4).toList(),
      ));
    } else if (lower.contains('token') || lower.contains('queue')) {
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'Your active token C-14 with Dr. Ananya Rao is 3 patients away. Estimated waiting time is ~18 minutes.',
        timestamp: DateTime.now(),
      ));
    } else {
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            'I can help you book with Cardiology, General Medicine, Orthopedics, Pediatrics, or check your live token. Tap a quick action below or tell me which specialist you need.',
        timestamp: DateTime.now(),
      ));
    }
    notifyListeners();
  }

  void confirmSlotInChat(DoctorModel doctor, String slot) {
    final ref = 'APT-AI-${DateTime.now().millisecondsSinceEpoch % 10000}';
    _messages.add(ChatMessageModel(
      id: 'ai-conf-${DateTime.now().millisecondsSinceEpoch}',
      sender: ChatSender.ai,
      text:
          'Appointment confirmed with ${doctor.name} at $slot. Please complete the consultation fee (₹${doctor.consultationFee.toInt()}) or pay at reception.',
      timestamp: DateTime.now(),
      cardType: ChatCardType.bookingConfirmation,
      recommendedDoctor: doctor,
      selectedSlot: slot,
      bookingReference: ref,
    ));
    notifyListeners();
  }

  void clearChat() {
    _escalatedToHuman = false;
    _messages.clear();
    _messages.add(ChatMessageModel(
      id: 'm-reset',
      sender: ChatSender.ai,
      text:
          'Conversation cleared. How can I assist you with your healthcare needs today?',
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }
}
