import 'package:autobiz_app/const/app_colors.dart';
import 'package:flutter/material.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String selectedFilter = 'All';
  String selectedTimeFilter = 'All Time';
  TextEditingController searchController = TextEditingController();

  final List<String> transactionTypes = ['All', 'Income', 'Expenses'];
  final List<String> timeFilters = [
    'All Time',
    'Today',
    'This Week',
    'This Month',
    'Last 30 Days',
  ];

  // Sample transaction data - you can replace this with your actual data source
  final List<Map<String, dynamic>> allTransactions = [
    {
      'title': 'Domain Renewal',
      'date': '2 hours ago',
      'amount': '-\$12.99',
      'icon': Icons.domain,
      'type': 'expense',
      'category': 'Domain',
      'timestamp': DateTime.now().subtract(Duration(hours: 2)),
    },
    {
      'title': 'Hosting Payment',
      'date': '1 day ago',
      'amount': '-\$29.99',
      'icon': Icons.payment,
      'type': 'expense',
      'category': 'Hosting',
      'timestamp': DateTime.now().subtract(Duration(days: 1)),
    },
    {
      'title': 'Wallet Top-up',
      'date': '3 days ago',
      'amount': '+\$500.00',
      'icon': Icons.account_balance_wallet,
      'type': 'income',
      'category': 'Deposit',
      'timestamp': DateTime.now().subtract(Duration(days: 3)),
    },
    {
      'title': 'SSL Certificate',
      'date': '1 week ago',
      'amount': '-\$15.99',
      'icon': Icons.security,
      'type': 'expense',
      'category': 'Security',
      'timestamp': DateTime.now().subtract(Duration(days: 7)),
    },
    {
      'title': 'Bandwidth Upgrade',
      'date': '2 weeks ago',
      'amount': '-\$25.00',
      'icon': Icons.trending_up,
      'type': 'expense',
      'category': 'Upgrade',
      'timestamp': DateTime.now().subtract(Duration(days: 14)),
    },
    {
      'title': 'New Domain Purchase',
      'date': '3 weeks ago',
      'amount': '-\$19.99',
      'icon': Icons.domain,
      'type': 'expense',
      'category': 'Domain',
      'timestamp': DateTime.now().subtract(Duration(days: 21)),
    },
    {
      'title': 'Refund Processing',
      'date': '1 month ago',
      'amount': '+\$45.99',
      'icon': Icons.refresh,
      'type': 'income',
      'category': 'Refund',
      'timestamp': DateTime.now().subtract(Duration(days: 30)),
    },
    {
      'title': 'Email Hosting',
      'date': '1 month ago',
      'amount': '-\$9.99',
      'icon': Icons.email,
      'type': 'expense',
      'category': 'Email',
      'timestamp': DateTime.now().subtract(Duration(days: 32)),
    },
  ];

  List<Map<String, dynamic>> get filteredTransactions {
    List<Map<String, dynamic>> filtered = allTransactions;

    // Filter by search
    if (searchController.text.isNotEmpty) {
      filtered = filtered
          .where(
            (transaction) =>
                transaction['title'].toLowerCase().contains(
                  searchController.text.toLowerCase(),
                ) ||
                transaction['category'].toLowerCase().contains(
                  searchController.text.toLowerCase(),
                ),
          )
          .toList();
    }

    // Filter by transaction type
    if (selectedFilter != 'All') {
      String filterType = selectedFilter.toLowerCase();
      if (filterType == 'income') {
        filtered = filtered
            .where((transaction) => transaction['type'] == 'income')
            .toList();
      } else if (filterType == 'expenses') {
        filtered = filtered
            .where((transaction) => transaction['type'] == 'expense')
            .toList();
      }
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

      filtered = filtered
          .where((transaction) => transaction['timestamp'].isAfter(filterDate))
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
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
          IconButton(
            icon: Icon(Icons.download, color: AppColors.primary),
            onPressed: () => _showExportOptions(context),
          ),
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
                        (value) => setState(() => selectedFilter = value!),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _buildFilterDropdown(
                        'Time',
                        selectedTimeFilter,
                        timeFilters,
                        (value) => setState(() => selectedTimeFilter = value!),
                      ),
                    ),
                    SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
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
            child: filteredTransactions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.all(20),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = filteredTransactions[index];
                      return _buildTransactionItem(
                        transaction['title'],
                        transaction['date'],
                        transaction['amount'],
                        transaction['icon'],
                        transaction['category'],
                      );
                    },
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

  Widget _buildTransactionItem(
    String title,
    String date,
    String amount,
    IconData icon,
    String category,
  ) {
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
            color: Colors.black.withOpacity(0.02),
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
              color: isPositive
                  ? AppColors.success.withOpacity(0.1)
                  : AppColors.primary.withOpacity(0.1),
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
          SizedBox(height: 8),
          Text(
            'Try adjusting your filters',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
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
    });
  }

  void _showAdvancedFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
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
                            decoration: InputDecoration(
                              labelText: 'Min Amount',
                              prefixText: '\\',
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
                            decoration: InputDecoration(
                              labelText: 'Max Amount',
                              prefixText: '\\',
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
                          ['Domain', 'Hosting', 'Security', 'Email', 'Upgrade']
                              .map(
                                (category) => FilterChip(
                                  label: Text(category),
                                  selected:
                                      false, // You can manage this with state
                                  onSelected: (bool selected) {
                                    // Handle category filter
                                  },
                                  backgroundColor: AppColors.background,
                                  selectedColor: AppColors.primary.withOpacity(
                                    0.2,
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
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
                              // Apply advanced filters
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
    );
  }

  void _showExportOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                'Export Transactions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                // Handle PDF export
              },
            ),
            ListTile(
              leading: Icon(Icons.table_chart, color: Colors.green),
              title: Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                // Handle CSV export
              },
            ),
            ListTile(
              leading: Icon(Icons.share, color: AppColors.primary),
              title: Text('Share'),
              onTap: () {
                Navigator.pop(context);
                // Handle share
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
