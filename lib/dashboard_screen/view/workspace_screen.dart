import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/dashboard_screen/view/dashboard_screen.dart';
import 'package:autobiz_app/tickets/views/tickets_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum WorkspaceDestination { home, sites, activity, support }

typedef _WorkspaceState = ({
  WorkspaceDestination selected,
  Set<WorkspaceDestination> visited,
});

final _workspaceProvider = StateProvider.autoDispose<_WorkspaceState>(
  (ref) => (
    selected: WorkspaceDestination.home,
    visited: {WorkspaceDestination.home},
  ),
);

class WorkspaceScreen extends ConsumerWidget {
  const WorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(_workspaceProvider);
    void select(WorkspaceDestination destination) {
      if (workspace.selected == destination) return;
      ref.read(_workspaceProvider.notifier).state = (
        selected: destination,
        visited: {...workspace.visited, destination},
      );
    }

    return PopScope(
      canPop: workspace.selected == WorkspaceDestination.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && workspace.selected != WorkspaceDestination.home) {
          select(WorkspaceDestination.home);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: IndexedStack(
          index: workspace.selected.index,
          children: [
            for (final destination in WorkspaceDestination.values)
              TickerMode(
                enabled: destination == workspace.selected,
                child: workspace.visited.contains(destination)
                    ? switch (destination) {
                        WorkspaceDestination.home => DashboardScreen(
                          onWebsites: () => select(WorkspaceDestination.sites),
                          onTransactions: () =>
                              select(WorkspaceDestination.activity),
                        ),
                        WorkspaceDestination.sites => const WebsitesScreen(),
                        WorkspaceDestination.activity =>
                          const TransactionsScreen(),
                        WorkspaceDestination.support => const TicketsScreen(),
                      }
                    : const SizedBox.shrink(),
              ),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.5),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: NavigationBarTheme(
                  data: NavigationBarTheme.of(context).copyWith(
                    indicatorColor: Colors.transparent,
                    labelTextStyle: WidgetStateProperty.resolveWith((states) {
                      final active = states.contains(WidgetState.selected);
                      return TextStyle(
                        fontSize: 12,
                        letterSpacing: 0,
                        color: active
                            ? AppColors.link
                            : AppColors.textSecondary,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      );
                    }),
                  ),
                  child: NavigationBar(
                    height: 68,
                    selectedIndex: workspace.selected.index,
                    onDestinationSelected: (index) =>
                        select(WorkspaceDestination.values[index]),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(CupertinoIcons.house),
                        selectedIcon: Icon(CupertinoIcons.house_fill),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(CupertinoIcons.globe),
                        label: 'Sites',
                      ),
                      NavigationDestination(
                        icon: Icon(CupertinoIcons.chart_bar),
                        selectedIcon: Icon(CupertinoIcons.chart_bar_fill),
                        label: 'Activity',
                      ),
                      NavigationDestination(
                        icon: Icon(CupertinoIcons.chat_bubble_2),
                        selectedIcon: Icon(CupertinoIcons.chat_bubble_2_fill),
                        label: 'Support',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
