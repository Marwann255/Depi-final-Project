import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/ui/home/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({int initialIndex = 0})
      : super(HomeState(currentIndex: initialIndex));

  void selectTab(int index) {
    if (isClosed || index == state.currentIndex) return;
    emit(state.copyWith(currentIndex: index));
  }
}
