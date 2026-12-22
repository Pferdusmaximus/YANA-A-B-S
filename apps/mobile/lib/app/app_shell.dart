import 'package:flutter/material.dart';

import '../core/language/l10n.dart';
import '../features/chatbot/chatbot.dart';
import '../features/map/map.dart';
import '../homeansicht.dart';
import '../menu_ansicht.dart';
import 'app_theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const StartMenu(),
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(onMenu: () => _scaffoldKey.currentState?.openDrawer()),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  // active: erst beim Öffnen des Karten-Tabs nach dem
                  // Standort fragen.
                  MapView(active: _index == 0),
                  const HomeView(),
                  const ChatPlaceholder(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onMenu});

  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: context.l10n.menu,
            icon: const Icon(Icons.format_list_bulleted, size: 28),
            color: yanaPurple,
            onPressed: onMenu,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget navButton({
      required int itemIndex,
      required String tooltip,
      required IconData icon,
    }) {
      final selected = index == itemIndex;
      return IconButton(
        tooltip: tooltip,
        iconSize: 30,
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return selected || states.contains(WidgetState.hovered)
                ? yanaPurple
                : const Color.fromARGB(255, 194, 151, 197);
          }),
          overlayColor: const WidgetStatePropertyAll(Color.fromARGB(0, 191, 32, 32)),
        ),
        icon: Icon(icon),
        onPressed: () => onChanged(itemIndex),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navButton(
              itemIndex: 0,
              tooltip: context.l10n.navMap,
              icon: Icons.explore_outlined,
            ),
            navButton(
              itemIndex: 1,
              tooltip: context.l10n.navHome,
              icon: Icons.home,
            ),
            navButton(
              itemIndex: 2,
              tooltip: context.l10n.navHelpBot,
              icon: Icons.help,
            ),
          ],
        ),
      ),
    );
  }
}
