// ignore_for_file: deprecated_member_use, avoid_print

import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/tickets/views/create_tickets.dart';
import 'package:autobiz_app/tickets/views/detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_notifier.dart';
import 'package:autobiz_app/utils/enums.dart';

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(
      () => ref.read(listTicketsNotifierProvider.notifier).listTickets(),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _switchToAllTicketsTab() {
    _tabController.animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Support Tickets'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Create Ticket'),
            Tab(text: 'All Tickets'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          CreateTicketTab(onTicketCreated: _switchToAllTicketsTab),
          AllTicketsTab(),
        ],
      ),
    );
  }
}

class AllTicketsTab extends ConsumerStatefulWidget {
  const AllTicketsTab({super.key});

  @override
  ConsumerState<AllTicketsTab> createState() => _AllTicketsTabState();
}

class _AllTicketsTabState extends ConsumerState<AllTicketsTab> {
  String selectedStatus = 'all';

  @override
  Widget build(BuildContext context) {
    final listTicketsState = ref.watch(listTicketsNotifierProvider);
    final isLoading = listTicketsState.listTicketsState == LoadState.loading;
    final hasError = listTicketsState.errorMessage != null;
    final tickets = listTicketsState.listTicketsResponse?.data?.tickets ?? [];

    print('🎯 UI State check:');
    print('🎯 Total tickets in UI: ${tickets.length}');
    print('📋 isLoading: $isLoading');
    print('📋 hasError: $hasError');

    // Debug: Print all ticket statuses
    for (var ticket in tickets) {
      print(
        '🔍 Ticket: ${ticket.title} | Status: "${ticket.status}" | Status lowercase: "${ticket.status?.toLowerCase()}" | Status trimmed: "${ticket.status?.trim().toLowerCase()}"',
      );
    }

    // FIXED: Better filtering with trim and lowercase
    final filteredTickets = selectedStatus == 'all'
        ? tickets
        : tickets.where((ticket) {
            final ticketStatus = ticket.status?.trim().toLowerCase() ?? '';
            final matches = ticketStatus == selectedStatus;
            print(
              '🔎 Filtering - Ticket: ${ticket.title} | Status: "$ticketStatus" | Selected: "$selectedStatus" | Matches: $matches',
            );
            return matches;
          }).toList();

    print(
      '✅ Filtered tickets count: ${filteredTickets.length} (filter: $selectedStatus)',
    );

    return Column(
      children: [
        // Status Filter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                SizedBox(width: 8),
                _buildFilterChip('Pending', 'pending'),
                SizedBox(width: 8),
                _buildFilterChip('Completed', 'completed'),
              ],
            ),
          ),
        ),

        // Tickets List
        Expanded(
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : hasError
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red),
                        SizedBox(height: 16),
                        Text(
                          'Error loading tickets',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          listTicketsState.errorMessage!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(listTicketsNotifierProvider.notifier)
                              .listTickets(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : filteredTickets.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primarySoft,
                        foregroundColor: AppColors.primary,
                        child: Icon(Icons.support_agent_outlined),
                      ),
                      SizedBox(height: 16),
                      Text(
                        selectedStatus == 'all'
                            ? 'No tickets found'
                            : 'No ${selectedStatus.replaceAll('_', ' ')} tickets',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        selectedStatus == 'all'
                            ? 'Create your first support ticket'
                            : 'Try selecting a different status',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () => ref
                      .read(listTicketsNotifierProvider.notifier)
                      .listTickets(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: filteredTickets.length,
                    itemBuilder: (context, index) {
                      final ticket = filteredTickets[index];
                      return TicketCard(ticket: ticket);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = selectedStatus == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            selectedStatus = value;
            print('🎯 Selected status changed to: $selectedStatus');
          });
        }
      },
      backgroundColor: Colors.white,
      selectedColor: AppColors.primarySoft,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 13,
      ),
      checkmarkColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      side: const BorderSide(color: AppColors.border),
    );
  }
}

class TicketCard extends StatelessWidget {
  final Ticket ticket;

  const TicketCard({super.key, required this.ticket});

  Color _getStatusColor(String? status) {
    switch (status?.trim().toLowerCase()) {
      case 'completed':
        return AppColors.success;
      case 'pending':
        return const Color(0xFF8A520C);
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getPriorityColor(String? priority) {
    switch (priority?.trim().toLowerCase()) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return const Color(0xFF8A520C);
      case 'low':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatStatus(String? status) {
    if (status == null) return 'UNKNOWN';
    return status.trim().replaceAll('_', ' ').toUpperCase();
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final statusColor = _getStatusColor(ticket.status);
    final priorityColor = _getPriorityColor(ticket.priority);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TicketDetailScreen(ticket: ticket),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.primary,
                child: Icon(Icons.support_agent_outlined, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.title ?? 'Untitled',
                      style: text.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    DefaultTextStyle.merge(
                      style: text.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 3,
                        children: [
                          Text(ticket.ticketNumber ?? '#${ticket.id ?? 'N/A'}'),
                          Text(_formatDate(ticket.createdAt)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _badge(_formatStatus(ticket.status), statusColor),
                        if (ticket.priority case final priority?
                            when priority.trim().isNotEmpty)
                          _badge(priority.trim().toUpperCase(), priorityColor),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
