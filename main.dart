import 'package:flutter/material.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/size_guide_screen.dart';
import 'screens/bag_screen.dart';
import 'screens/profile_settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(VerveFitApp());
}

class VerveFitApp extends StatefulWidget {
  const VerveFitApp({super.key});

  @override
  State<VerveFitApp> createState() => _VerveFitAppState();
}

class _VerveFitAppState extends State<VerveFitApp> {
  final AppState appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'VerveFit — Virtual Size Guide Store',
          debugShowCheckedModeBanner: false,
          theme: VerveTheme.buildTheme(
            highContrast: appState.highContrast,
            largeText: appState.largeText,
          ),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(appState.largeText ? 1.15 : 1.0),
                disableAnimations: appState.reducedMotion,
              ),
              child: child!,
            );
          },
          home: OnboardingScreen(appState: appState),
        );
      },
    );
  }
}

/// Main 5-Tab Navigation Shell (Material 3 Thumb-Zone NavigationBar)
class MainNavigationShell extends StatefulWidget {
  final AppState appState;
  final int initialIndex;

  const MainNavigationShell({super.key, required this.appState, this.initialIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final pages = [
      HomeScreen(appState: s, onNavigateTab: (i) => setState(() => _index = i)),
      CatalogScreen(appState: s),
      SizeGuideScreen(appState: s),
      BagScreen(appState: s, onShopNow: () => setState(() => _index = 1)),
      ProfileSettingsScreen(appState: s),
    ];

    return AnimatedBuilder(
      animation: s,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: VerveTheme.border)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search_rounded),
                  label: 'Explore',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.straighten_outlined),
                  selectedIcon: Icon(Icons.straighten_rounded),
                  label: 'Fit Guide',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: s.cartCount > 0,
                    backgroundColor: VerveTheme.terracotta,
                    label: Text('${s.cartCount}'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: s.cartCount > 0,
                    backgroundColor: VerveTheme.terracotta,
                    label: Text('${s.cartCount}'),
                    child: const Icon(Icons.shopping_bag_rounded),
                  ),
                  label: 'Bag',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
