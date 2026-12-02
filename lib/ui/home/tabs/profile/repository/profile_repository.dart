import 'package:pharoh_lense/ui/home/tabs/profile/model/user_profile_model.dart';

abstract class ProfileRepository {
  Future<UserProfileModel> getProfile();
}

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository();

  @override
  Future<UserProfileModel> getProfile() async {
    return const UserProfileModel(
      id: 'user_guest',
      name: 'Pharoh Explorer',
      email: 'explorer@pharohlense.app',
    );
  }
}
