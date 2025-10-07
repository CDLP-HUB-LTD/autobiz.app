// ignore_for_file: deprecated_member_use, unused_element, unused_local_variable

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
  TextEditingController searchController = TextEditingController();

  // Advanced filter controllers
  TextEditingController minAmountController = TextEditingController();
  TextEditingController maxAmountController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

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
    final startOfMonth = DateTime(now.year, now.month, 1);

    filterData = FilterData(
      process: "",
      startDate:
          "${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-${startOfMonth.day.toString().padLeft(2, '0')} 00:00",
      endDate:
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} 23:59",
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

  // Helper method to get transaction icon based on purpose and process
  IconData _getTransactionIcon(Map<String, dynamic> transaction) {
    String? purpose = transaction['purpose']?.toString().toLowerCase() ?? '';
    String? process = transaction['process']?.toString().toLowerCase() ?? '';

    // Check process type first
    if (process.contains('in')) {
      return Icons.account_balance_wallet; // Money coming in
    } else if (process.contains('out')) {
      return Icons.payment; // Money going out
    }

    // Check purpose keywords
    if (purpose.contains('mtn') ||
        purpose.contains('airtel') ||
        purpose.contains('glo') ||
        purpose.contains('9mobile')) {
      return Icons.phone_android; // Airtime/Data
    } else if (purpose.contains('domain')) {
      return Icons.domain;
    } else if (purpose.contains('hosting')) {
      return Icons.cloud;
    } else if (purpose.contains('ssl') || purpose.contains('security')) {
      return Icons.security;
    } else if (purpose.contains('email')) {
      return Icons.email;
    } else if (purpose.contains('funding') || purpose.contains('deposit')) {
      return Icons.account_balance_wallet;
    } else if (purpose.contains('payment') || purpose.contains('transaction')) {
      return Icons.payment;
    } else if (purpose.contains('refund')) {
      return Icons.refresh;
    }

    return Icons.receipt; // Default icon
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
              item['wallet_id'] == recentItem['wallet_id'] ||
              (item['purpose'] == recentItem['purpose'] &&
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
        String purpose = transaction['purpose']?.toString().toLowerCase() ?? '';
        String process = transaction['process']?.toString().toLowerCase() ?? '';
        String searchTerm = searchController.text.toLowerCase();

        return purpose.contains(searchTerm) || process.contains(searchTerm);
      }).toList();
    }

    return filtered;
  }

  void _updateFilterData() {
    // Parse dates from controllers or use defaults for "All Time"
    DateTime? startDate;
    DateTime? endDate;

    if (startDateController.text.isNotEmpty) {
      try {
        startDate = DateTime.parse(startDateController.text);
      } catch (e) {
        startDate = null;
      }
    }

    if (endDateController.text.isNotEmpty) {
      try {
        endDate = DateTime.parse(endDateController.text);
      } catch (e) {
        endDate = null;
      }
    }

    // If no dates specified, use "All Time" range (very wide range)
    final now = DateTime.now();
    startDate ??= DateTime(2020, 1, 1); // Start from 2020 for "All Time"
    endDate ??= now;

    // Update amount range from controllers, use wide range for "All Amounts"
    int minAmount = int.tryParse(minAmountController.text) ?? 0;
    int maxAmount =
        int.tryParse(maxAmountController.text) ??
        999999999; // Very high number for "All Amounts"

    filterData = FilterData(
      process: "",
      startDate:
          "${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')} 00:00",
      endDate:
          "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')} 23:59",
      amountMin: minAmount,
      amountMax: maxAmount,
    );

    // Reload transactions with new filter
    ref
        .read(getHistoryNotifierProvider.notifier)
        .getHistory(filterData: filterData);
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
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

                // Filter Button
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextButton.icon(
                          icon: Icon(
                            Icons.filter_list,
                            color: AppColors.primary,
                          ),
                          label: Text(
                            'Advanced Filters',
                            style: TextStyle(color: AppColors.primary),
                          ),
                          onPressed: () => _showAdvancedFilters(context),
                        ),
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
                      physics: AlwaysScrollableScrollPhysics(), // Add this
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

  Widget _buildTransactionItem(Map<String, dynamic> transaction) {
    // Use purpose field for complete transaction description
    String title = transaction['purpose']?.toString() ?? 'Unknown Transaction';
    String date = transaction['date']?.toString() ?? 'Unknown Date';
    String? process = transaction['process']?.toString();

    // Format amount and determine transaction type (matching dashboard logic)
    String amount = '₦0.00';
    bool isIncoming = false;
    Color transactionColor = AppColors.textPrimary;

    try {
      if (transaction['amount'] != null) {
        double? amountValue = double.tryParse(transaction['amount'].toString());
        if (amountValue != null) {
          String formattedAmount = '₦${amountValue.abs().toStringAsFixed(2)}';

          // Determine if it's incoming or outgoing based on process
          if (process != null && process.toLowerCase().contains('in')) {
            isIncoming = true;
            amount = '+$formattedAmount';
            transactionColor = Colors.green; // Green for incoming
          } else {
            isIncoming = false;
            amount = '-$formattedAmount';
            transactionColor = Colors.red; // Red for outgoing
          }
        }
      }
    } catch (e) {
      amount = '₦0.00';
    }

    IconData icon = _getTransactionIcon(transaction);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFF3F4F6), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: transactionColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: transactionColor),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    // if (process != null) ...[
                    //   SizedBox(width: 8),
                    //   Container(
                    //     padding: EdgeInsets.symmetric(
                    //       horizontal: 6,
                    //       vertical: 2,
                    //     ),
                    //     decoration: BoxDecoration(
                    //       color: Colors.transparent,
                    //       borderRadius: BorderRadius.circular(4),
                    //     ),
                    //     child: Text(
                    //       //   process.toUpperCase(),
                    //       '',
                    //       style: TextStyle(
                    //         fontSize: 10,
                    //         color: transactionColor,
                    //         fontWeight: FontWeight.w500,
                    //       ),
                    //     ),
                    //   ),
                    // ],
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
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: transactionColor, // Use the determined color
                ),
              ),
              // SizedBox(height: 2),
              // Icon(
              //   Icons.arrow_forward_ios,
              //   size: 10,
              //   color: AppColors.textSecondary,
              // ),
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
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filter criteria',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadTransactions,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Refresh', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _clearAllFilters() {
    setState(() {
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
                        // Date Range Section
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
                                onTap: () => _selectDate(context, true),
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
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
                                onTap: () => _selectDate(context, false),
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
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
                                          color: endDateController.text.isEmpty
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
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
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
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {});
                            _updateFilterData();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Apply',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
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
