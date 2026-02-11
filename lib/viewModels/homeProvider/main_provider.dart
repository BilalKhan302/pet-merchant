import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainScreenNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final mainScreenProvider = NotifierProvider<MainScreenNotifier, int>(() {
  return MainScreenNotifier();
});
