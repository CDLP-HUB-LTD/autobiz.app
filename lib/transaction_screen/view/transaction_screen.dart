// ignore_for_file: deprecated_member_use

import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_notifier.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String selectedFilter = 'All';
  String selectedTimeFilter = 'All Time';
  TextEditingController searchController = TextEditingController();

  // Advanced filter controllers
  TextEditingController minAmountController = TextEditingController();
  TextEditingController maxAmountController = TextEditingController();
  Set<String> selectedCategories = <String>{};

  late FilterData filterData;

  @override
  void initState() {
    super.initState();
    _initializeFilterData();
    // Use Future.microtask to delay provider calls
    Future.microtask(() => _loadTransactions());
  }

  void _initializeFilterData() {
    final now = DateTime.now();
    filterData = FilterData(
      process: 'all', // Default process filter
      startDate: DateTime(2020).toIso8601String(),
      endDate: now.toIso8601String(),
      amountMin: 0,
      amountMax: 999999,
    );
  }

  void _loadTransactions() {
    ref.read(recentHistoryNotifierProvider.notifier).recentHistory();
    ref
        .read(getHistoryNotifierProvider.notifier)
        .getHistory(filterData: filterData);
  }

  final List<String> transactionTypes = ['All', 'Income', 'Expenses'];
  final List<String> timeFilters = [
    'All Time',
    'Today',
    'This Week',
    'This Month',
    'Last 30 Days',
  ];

  // Helper method to determine transaction type from amount
  String _getTransactionType(dynamic amount) {
    if (amount == null) return 'unknown';

    String amountStr = amount.toString();
    if (amountStr.startsWith('+') ||
        (!amountStr.startsWith('-') &&
            double.tryParse(amountStr) != null &&
            double.parse(amountStr) > 0)) {
      return 'income';
    } else if (amountStr.startsWith('-') ||
        (double.tryParse(amountStr) != null && double.parse(amountStr) < 0)) {
      return 'expense';
    }
    return 'unknown';
  }

  // Helper method to format amount with proper sign
  String _formatAmount(dynamic amount) {
    if (amount == null) return '\$0.00';

    String amountStr = amount.toString();
    double? amountValue = double.tryParse(
      amountStr.replaceAll(RegExp(r'[^\d.-]'), ''),
    );

    if (amountValue == null) return '\$0.00';

    String formattedAmount = '\$${amountValue.abs().toStringAsFixed(2)}';
    return amountValue >= 0 ? '+$formattedAmount' : '-$formattedAmount';
  }

  // Helper method to get icon for transaction
  IconData _getTransactionIcon(Map<String, dynamic> transaction) {
    String? category = transaction['category']?.toString().toLowerCase();
    String? title = transaction['title']?.toString().toLowerCase() ?? '';

    if (category != null) {
      switch (category) {
        case 'domain':
          return Icons.domain;
        case 'hosting':
          return Icons.cloud;
        case 'security':
        case 'ssl':
          return Icons.security;
        case 'email':
          return Icons.email;
        case 'upgrade':
        case 'bandwidth':
          return Icons.trending_up;
        case 'deposit':
        case 'wallet':
          return Icons.account_balance_wallet;
        case 'refund':
          return Icons.refresh;
        case 'payment':
          return Icons.payment;
        default:
          return Icons.receipt;
      }
    }

    // Fallback based on title keywords
    if (title.contains('domain')) return Icons.domain;
    if (title.contains('hosting')) return Icons.cloud;
    if (title.contains('ssl') || title.contains('security')) {
      return Icons.security;
    }
    if (title.contains('email')) return Icons.email;
    if (title.contains('wallet') || title.contains('deposit')) {
      return Icons.account_balance_wallet;
    }
    if (title.contains('refund')) return Icons.refresh;
    if (title.contains('payment')) return Icons.payment;

    return Icons.receipt;
  }

  List<Map<String, dynamic>> get filteredTransactions {
    final getHistoryState = ref.watch(getHistoryNotifierProvider);
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);

    List<Map<String, dynamic>> allTransactions = [];

    // Combine data from both providers
    if (getHistoryState.getHistoryResponse?.data != null &&
        getHistoryState.getHistoryResponse!.data!.isNotEmpty) {
      allTransactions.addAll(
        getHistoryState.getHistoryResponse!.data!.cast<Map<String, dynamic>>(),
      );
    }

    if (recentHistoryState.recentHistoryResponse?.data != null &&
        recentHistoryState.recentHistoryResponse!.data!.isNotEmpty) {
      // Add recent history if not already included
      for (var recentItem
          in recentHistoryState.recentHistoryResponse!.data!
              .cast<Map<String, dynamic>>()) {
        bool alreadyExists = allTransactions.any(
          (item) =>
              item['id'] == recentItem['id'] ||
              (item['title'] == recentItem['title'] &&
                  item['date'] == recentItem['date']),
        );
        if (!alreadyExists) {
          allTransactions.add(recentItem);
        }
      }
    }

    List<Map<String, dynamic>> filtered = allTransactions;

    // Filter by search
    if (searchController.text.isNotEmpty) {
      filtered = filtered.where((transaction) {
        String title = transaction['title']?.toString().toLowerCase() ?? '';
        String category =
            transaction['category']?.toString().toLowerCase() ?? '';
        String description =
            transaction['description']?.toString().toLowerCase() ?? '';
        String searchTerm = searchController.text.toLowerCase();

        return title.contains(searchTerm) ||
            category.contains(searchTerm) ||
            description.contains(searchTerm);
      }).toList();
    }

    // Filter by transaction type
    if (selectedFilter != 'All') {
      String filterType = selectedFilter.toLowerCase();
      filtered = filtered.where((transaction) {
        String transactionType = _getTransactionType(transaction['amount']);
        if (filterType == 'income') {
          return transactionType == 'income';
        } else if (filterType == 'expenses') {
          return transactionType == 'expense';
        }
        return true;
      }).toList();
    }

    // Filter by time
    if (selectedTimeFilter != 'All Time') {
      DateTime now = DateTime.now();
      DateTime filterDate;

      switch (selectedTimeFilter) {
        case 'Today':
          filterDate = DateTime(now.year, now.month, now.day);
          break;
        case 'This Week':
          filterDate = now.subtract(Duration(days: now.weekday - 1));
          break;
        case 'This Month':
          filterDate = DateTime(now.year, now.month, 1);
          break;
        case 'Last 30 Days':
          filterDate = now.subtract(Duration(days: 30));
          break;
        default:
          filterDate = DateTime(1900);
      }

      filtered = filtered.where((transaction) {
        DateTime? transactionDate = _parseTransactionDate(transaction);
        return transactionDate != null && transactionDate.isAfter(filterDate);
      }).toList();
    }

    // Filter by selected categories (from advanced filters)
    if (selectedCategories.isNotEmpty) {
      filtered = filtered.where((transaction) {
        String category =
            transaction['category']?.toString().toLowerCase() ?? '';
        return selectedCategories.any(
          (selected) => category.contains(selected.toLowerCase()),
        );
      }).toList();
    }

    return filtered;
  }

  DateTime? _parseTransactionDate(Map<String, dynamic> transaction) {
    try {
      // Try different date field names that might be in the API response
      dynamic dateField =
          transaction['date'] ??
          transaction['created_at'] ??
          transaction['timestamp'] ??
          transaction['transaction_date'];

      if (dateField == null) return null;

      if (dateField is DateTime) return dateField;

      // Try to parse string dates
      if (dateField is String) {
        // Handle relative dates like "2 hours ago", "1 day ago"
        if (dateField.contains('ago')) {
          return _parseRelativeDate(dateField);
        }

        // Try to parse ISO date string
        try {
          return DateTime.parse(dateField);
        } catch (e) {
          return null;
        }
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  DateTime? _parseRelativeDate(String relativeDate) {
    DateTime now = DateTime.now();
    relativeDate = relativeDate.toLowerCase();

    if (relativeDate.contains('hour')) {
      int hours =
          int.tryParse(relativeDate.replaceAll(RegExp(r'[^\d]'), '')) ?? 1;
      return now.subtract(Duration(hours: hours));
    } else if (relativeDate.contains('day')) {
      int days =
          int.tryParse(relativeDate.replaceAll(RegExp(r'[^\d]'), '')) ?? 1;
      return now.subtract(Duration(days: days));
    } else if (relativeDate.contains('week')) {
      int weeks =
          int.tryParse(relativeDate.replaceAll(RegExp(r'[^\d]'), '')) ?? 1;
      return now.subtract(Duration(days: weeks * 7));
    } else if (relativeDate.contains('month')) {
      int months =
          int.tryParse(relativeDate.replaceAll(RegExp(r'[^\d]'), '')) ?? 1;
      return now.subtract(Duration(days: months * 30));
    }

    return null;
  }

  void _updateFilterData() {
    final now = DateTime.now();
    DateTime startDate = DateTime(2020);
    DateTime endDate = now;

    // Update date range based on time filter
    switch (selectedTimeFilter) {
      case 'Today':
        startDate = DateTime(now.year, now.month, now.day);
        endDate = now;
        break;
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        endDate = now;
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        endDate = now;
        break;
      case 'Last 30 Days':
        startDate = now.subtract(Duration(days: 30));
        endDate = now;
        break;
    }

    // Update amount range from controllers
    int minAmount = int.tryParse(minAmountController.text) ?? 0;
    int maxAmount = int.tryParse(maxAmountController.text) ?? 999999;

    // Update process filter based on transaction type
    String process = 'all';
    if (selectedFilter == 'Income') {
      process = 'income';
    } else if (selectedFilter == 'Expenses') {
      process = 'expense';
    }

    filterData = FilterData(
      process: process,
      startDate: startDate.toIso8601String(),
      endDate: endDate.toIso8601String(),
      amountMin: minAmount,
      amountMax: maxAmount,
    );

    // Reload transactions with new filter
    ref
        .read(getHistoryNotifierProvider.notifier)
        .getHistory(filterData: filterData);
  }

  @override
  Widget build(BuildContext context) {
    final recentHistoryState = ref.watch(recentHistoryNotifierProvider);
    final getHistoryState = ref.watch(getHistoryNotifierProvider);

    bool isLoading =
        (getHistoryState.getHistoryState.isLoading ||
            recentHistoryState.recentHistoryState.isLoading) &&
        filteredTransactions.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),

        title: Text(
          'Transactions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // IconButton(
          //   icon: Icon(Icons.download, color: AppColors.primary),
          //   onPressed: () => _showExportOptions(context),
          // ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            color: Colors.white,
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search transactions...',
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),

                // Filter Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildFilterDropdown(
                        'Type',
                        selectedFilter,
                        transactionTypes,
                        (value) {
                          setState(() => selectedFilter = value!);
                          _updateFilterData();
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _buildFilterDropdown(
                        'Time',
                        selectedTimeFilter,
                        timeFilters,
                        (value) {
                          setState(() => selectedTimeFilter = value!);
                          _updateFilterData();
                        },
                      ),
                    ),
                    SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.filter_list, color: AppColors.primary),
                        onPressed: () => _showAdvancedFilters(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Error State
          if (getHistoryState.getHistoryState.isError ||
              recentHistoryState.recentHistoryState.isError)
            Container(
              color: Colors.red.shade50,
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Failed to load transactions. Please try again.',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                  TextButton(
                    onPressed: _loadTransactions,
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),

          // Transaction Summary
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredTransactions.length} transactions',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: () => _clearAllFilters(),
                  child: Text(
                    'Clear Filters',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Transactions List
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredTransactions.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: () async => _loadTransactions(),
                    child: ListView.builder(
                      padding: EdgeInsets.all(20),
                      itemCount: filteredTransactions.length,
                      itemBuilder: (context, index) {
                        final transaction = filteredTransactions[index];
                        return _buildTransactionItem(transaction);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String currentValue,
    List<String> options,
    Function(String?) onChanged,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          padding: EdgeInsets.symmetric(horizontal: 12),
          hint: Text(label),
          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    String title = transaction['title']?.toString() ?? 'Unknown Transaction';
    String date = transaction['date']?.toString() ?? 'Unknown Date';
    String amount = _formatAmount(transaction['amount']);
    IconData icon = _getTransactionIcon(transaction);
    String category = transaction['category']?.toString() ?? 'General';

    bool isPositive = amount.startsWith('+');

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isPositive ? AppColors.success : AppColors.primary)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isPositive ? AppColors.success : AppColors.primary,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isPositive ? AppColors.success : AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4),
              Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 64, color: AppColors.textSecondary),
          SizedBox(height: 16),
          Text(
            'No transactions found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          // SizedBox(height: 8),
          // Text(
          //   'Try adjusting your filters or check back later',
          //   style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          // ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadTransactions,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text('Refresh'),
          ),
        ],
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
      selectedFilter = 'All';
      selectedTimeFilter = 'All Time';
      searchController.clear();
      minAmountController.clear();
      maxAmountController.clear();
      selectedCategories.clear();
    });
    _initializeFilterData();
    // Delay the provider call
    Future.microtask(() => _loadTransactions());
  }

  void _showAdvancedFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Advanced Filters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount Range',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: minAmountController,
                              decoration: InputDecoration(
                                labelText: 'Min Amount',
                                prefixText: 'N',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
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
                                labelText: 'Max Amount',
                                prefixText: 'N',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 15),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            [
                                  'Domain',
                                  'Hosting',
                                  'Security',
                                  'Email',
                                  'Upgrade',
                                  'Payment',
                                  'Refund',
                                  'Deposit',
                                ]
                                .map(
                                  (category) => FilterChip(
                                    label: Text(category),
                                    selected: selectedCategories.contains(
                                      category,
                                    ),
                                    onSelected: (bool selected) {
                                      setModalState(() {
                                        if (selected) {
                                          selectedCategories.add(category);
                                        } else {
                                          selectedCategories.remove(category);
                                        }
                                      });
                                    },
                                    backgroundColor: AppColors.background,
                                    selectedColor: AppColors.primary
                                        .withOpacity(0.2),
                                    checkmarkColor: AppColors.primary,
                                  ),
                                )
                                .toList(),
                      ),
                      SizedBox(height: 50),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                minAmountController.clear();
                                maxAmountController.clear();
                                setModalState(() {
                                  selectedCategories.clear();
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text('Reset'),
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                setState(() {});
                                _updateFilterData();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: Text('Apply'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // void _showExportOptions(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => Container(
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Container(
  //             width: 40,
  //             height: 4,
  //             margin: EdgeInsets.symmetric(vertical: 12),
  //             decoration: BoxDecoration(
  //               color: Colors.grey[300],
  //               borderRadius: BorderRadius.circular(2),
  //             ),
  //           ),
  //           Padding(
  //             padding: EdgeInsets.all(20),
  //             child: Text(
  //               'Export Transactions',
  //               style: TextStyle(
  //                 fontSize: 18,
  //                 fontWeight: FontWeight.bold,
  //                 color: AppColors.textPrimary,
  //               ),
  //             ),
  //           ),
  //           ListTile(
  //             leading: Icon(Icons.picture_as_pdf, color: Colors.red),
  //             title: Text('Export as PDF'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               // Implement PDF export with current filtered data
  //             },
  //           ),

  //           ListTile(
  //             leading: Icon(Icons.share, color: AppColors.primary),
  //             title: Text('Share'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               // Implement share functionality
  //             },
  //           ),
  //           SizedBox(height: 20),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  void dispose() {
    searchController.dispose();
    minAmountController.dispose();
    maxAmountController.dispose();
    super.dispose();
  }
}
