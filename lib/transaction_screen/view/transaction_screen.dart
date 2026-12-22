// ignore_for_file: deprecated_member_use, unused_element, unused_local_variable

import 'package:autobiz_app/transaction_screen/view/wallet_entry.dart';
import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/const/app_theme.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_notifier.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  TextEditingController searchController = TextEditingController();

  // Advanced filter controllers
  TextEditingController minAmountController = TextEditingController();
  TextEditingController maxAmountController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  late FilterData filterData;
  DateTime? archive;
  String? get monthKey => archive?.toIso8601String().substring(0, 7);

  Future<void> _pickArchive() async {
    final now = DateTime.now();
    var year = archive?.year ?? now.year;
    var month = archive?.month ?? now.month;
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Archived wallet'),
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Year'),
                initialValue: year,
                items: [
                  for (var y = now.year; y >= 2020; y--)
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (value) => update(() {
                  year = value!;
                  if (year == now.year && month > now.month) month = now.month;
                }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                isExpanded: true,
                key: ValueKey(year),
                decoration: const InputDecoration(labelText: 'Month'),
                initialValue: month,
                items: [
                  for (var m = 1; m <= (year == now.year ? now.month : 12); m++)
                    DropdownMenuItem(
                      value: m,
                      child: Text(DateFormat.MMMM().format(DateTime(year, m))),
                    ),
                ],
                onChanged: (value) => update(() => month = value!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, DateTime(year, month)),
              child: const Text('Load archive'),
            ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    archive = selected;
    _clearAllFilters();
  }

  @override
  void initState() {
    super.initState();
    _initializeFilterData();
    // Use Future.microtask to delay provider calls
    Future.microtask(() => _loadTransactions());
  }

  void _initializeFilterData() {
    final now = archive ?? DateTime.now();
    filterData = FilterData(
      process: 'all',
      startDate: DateFormat('yyyy-MM-dd').format(DateTime(now.year, now.month)),
      archiveMonth: monthKey,
      endDate: DateFormat(
        'yyyy-MM-dd',
      ).format(archive == null ? now : DateTime(now.year, now.month + 1, 0)),
      amountMin: null,
      amountMax: null,
    );
  }

  Future<void> _loadTransactions() async {
    if (!mounted) return;
    await Future.wait([
      if (archive == null)
        ref.read(recentHistoryNotifierProvider.notifier).recentHistory(),
      ref
          .read(activityHistoryNotifierProvider.notifier)
          .getHistory(filterData: filterData),
    ]);
  }

  int _direction = 0;
  bool _advanced = false;

  List<Map<String, dynamic>> get filteredTransactions {
    final getHistoryState = ref.watch(activityHistoryNotifierProvider);
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);

    final start = DateTime.tryParse(filterData.startDate);
    final end = DateTime.tryParse(
      filterData.endDate,
    )?.add(const Duration(days: 1));
    final minimum = filterData.amountMin;
    final maximum = filterData.amountMax;
    final query = searchController.text.trim().toLowerCase();
    final rows = <Map<String, dynamic>>[
      ...?getHistoryState.getHistoryResponse?.data
          ?.whereType<Map<String, dynamic>>(),
      if (archive == null)
        for (final row
            in (recentHistoryState.recentHistoryResponse?.data ?? const [])
                .whereType<Map<String, dynamic>>())
          {...row, 'purpose': row['purpose'] ?? row['beneficiary']},
    ];
    final seen = <Object>{};
    return [
      for (final row in rows)
        if (_matchesFilter(row, start, end, minimum, maximum, query) &&
            seen.add(
              (row['wt_id'] ?? row['wallet_id'])?.toString() ??
                  (row['purpose'], row['date'], row['amount']),
            ))
          row,
    ];
  }

  bool _matchesFilter(
    Map<String, dynamic> row,
    DateTime? start,
    DateTime? end,
    num? minimum,
    num? maximum,
    String query,
  ) {
    final date = DateTime.tryParse(row['date']?.toString() ?? '');
    if (date == null ||
        (start != null && date.isBefore(start)) ||
        (end != null && !date.isBefore(end))) {
      return false;
    }
    final amount = num.tryParse(
      (row['amount']?.toString() ?? '').replaceAll(RegExp(r'[₦, ]'), ''),
    )?.abs();
    if (minimum != null && (amount == null || amount < minimum)) return false;
    if (maximum != null && (amount == null || amount > maximum)) return false;
    return query.isEmpty ||
        [
          row['purpose'],
          row['process'],
          row['status'],
          row['wt_id'] ?? row['wallet_id'],
        ].any(
          (value) => value?.toString().toLowerCase().contains(query) == true,
        );
  }

  String? _applyFilters() {
    final minInput = minAmountController.text.trim();
    final maxInput = maxAmountController.text.trim();
    final minimum = num.tryParse(minInput);
    final maximum = num.tryParse(maxInput);
    if ((minInput.isNotEmpty &&
            (minimum == null || !minimum.isFinite || minimum < 0)) ||
        (maxInput.isNotEmpty &&
            (maximum == null || !maximum.isFinite || maximum < 0)) ||
        (minimum != null && maximum != null && minimum > maximum)) {
      return 'Enter a valid amount range.';
    }
    final start = startDateController.text.isEmpty
        ? '2020-01-01'
        : startDateController.text;
    final end = endDateController.text.isEmpty
        ? DateFormat('yyyy-MM-dd').format(DateTime.now())
        : endDateController.text;
    if (start.compareTo(end) > 0) {
      return 'The start date must be before or on the end date.';
    }
    setState(() {
      _advanced = true;
      filterData = FilterData(
        process: 'all',
        archiveMonth: monthKey,
        startDate: archive == null ? start : filterData.startDate,
        endDate: archive == null ? end : filterData.endDate,
        amountMin: minimum,
        amountMax: maximum,
      );
    });
    ref
        .read(activityHistoryNotifierProvider.notifier)
        .getHistory(filterData: filterData);
    return null;
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStartDate) {
          startDateController.text =
              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        } else {
          endDateController.text =
              "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);
    final getHistoryState = ref.watch(activityHistoryNotifierProvider);

    final response = getHistoryState.getHistoryResponse;
    final transactions =
        filteredTransactions
            .map(WalletEntry.new)
            .where((entry) => _direction == 0 || entry.direction == _direction)
            .toList()
          ..sort((a, b) => b.date!.compareTo(a.date!));
    final days = <DateTime, List<WalletEntry>>{};
    for (final entry in transactions) {
      (days[DateUtils.dateOnly(entry.date!)] ??= []).add(entry);
    }
    final isLoading =
        (getHistoryState.getHistoryState.isLoading ||
            (archive == null &&
                recentHistoryState.recentHistoryState.isLoading)) &&
        transactions.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          archive == null ? 'Activity' : DateFormat.yMMM().format(archive!),
        ),
        actions: [
          if (archive != null)
            TextButton(
              onPressed: () {
                archive = null;
                _clearAllFilters();
              },
              child: const Text('Current'),
            ),
          TextButton.icon(
            onPressed: _pickArchive,
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Archive'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: archive == null
                            ? 'Search transactions'
                            : 'Search loaded records',
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () =>
                                    setState(searchController.clear),
                                icon: const Icon(Icons.close_rounded),
                                tooltip: 'Clear search',
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: 'Advanced Filters',
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      backgroundColor: _advanced
                          ? AppColors.link
                          : AppColors.ink,
                    ),
                    onPressed: () => _showAdvancedFilters(context),
                    icon: const Icon(Icons.tune_rounded, size: 22),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (final (value, label) in const [
                    (0, 'All'),
                    (1, 'Money in'),
                    (-1, 'Money out'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: _direction == value,
                        onSelected: (_) => setState(() => _direction = value),
                        showCheckmark: false,
                        label: Text(label),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          color: _direction == value
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        shape: const StadiumBorder(),
                        side: BorderSide(
                          color: _direction == value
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
            if (getHistoryState.getHistoryState.isError ||
                (archive == null &&
                    recentHistoryState.recentHistoryState.isError))
              ListTile(
                leading: const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                ),
                title: const Text('Could not load transactions.'),
                trailing: TextButton(
                  onPressed: _loadTransactions,
                  child: const Text('Retry'),
                ),
              ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadTransactions,
                      child: ListView(
                        key: ValueKey((
                          monthKey,
                          _direction,
                          searchController.text,
                          filterData,
                        )),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        children: [
                          if (_advanced ||
                              _direction != 0 ||
                              searchController.text.isNotEmpty ||
                              (response?.page ?? 1) > 1)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    transactions.length == 1
                                        ? '1 transaction'
                                        : '${transactions.length} transactions',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _clearAllFilters,
                                  child: const Text('Clear filters'),
                                ),
                              ],
                            ),
                          if (transactions.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 42),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 38,
                                    color: AppColors.link,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    response?.missingArchive == true
                                        ? 'No archive available for this month.'
                                        : 'No transactions found',
                                    textAlign: TextAlign.center,
                                  ),
                                  if (response?.hasMore != true)
                                    TextButton(
                                      onPressed: _loadTransactions,
                                      child: const Text('Refresh'),
                                    ),
                                ],
                              ),
                            ),
                          for (final group in days.entries) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 14,
                                bottom: 10,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _dayTitle(group.key),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    group.value.length == 1
                                        ? '1 transaction'
                                        : '${group.value.length} transactions',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Card(
                              margin: EdgeInsets.zero,
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  for (final (index, entry)
                                      in group.value.indexed) ...[
                                    if (index > 0)
                                      const Divider(
                                        height: 1,
                                        indent: 62,
                                        endIndent: 16,
                                      ),
                                    WalletEntryTile(entry),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          if (response?.hasMore == true)
                            TextButton(
                              onPressed:
                                  getHistoryState.getHistoryState.isLoadMore
                                  ? null
                                  : () => ref
                                        .read(
                                          activityHistoryNotifierProvider
                                              .notifier,
                                        )
                                        .getHistory(
                                          filterData: filterData,
                                          more: true,
                                        ),
                              child: Text(
                                getHistoryState.getHistoryState.isLoadMore
                                    ? 'Loading…'
                                    : 'Load More Transactions',
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _dayTitle(DateTime day) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(day, now)) return 'Today';
    if (DateUtils.isSameDay(day, DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return DateFormat('d MMM y').format(day);
  }

  void _clearAllFilters() {
    setState(() {
      _advanced = false;
      _direction = 0;
      searchController.clear();
      minAmountController.clear();
      maxAmountController.clear();
      startDateController.clear();
      endDateController.clear();
    });
    _initializeFilterData();
    // Delay the provider call
    Future.microtask(() => _loadTransactions());
  }

  void _showAdvancedFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40,
                  height: 4,
                  margin: EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Filter Transactions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (archive == null) ...[
                          Text(
                            'Date Range',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    await _selectDate(context, true);
                                    if (context.mounted) setModalState(() {});
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppColors.background,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'From',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          startDateController.text.isEmpty
                                              ? 'Select start date'
                                              : startDateController.text,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color:
                                                startDateController.text.isEmpty
                                                ? AppColors.textSecondary
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(width: 12),

                              Expanded(
                                child: GestureDetector(
                                  onTap: () async {
                                    await _selectDate(context, false);
                                    if (context.mounted) setModalState(() {});
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppColors.background,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'To',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          endDateController.text.isEmpty
                                              ? 'Select end date'
                                              : endDateController.text,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color:
                                                endDateController.text.isEmpty
                                                ? AppColors.textSecondary
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 20),
                        ],
                        // Amount Range Section
                        Text(
                          'Amount Range',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: minAmountController,
                                decoration: InputDecoration(
                                  labelText: 'Minimum',
                                  prefixText: '₦ ',
                                  hintText: '0',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  filled: true,
                                  fillColor: AppColors.background,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: TextField(
                                controller: maxAmountController,
                                decoration: InputDecoration(
                                  labelText: 'Maximum',
                                  prefixText: '₦ ',
                                  hintText: 'No limit',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  filled: true,
                                  fillColor: AppColors.background,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Buttons
                Container(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setModalState(() {
                              minAmountController.clear();
                              maxAmountController.clear();
                              startDateController.clear();
                              endDateController.clear();
                            });
                          },
                          style: autobizCompactActionStyle,
                          child: Text(
                            'Clear',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () {
                            final error = _applyFilters();
                            if (error == null) {
                              Navigator.pop(context);
                            } else {
                              showTopSnackBar(
                                context,
                                SnackBar(content: Text(error)),
                                isSuccess: false,
                              );
                            }
                          },
                          style: autobizCompactActionStyle,
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    minAmountController.dispose();
    maxAmountController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }
}
