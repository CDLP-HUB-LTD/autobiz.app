import 'package:autobiz_app/data/rest_client.dart';
import 'package:intl/intl.dart';

import 'package:autobiz_app/tickets/presentation/list_ticket/list_ticket_response.dart';
import 'package:autobiz_app/tickets/views/create_tickets.dart';
import 'package:autobiz_app/tickets/views/detail_screen.dart';
import 'package:autobiz_app/tickets/views/faq_screen.dart';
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

  int _created = 0;

  void _switchToAllTicketsTab() {
    setState(() => _created++);
    _tabController.animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Support Tickets'),
        titleSpacing: 20,
        actions: [const FaqAction(), const SizedBox(width: 8)],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: AppColors.brandWash,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    dividerColor: Colors.transparent,
                    labelColor: AppColors.link,
                    unselectedLabelColor: AppColors.secondary,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    tabs: const [
                      Tab(text: 'New ticket'),
                      Tab(text: 'My tickets'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      CreateTicketTab(onTicketCreated: _switchToAllTicketsTab),
                      AllTicketsTab(key: ValueKey(_created)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AllTicketsTab extends ConsumerStatefulWidget {
  const AllTicketsTab({super.key});

  @override
  ConsumerState<AllTicketsTab> createState() => _AllTicketsTabState();
}

class _AllTicketsTabState extends ConsumerState<AllTicketsTab>
    with AutomaticKeepAliveClientMixin {
  String selectedStatus = 'all';
  int? _deleting;

  Future<void> _deleteTicket(Ticket ticket) async {
    final id = ticket.id;
    if (_deleting != null || id == null || id <= 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Delete ticket #$id?'),
        content: const Text(
          'This permanently deletes your support ticket. You can’t undo this action.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting != null) return;
    setState(() => _deleting = id);
    var deleted = false;
    try {
      deleted = await ref.read(restClientProvider).deletePendingTicket(id);
    } catch (_) {
      // The request may have reached the server. Reconcile with the list below.
    }
    if (!mounted) return;
    setState(() => _deleting = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Ticket deleted.'
              : 'Could not confirm deletion. Check the ticket status and try again.',
        ),
      ),
    );
    await ref.read(listTicketsNotifierProvider.notifier).listTickets();
  }

  final _search = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = ref.watch(listTicketsNotifierProvider);
    final data = state.listTicketsResponse?.data;
    final tickets = data?.tickets ?? const <Ticket>[];
    final query = _search.text.trim().toLowerCase();
    final filtered = tickets.where((ticket) {
      if (selectedStatus != 'all' &&
          ticket.status?.trim().toLowerCase() != selectedStatus) {
        return false;
      }
      return query.isEmpty ||
          [
            ticket.title,
            ticket.ticketNumber,
            '#${ticket.id ?? ""}',
          ].any((field) => field?.toLowerCase().contains(query) == true);
    }).toList();
    final page = data?.pagination?.page ?? 1;
    final more = page < (data?.pagination?.totalPages ?? 1);
    final notifier = ref.read(listTicketsNotifierProvider.notifier);
    final loadingMore = state.listTicketsState.isLoadMore;
    return RefreshIndicator(
      onRefresh: () => notifier.listTickets(),
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by subject or number',
              hintStyle: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final label in ['All', 'Pending', 'Completed'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selectedStatus == label.toLowerCase(),
                      onSelected: (_) =>
                          setState(() => selectedStatus = label.toLowerCase()),
                      showCheckmark: false,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: selectedStatus == label.toLowerCase()
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: selectedStatus == label.toLowerCase()
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                      backgroundColor: Colors.white,
                      selectedColor: AppColors.link,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (state.listTicketsState.isLoading)
            const Center(child: CircularProgressIndicator())
          else ...[
            if (filtered.isEmpty && state.errorMessage == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.link,
                      radius: 26,
                      child: Icon(Icons.forum_outlined),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tickets.isEmpty
                          ? 'No tickets yet'
                          : 'No matching tickets',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tickets.isEmpty
                          ? 'Your support requests will appear here.'
                          : more
                          ? 'Try loading more tickets.'
                          : 'Try another search or status.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            for (final ticket in filtered)
              TicketCard(
                ticket: ticket,
                deleting: _deleting == ticket.id && _deleting != null,
                onDelete: _deleting == null
                    ? () => _deleteTicket(ticket)
                    : null,
              ),
            if (state.errorMessage != null)
              const Text(
                'Could not load tickets.',
                textAlign: TextAlign.center,
              ),
            if (more || state.errorMessage != null)
              TextButton(
                onPressed: loadingMore
                    ? null
                    : () => notifier.listTickets(page: more ? page + 1 : 1),
                child: Text(
                  loadingMore
                      ? 'Loading…'
                      : state.errorMessage != null
                      ? 'Retry'
                      : 'Load more tickets',
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class TicketCard extends StatelessWidget {
  final Ticket ticket;

  final bool deleting;
  final VoidCallback? onDelete;
  const TicketCard({
    super.key,
    required this.ticket,
    required this.deleting,
    required this.onDelete,
  });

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
    final label = status?.trim().replaceAll('_', ' ').toLowerCase() ?? '';
    return label.isEmpty
        ? 'Unknown'
        : label[0].toUpperCase() + label.substring(1);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM y').format(date.toLocal());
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.link,
                child: Icon(Icons.chat_bubble_outline_rounded, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.title ?? 'Untitled',
                      style: text.titleMedium,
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
                          _badge(
                            '${_formatStatus(priority)} priority',
                            priorityColor,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if ((ticket.id ?? 0) > 0 &&
                  ticket.status?.trim().toLowerCase() == 'pending')
                IconButton(
                  tooltip: 'Delete ticket',
                  color: AppColors.error,
                  onPressed: onDelete,
                  icon: deleting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline_rounded, size: 22),
                ),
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
