import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/service/artifact_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/model/message_mode.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/chat_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository) : super(const ChatState());

  final ChatRepository _repository;
  String? _contextPrefix;

  void initContext(Object? args) {
    if (args is! Map) return;
    final rawId = args['id'];
    final id = rawId is int ? rawId : int.tryParse('$rawId');
    final titleArg = args['title']?.toString();

    if (id != null) {
      final artifact = ArtifactRepository.byId(id);
      final title = artifact?['title']?.toString() ?? titleArg ?? 'Artifact #$id';
      final period = artifact?['period']?.toString() ?? 'Unknown period';
      final category = artifact?['category']?.toString() ?? 'Artifact';
      _contextPrefix =
          'Context: objectId $id, title "$title", period "$period", category "$category".\n';
      if (!isClosed) {
        emit(state.copyWith(artifactTitle: title));
      }
    } else if (titleArg != null && titleArg.isNotEmpty) {
      _contextPrefix = 'Context: landmark or site "$titleArg".\n';
      if (!isClosed) {
        emit(state.copyWith(artifactTitle: titleArg));
      }
    }
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || state.isSending) return;

    emit(
      state.copyWith(
        isSending: true,
        messages: [
          ...state.messages,
          ChatMessage(text: text, role: MessageRole.user),
          const ChatMessage(text: '', role: MessageRole.coach),
        ],
      ),
    );

    final prompt = _contextPrefix != null && state.messages.length <= 2
        ? '$_contextPrefix$text'
        : text;

    var gotText = false;
    try {
      await for (final chunk in _repository.sendMessage(prompt)) {
        if (isClosed) return;
        gotText = true;
        _updateLast((m) => m.copyWith(text: m.text + chunk));
      }
      if (!gotText && !isClosed) {
        _updateLast(
          (m) =>
              m.copyWith(text: 'No response. Try rephrasing.', isError: true),
        );
      }
    } catch (e) {
      debugPrint('AI error: $e');
      if (isClosed) return;
      _updateLast(
        (m) =>
            m.copyWith(text: 'Something went wrong. Try again.', isError: true),
      );
    } finally {
      if (!isClosed) emit(state.copyWith(isSending: false));
    }
  }

  void _updateLast(ChatMessage Function(ChatMessage) update) {
    final list = [...state.messages];
    list[list.length - 1] = update(list.last);
    emit(state.copyWith(messages: list));
  }
}
