import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/ui/home/tabs/settings/model/setting_action_model.dart';

enum SettingsStatus { initial, loading, loaded, error }

class SettingsState {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.sections = const [],
    this.signedOut = false,
    this.errorMessage,
  });

  final SettingsStatus status;
  final List<SettingSectionModel> sections;
  final bool signedOut;
  final String? errorMessage;

  SettingsState copyWith({
    SettingsStatus? status,
    List<SettingSectionModel>? sections,
    bool? signedOut,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      sections: sections ?? this.sections,
      signedOut: signedOut ?? this.signedOut,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingsState &&
        other.status == status &&
        listEquals(other.sections, sections) &&
        other.signedOut == signedOut &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode =>
      Object.hash(status, Object.hashAll(sections), signedOut, errorMessage);
}
