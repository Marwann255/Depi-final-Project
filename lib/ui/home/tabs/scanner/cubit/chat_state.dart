import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/model/message_mode.dart';

class ChatState {
  const ChatState({
    this.messages = const [],
    this.isSending = false,
    this.artifactTitle,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final String? artifactTitle;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    String? artifactTitle,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      artifactTitle: artifactTitle ?? this.artifactTitle,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatState &&
        listEquals(other.messages, messages) &&
        other.isSending == isSending &&
        other.artifactTitle == artifactTitle;
  }

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(messages), isSending, artifactTitle);
}
