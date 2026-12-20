enum ChatRole { user, assistant }

enum AiUrgency { normal, urgent }

class AiReply {
  const AiReply({
    required this.text,
    this.urgency = AiUrgency.normal,
    this.conversationId,
    this.relatedGuideId,
    this.relatedGuideTitle,
    this.suggestHospital = false,
    this.suggestLab = false,
    this.isDemo = true,
  });

  final String text;
  final AiUrgency urgency;
  final String? conversationId;
  final String? relatedGuideId;
  final String? relatedGuideTitle;
  final bool suggestHospital;
  final bool suggestLab;
  final bool isDemo;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.isDemo = true,
    this.isError = false,
    this.urgency = AiUrgency.normal,
    this.relatedGuideId,
    this.relatedGuideTitle,
    this.suggestHospital = false,
    this.suggestLab = false,
    this.failedPrompt,
  });

  final String id;
  final ChatRole role;
  final String text;
  final DateTime timestamp;
  final bool isDemo;
  final bool isError;
  final AiUrgency urgency;
  final String? relatedGuideId;
  final String? relatedGuideTitle;
  final bool suggestHospital;
  final bool suggestLab;
  final String? failedPrompt;
}
