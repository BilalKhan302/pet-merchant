import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/colors.dart';
import '../../viewModels/homeProvider/main_provider.dart';
import '../../viewModels/languageProvider/language_provider.dart';
import 'home_screen.dart';
import 'order_screen.dart';
import 'serve_screen.dart';
import '../dataScreens/data_analysis_screen.dart';
import '../settingsScreens/system_settings_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(mainScreenProvider);
    final mainNotifier = ref.read(mainScreenProvider.notifier);

    final List<Widget> screens = [
      const HomeScreen(),
      const OrderScreen(),
      const ServeScreen(),
      const DataAnalysisScreen(),
      const SystemSettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: selectedIndex,
        onTap: (index) => mainNotifier.setIndex(index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: ref.tr('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month),
            label: ref.tr('nav_order'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.content_cut),
            label: ref.tr('nav_serve'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: ref.tr('nav_data'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: ref.tr('nav_setup'),
          ),
        ],
      ),
    );
  }
}
