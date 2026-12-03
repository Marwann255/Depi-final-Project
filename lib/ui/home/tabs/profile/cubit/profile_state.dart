import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';

enum ProfileStatus { initial, loading, loaded, error }

class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.isSaving = false,
    this.signedOut = false,
    this.errorMessage,
    this.actionMessage,
  });

  final ProfileStatus status;
  final UserProfileModel? profile;
  final bool isSaving;
  final bool signedOut;
  final String? errorMessage;
  final String? actionMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfileModel? profile,
    bool? isSaving,
    bool? signedOut,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      signedOut: signedOut ?? this.signedOut,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfileState &&
        other.status == status &&
        other.profile == profile &&
        other.isSaving == isSaving &&
        other.signedOut == signedOut &&
        other.errorMessage == errorMessage &&
        other.actionMessage == actionMessage;
  }

  @override
  int get hashCode => Object.hash(
    status,
    profile,
    isSaving,
    signedOut,
    errorMessage,
    actionMessage,
  );
}
