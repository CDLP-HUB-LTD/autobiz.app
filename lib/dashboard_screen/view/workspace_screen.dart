import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/dashboard_screen/view/dashboard_screen.dart';
import 'package:autobiz_app/tickets/views/tickets_screen.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/material.dart';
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
                          onMarketplace: () =>
                              select(WorkspaceDestination.sites),
                          onTransactions: () =>
                              select(WorkspaceDestination.activity),
                          onSupport: () => select(WorkspaceDestination.support),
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
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  shadowColor: const Color(0x24171A32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: NavigationBar(
                    selectedIndex: workspace.selected.index,
                    onDestinationSelected: (index) =>
                        select(WorkspaceDestination.values[index]),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.space_dashboard_outlined),
                        selectedIcon: Icon(Icons.space_dashboard_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.language_outlined),
                        selectedIcon: Icon(Icons.language_rounded),
                        label: 'Sites',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.receipt_long_outlined),
                        selectedIcon: Icon(Icons.receipt_long_rounded),
                        label: 'Activity',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.support_agent_outlined),
                        selectedIcon: Icon(Icons.support_agent_rounded),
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
