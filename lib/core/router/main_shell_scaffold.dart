import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakina/core/router/immersive_reading.dart';
import 'package:sakina/core/services/haptics_service.dart';
import 'package:sakina/core/theme/app_tokens.dart';
import 'package:sakina/features/audio/audio.dart';

/// Bottom navigation around the four tabs. Each tab keeps its own stack.
class MainShellScaffold extends ConsumerWidget {
  const MainShellScaffold({required this.shell, super.key});

  static const int _quranIndex = 1;

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReadingFullScreen =
        shell.currentIndex == _quranIndex &&
        ref.watch(immersiveReadingProvider);
    return Scaffold(
      body: shell,
      bottomNavigationBar: isReadingFullScreen
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayer(),
                  NavigationBar(
                    selectedIndex: shell.currentIndex,
                    animationDuration: AppMotion.standard,
                    onDestinationSelected: (index) {
                      ref.read(hapticsServiceProvider).selection();
                      // Tapping the current tab again returns to its first screen.
                      shell.goBranch(
                        index,
                        initialLocation: index == shell.currentIndex,
                      );
                    },
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.wb_sunny_outlined),
                        selectedIcon: Icon(Icons.wb_sunny),
                        label: 'اليوم',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book),
                        label: 'المصحف',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.schedule_outlined),
                        selectedIcon: Icon(Icons.schedule),
                        label: 'المواقيت',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.spa_outlined),
                        selectedIcon: Icon(Icons.spa),
                        label: 'الزاد',
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
