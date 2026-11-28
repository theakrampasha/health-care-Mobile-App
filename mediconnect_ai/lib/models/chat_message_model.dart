import 'doctor_model.dart';

enum ChatSender { user, ai, system }

enum ChatCardType {
  none,
  doctorRecommendation,
  slotSelection,
  bookingConfirmation,
  paymentLink,
  humanEscalation,
}

class ChatMessageModel {
  final String id;
  final ChatSender sender;
  final String text;
  final DateTime timestamp;
  final ChatCardType cardType;
  final DoctorModel? recommendedDoctor;
  final List<String>? suggestedSlots;
  final String? selectedSlot;
  final String? bookingReference;

  const ChatMessageModel({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.cardType = ChatCardType.none,
    this.recommendedDoctor,
    this.suggestedSlots,
    this.selectedSlot,
    this.bookingReference,
  });
}
