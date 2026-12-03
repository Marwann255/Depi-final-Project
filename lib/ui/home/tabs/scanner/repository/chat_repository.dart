import 'package:pharoh_lense/core/service/ai_service.dart';

abstract class ChatRepository {
  Stream<String> sendMessage(String prompt);
}

class AiChatRepository implements ChatRepository {
  AiChatRepository({AiService? aiService}) : _aiService = aiService ?? AiService();

  final AiService _aiService;

  @override
  Stream<String> sendMessage(String prompt) => _aiService.send(prompt);
}
