import 'package:material_ui/material_ui.dart';
import '../core/constants/demo_data.dart';
import '../models/chat_message_model.dart';
import '../models/doctor_model.dart';
import '../services/ai_chat_api_service.dart';

class AiChatProvider extends ChangeNotifier {
  final AiChatApiService? _api;
  final String _sessionId = 'app-${DateTime.now().millisecondsSinceEpoch}';

  AiChatProvider({this._api});

  String _selectedLanguage = 'English';
  bool _isTyping = false;
  bool _escalatedToHuman = false;
  final List<ChatMessageModel> _messages = [
    ChatMessageModel(
      id: 'm-1',
      sender: ChatSender.ai,
      text:
          'Hello! I am MediConnect AI Assistant. I can help you find doctors, check real-time slots, book or reschedule appointments, and check your queue token.',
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

  Future<void> sendMessage(String text, {int hospitalId = 1, int? patientId}) async {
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

    if (_api != null) {
      try {
        final data = await _api.sendMessage(
          sessionId: _sessionId,
          hospitalId: hospitalId,
          patientId: patientId,
          message: trimmed,
          language: _selectedLanguage,
        );
        _isTyping = false;
        final escalated = data['escalated_to_human'] as bool? ?? false;
        if (escalated) _escalatedToHuman = true;
        _messages.add(ChatMessageModel(
          id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
          sender: ChatSender.ai,
          text: data['reply'] as String? ?? 'Done.',
          timestamp: DateTime.now(),
          cardType: escalated
              ? ChatCardType.humanEscalation
              : ChatCardType.none,
        ));
        notifyListeners();
        return;
      } catch (_) {
        // Fall through to Demo Mode fallback if FastAPI is offline.
      }
    }

    await Future.delayed(const Duration(milliseconds: 500));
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
            '[Demo Fallback] I found ${doc.name} (${doc.department}) available today. Please select a slot to confirm:',
        timestamp: DateTime.now(),
        cardType: ChatCardType.doctorRecommendation,
        recommendedDoctor: doc,
        suggestedSlots: doc.availableSlots.take(4).toList(),
      ));
    } else {
      _messages.add(ChatMessageModel(
        id: 'ai-${DateTime.now().millisecondsSinceEpoch}',
        sender: ChatSender.ai,
        text:
            '[Demo Fallback] I can help you book with Cardiology, General Medicine, Orthopedics, or connect you to a human receptionist.',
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
