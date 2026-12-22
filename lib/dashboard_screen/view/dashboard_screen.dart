// // ignore_for_file: deprecated_member_use, use_build_context_synchronously

// import 'package:autobiz_app/complete_kyc/view/complete_kyc_screen.dart';
// import 'package:autobiz_app/const/app_colors.dart';
// import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_notifier.dart';
// import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
// import 'package:autobiz_app/login_screen/view/login_screen.dart';
// import 'package:autobiz_app/tickets/views/tickets_screen.dart';
// import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
// import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_notifier.dart';
// import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_notifier.dart';
// import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
// import 'package:autobiz_app/utils/enums.dart';
// import 'package:autobiz_app/website_screen/view/website_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class DashboardScreen extends ConsumerStatefulWidget {
//   const DashboardScreen({super.key});

//   @override
//   ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends ConsumerState<DashboardScreen>
//     with TickerProviderStateMixin {
//   int currentAccountIndex = 0;
//   TabController? _tabController;

//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() => _loadRecentTransactions());
//   }

//   @override
//   void dispose() {
//     _tabController?.dispose();
//     super.dispose();
//   }

//   void _loadRecentTransactions() {
//     try {
//       ref.read(recentHistoryNotifierProvider.notifier).recentHistory();

//       final filterData = FilterData(
//         process: 'all',
//         startDate: DateTime.now()
//             .subtract(Duration(days: 30))
//             .toIso8601String(),
//         endDate: DateTime.now().toIso8601String(),
//         amountMin: 0,
//         amountMax: 999999,
//       );

//       ref
//           .read(getHistoryNotifierProvider.notifier)
//           .getHistory(filterData: filterData);

//       ref.read(refreshDataNotifierProvider.notifier).refreshData();
//     } catch (e) {
//       // Handle error silently
//     }
//   }

//   // New method to refresh only wallet balance and monthly spending
//   void _refreshWalletData() async {
//     try {
//       // Show loading indicator
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 SizedBox(
//                   width: 16,
//                   height: 16,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 ),
//                 SizedBox(width: 12),
//                 Text('Refreshing wallet data...'),
//               ],
//             ),
//             backgroundColor: AppColors.primary,
//             duration: Duration(seconds: 2),
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         );
//       }

//       // Call the refresh data API
//       await ref.read(refreshDataNotifierProvider.notifier).refreshData();

//       // Force UI rebuild to show fresh data
//       if (mounted) {
//         setState(() {});
//       }

//       // Hide loading and show success
//       if (mounted) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 Icon(Icons.check_circle, color: Colors.white, size: 20),
//                 SizedBox(width: 8),
//                 Text('Wallet data refreshed successfully!'),
//               ],
//             ),
//             backgroundColor: AppColors.success,
//             duration: Duration(seconds: 2),
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         );
//       }
//     } catch (e) {
//       // If refresh fails, show error message
//       if (mounted) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 Icon(Icons.error_outline, color: Colors.white, size: 20),
//                 SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     'Failed to refresh wallet data. Please try again.',
//                   ),
//                 ),
//               ],
//             ),
//             backgroundColor: AppColors.error,
//             duration: Duration(seconds: 3),
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         );
//       }
//     }
//   }

//   // Fixed Logout functionality
//   void _handleLogout() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Account Actions'),
//           content: Text('What would you like to do?'),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: Text(
//                 'Cancel',
//                 style: TextStyle(color: AppColors.textSecondary),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showDeleteAccountDialog();
//               },
//               child: Text(
//                 'Delete Account',
//                 style: TextStyle(
//                   color: Colors.red,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 // Close dialog first
//                 Navigator.of(context).pop();
//                 // Show logout message
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Row(
//                       children: [
//                         Icon(Icons.check_circle, color: Colors.white, size: 20),
//                         SizedBox(width: 8),
//                         Text('Logged out successfully'),
//                       ],
//                     ),
//                     backgroundColor: AppColors.success,
//                     duration: Duration(seconds: 1),
//                     behavior: SnackBarBehavior.floating,
//                   ),
//                 );
//                 // Navigate to login after a short delay
//                 Future.delayed(Duration(milliseconds: 40), () {
//                   Navigator.of(context).pushAndRemoveUntil(
//                     MaterialPageRoute(
//                       builder: (context) => const LoginScreen(),
//                     ),
//                     (route) => false,
//                   );
//                 });
//               },
//               child: Text(
//                 'Logout',
//                 style: TextStyle(
//                   color: AppColors.primary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showDeleteAccountDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
//               SizedBox(width: 8),
//               Text('Delete Account'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Are you sure you want to delete your account?',
//                 style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
//               ),
//               SizedBox(height: 12),
//               Text(
//                 'This action will:',
//                 style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
//               ),
//               SizedBox(height: 8),
//               _buildWarningPoint('• Permanently delete all your data'),
//               _buildWarningPoint('• Remove all connected websites'),
//               _buildWarningPoint('• Cannot be undone'),
//               SizedBox(height: 12),
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.red.withOpacity(0.3)),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.info_outline, color: Colors.red, size: 20),
//                     SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         'This action is permanent and irreversible',
//                         style: TextStyle(
//                           color: Colors.red,
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: Text(
//                 'Cancel',
//                 style: TextStyle(color: AppColors.textSecondary),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showDeleteConfirmationInput();
//               },
//               child: Text(
//                 'Delete Account',
//                 style: TextStyle(
//                   color: Colors.red,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildWarningPoint(String text) {
//     return Padding(
//       padding: EdgeInsets.only(left: 8, bottom: 4),
//       child: Text(
//         text,
//         style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
//       ),
//     );
//   }

//   void _showDeleteConfirmationInput() {
//     final TextEditingController confirmController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Confirm Deletion'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Type DELETE to confirm:',
//                 style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
//               ),
//               SizedBox(height: 12),
//               TextField(
//                 controller: confirmController,
//                 decoration: InputDecoration(
//                   hintText: 'DELETE',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                     borderSide: BorderSide(color: Colors.red, width: 2),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 confirmController.dispose();
//                 Navigator.of(context).pop();
//               },
//               child: Text(
//                 'Cancel',
//                 style: TextStyle(color: AppColors.textSecondary),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 if (confirmController.text.trim() == 'DELETE') {
//                   confirmController.dispose();
//                   Navigator.of(context).pop();
//                   _deleteAccount();
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text('Please type DELETE to confirm'),
//                       backgroundColor: Colors.red,
//                       behavior: SnackBarBehavior.floating,
//                     ),
//                   );
//                 }
//               },
//               child: Text(
//                 'Delete Forever',
//                 style: TextStyle(
//                   color: Colors.red,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _deleteAccount() {
//     // Clear local data (SharedPreferences, local storage, etc.)
//     // Add your local data clearing logic here if needed

//     // Show success message
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.white, size: 20),
//             SizedBox(width: 8),
//             Text('Account deleted successfully'),
//           ],
//         ),
//         backgroundColor: Colors.red,
//         duration: Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );

//     // Navigate to login screen
//     Future.delayed(Duration(milliseconds: 500), () {
//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (context) => const LoginScreen()),
//         (route) => false,
//       );
//     });
//   }

//   // Navigate to Complete KYC Screen
//   void _navigateToCompleteKyc() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const CompleteKycScreen()),
//     );
//   }

//   void _initializeTabController(int accountCount) {
//     if (_tabController?.length != accountCount) {
//       _tabController?.dispose();
//       _tabController = TabController(
//         length: accountCount,
//         vsync: this,
//         initialIndex: 0,
//       );
//     }
//   }

//   Widget _buildAccountCard(Map<String, dynamic> account) {
//     return Container(
//       padding: EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   account['bank_name']?.toString() ?? 'Unknown Bank',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   account['account_number']?.toString() ?? 'N/A',
//                   style: TextStyle(
//                     fontFamily: 'monospace',
//                     fontSize: 14,
//                     color: AppColors.textPrimary,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 if (account['customer_name'] != null) ...[
//                   SizedBox(height: 2),
//                   Text(
//                     account['customer_name'].toString(),
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: AppColors.textSecondary,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//                 if (account['payment_gateway'] != null) ...[
//                   SizedBox(height: 8),
//                   Container(
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: AppColors.primary.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       account['payment_gateway'].toString(),
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           if (account['account_number'] != null)
//             GestureDetector(
//               onTap: () async {
//                 try {
//                   await Clipboard.setData(
//                     ClipboardData(text: account['account_number'].toString()),
//                   );
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Row(
//                           children: [
//                             Icon(
//                               Icons.check_circle,
//                               color: Colors.white,
//                               size: 20,
//                             ),
//                             SizedBox(width: 8),
//                             Expanded(
//                               child: Text(
//                                 'Account number copied to clipboard!',
//                               ),
//                             ),
//                           ],
//                         ),
//                         backgroundColor: AppColors.success,
//                         duration: Duration(seconds: 2),
//                         behavior: SnackBarBehavior.floating,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                     );
//                   }
//                 } catch (e) {
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text('Failed to copy account number'),
//                         backgroundColor: AppColors.error,
//                       ),
//                     );
//                   }
//                 }
//               },
//               child: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: AppColors.success,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Text(
//                   'Copy',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.white,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // Helper method to get transaction icon based on purpose and process
//   IconData _getTransactionIcon(Map<String, dynamic> transaction) {
//     String? purpose = transaction['purpose']?.toString().toLowerCase() ?? '';
//     String? process = transaction['process']?.toString().toLowerCase() ?? '';

//     // Check process type first
//     if (process.contains('in')) {
//       return Icons.account_balance_wallet; // Money coming in
//     } else if (process.contains('out')) {
//       return Icons.payment; // Money going out
//     }

//     // Check purpose keywords
//     if (purpose.contains('mtn') ||
//         purpose.contains('airtel') ||
//         purpose.contains('glo') ||
//         purpose.contains('9mobile')) {
//       return Icons.phone_android; // Airtime/Data
//     } else if (purpose.contains('domain')) {
//       return Icons.domain;
//     } else if (purpose.contains('hosting')) {
//       return Icons.cloud;
//     } else if (purpose.contains('ssl') || purpose.contains('security')) {
//       return Icons.security;
//     } else if (purpose.contains('email')) {
//       return Icons.email;
//     } else if (purpose.contains('funding') || purpose.contains('deposit')) {
//       return Icons.account_balance_wallet;
//     } else if (purpose.contains('payment') || purpose.contains('transaction')) {
//       return Icons.payment;
//     } else if (purpose.contains('refund')) {
//       return Icons.refresh;
//     }

//     return Icons.receipt; // Default icon
//   }

//   @override
//   Widget build(BuildContext context) {
//     final loginState = ref.watch(loginScreenNotifierProvider);
//     final recentHistoryState = ref.watch(recentHistoryNotifierProvider);
//     final getHistoryState = ref.watch(getHistoryNotifierProvider);
//     final refreshState = ref.watch(refreshDataNotifierProvider);
//     final loginData = loginState.loginScreenResponse?.data;

//     // Get fresh wallet data from refresh response if available
//     final refreshData = refreshState.refreshDataResponse?.data;
//     final walletBalance =
//         refreshData?.walletBalance ?? loginData?.walletBalance ?? '0.00';
//     final monthlySpending =
//         refreshData?.totalAmountSpentThisMonth?.toString() ??
//         loginData?.totalAmountSpentThisMonth ??
//         '0';

//     // Parse userAutoWalletAccount properly
//     List<Map<String, dynamic>> userWalletAccounts = [];
//     try {
//       if (loginData?.userAutoWalletAccount != null &&
//           loginData!.userAutoWalletAccount!.isNotEmpty) {
//         userWalletAccounts = loginData.userAutoWalletAccount!
//             .cast<Map<String, dynamic>>();
//       }
//     } catch (e) {
//       // Handle parsing error
//       userWalletAccounts = [];
//     }

//     final hasRealAccounts = userWalletAccounts.isNotEmpty;

//     // Initialize tab controller if we have multiple accounts
//     if (userWalletAccounts.length > 1) {
//       _initializeTabController(userWalletAccounts.length);
//     }

//     final isLoadingTransactions =
//         (recentHistoryState.recentHistoryState.isLoading) ||
//         (getHistoryState.getHistoryState.isLoading);

//     // Get recent transactions
//     List<Map<String, dynamic>> allTransactions = [];

//     try {
//       if (recentHistoryState.recentHistoryResponse?.data != null &&
//           recentHistoryState.recentHistoryResponse!.data!.isNotEmpty) {
//         allTransactions.addAll(
//           recentHistoryState.recentHistoryResponse!.data!
//               .cast<Map<String, dynamic>>(),
//         );
//       }

//       if (getHistoryState.getHistoryResponse?.data != null &&
//           getHistoryState.getHistoryResponse!.data!.isNotEmpty) {
//         for (var item
//             in getHistoryState.getHistoryResponse!.data!
//                 .cast<Map<String, dynamic>>()) {
//           bool alreadyExists = allTransactions.any(
//             (existingItem) =>
//                 existingItem['wallet_id'] == item['wallet_id'] ||
//                 (existingItem['purpose'] == item['purpose'] &&
//                     existingItem['date'] == item['date']),
//           );
//           if (!alreadyExists) {
//             allTransactions.add(item);
//           }
//         }
//       }
//     } catch (e) {
//       // Handle error
//     }

//     final transactions = allTransactions.take(5).toList();

//     // Get screen dimensions for responsive design
//     final screenSize = MediaQuery.of(context).size;
//     final screenWidth = screenSize.width;
//     final isSmallScreen = screenWidth < 360;

//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Stack(
//           children: [
//             // Main content
//             RefreshIndicator(
//               onRefresh: () async {
//                 _loadRecentTransactions();
//                 _refreshWalletData(); // This will refresh wallet balance and monthly spending
//               },
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     // Add top padding to account for logout button
//                     SizedBox(height: 40),

//                     // Header with user's name - Responsive
//                     Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: MediaQuery.of(context).size.width * 0.02,
//                         vertical: 8,
//                       ),
//                       child: LayoutBuilder(
//                         builder: (context, constraints) {
//                           double screenWidth = MediaQuery.of(
//                             context,
//                           ).size.width;
//                           bool isSmallScreen = screenWidth < 360;
//                           bool isMediumScreen =
//                               screenWidth >= 360 && screenWidth < 400;

//                           return Column(
//                             children: [
//                               Text(
//                                 'Welcome back${loginData?.fullname != null ? ', ${loginData!.fullname}!' : '!'}',
//                                 style: TextStyle(
//                                   fontSize: isSmallScreen
//                                       ? 18
//                                       : isMediumScreen
//                                       ? 22
//                                       : 24,
//                                   fontWeight: FontWeight.bold,
//                                   color: AppColors.textPrimary,
//                                 ),
//                                 textAlign: TextAlign.center,
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               SizedBox(height: 5),
//                               Text(
//                                 'Manage your hosting services',
//                                 style: TextStyle(
//                                   fontSize: isSmallScreen ? 12 : 14,
//                                   color: AppColors.textSecondary,
//                                 ),
//                                 textAlign: TextAlign.center,
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                     SizedBox(
//                       height: MediaQuery.of(context).size.height * 0.025,
//                     ),

//                     // Wallet Card - Responsive
//                     Container(
//                       width: double.infinity,
//                       constraints: BoxConstraints(
//                         minHeight: MediaQuery.of(context).size.height * 0.12,
//                         maxWidth: MediaQuery.of(context).size.width * 0.95,
//                       ),
//                       padding: EdgeInsets.all(
//                         MediaQuery.of(context).size.width * 0.04,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.primary, AppColors.secondary],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(15),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.primary.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             '₦$walletBalance',
//                             style: TextStyle(
//                               fontSize:
//                                   MediaQuery.of(context).size.width * 0.06,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                           SizedBox(height: 5),
//                           Text(
//                             'Wallet Balance',
//                             style: TextStyle(
//                               fontSize:
//                                   MediaQuery.of(context).size.width * 0.035,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),

//                     // Account Section - Responsive
//                     Container(
//                       width: double.infinity,
//                       constraints: BoxConstraints(
//                         minHeight: MediaQuery.of(context).size.height * 0.15,
//                         maxWidth: MediaQuery.of(context).size.width * 0.95,
//                       ),
//                       padding: EdgeInsets.all(
//                         MediaQuery.of(context).size.width * 0.035,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.cardBackground,
//                         borderRadius: BorderRadius.circular(10),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 4,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   hasRealAccounts
//                                       ? 'Wallet Accounts'
//                                       : 'Account Numbers',
//                                   style: TextStyle(
//                                     fontSize:
//                                         MediaQuery.of(context).size.width *
//                                         0.04,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                 ),
//                               ),
//                               if (userWalletAccounts.length > 1)
//                                 Text(
//                                   '${(_tabController?.index ?? 0) + 1} of ${userWalletAccounts.length}',
//                                   style: TextStyle(
//                                     fontSize:
//                                         MediaQuery.of(context).size.width *
//                                         0.03,
//                                     color: AppColors.textSecondary,
//                                   ),
//                                 ),
//                             ],
//                           ),
//                           SizedBox(
//                             height: MediaQuery.of(context).size.height * 0.015,
//                           ),

//                           // Check if user has any wallet account
//                           if (!hasRealAccounts) ...[
//                             // Show KYC message when no wallet account
//                             Container(
//                               padding: EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: AppColors.error.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(
//                                   color: AppColors.error.withOpacity(0.3),
//                                 ),
//                               ),
//                               child: Column(
//                                 children: [
//                                   Icon(
//                                     Icons.warning_rounded,
//                                     color: AppColors.error,
//                                     size: 32,
//                                   ),
//                                   SizedBox(height: 8),
//                                   Text(
//                                     'No Account Found',
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.textPrimary,
//                                     ),
//                                   ),
//                                   SizedBox(height: 4),
//                                   Text(
//                                     'To get your account number, please complete your KYC verification.',
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: AppColors.textSecondary,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   SizedBox(height: 12),
//                                   GestureDetector(
//                                     onTap:
//                                         _navigateToCompleteKyc, // Changed from _launchKYCUrl
//                                     child: Container(
//                                       padding: EdgeInsets.symmetric(
//                                         horizontal: 16,
//                                         vertical: 8,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: AppColors.primary,
//                                         borderRadius: BorderRadius.circular(6),
//                                       ),
//                                       child: Text(
//                                         'Complete KYC',
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           color: Colors.white,
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ] else ...[
//                             // Show wallet accounts with TabController for multiple accounts
//                             if (userWalletAccounts.length > 1) ...[
//                               // Tab controller for multiple accounts
//                               TabBar(
//                                 controller: _tabController,
//                                 isScrollable: true,
//                                 labelColor: AppColors.primary,
//                                 unselectedLabelColor: AppColors.textSecondary,
//                                 indicatorColor: AppColors.primary,
//                                 labelStyle: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                                 unselectedLabelStyle: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.normal,
//                                 ),
//                                 tabs: userWalletAccounts.asMap().entries.map((
//                                   entry,
//                                 ) {
//                                   final index = entry.key;
//                                   final account = entry.value;
//                                   return Tab(
//                                     text:
//                                         '${account['bank_name'] ?? "Bank"} ${index + 1}',
//                                   );
//                                 }).toList(),
//                               ),
//                               SizedBox(height: 12),
//                               SizedBox(
//                                 height: 140,
//                                 child: TabBarView(
//                                   controller: _tabController,
//                                   children: userWalletAccounts
//                                       .map(
//                                         (account) => _buildAccountCard(account),
//                                       )
//                                       .toList(),
//                                 ),
//                               ),
//                             ] else ...[
//                               // Single account display
//                               _buildAccountCard(userWalletAccounts[0]),
//                             ],
//                           ],
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),

//                     // Stats Grid - Responsive without refresh icons
//                     // In your Stats Grid section, replace the existing LayoutBuilder with this:
//                     LayoutBuilder(
//                       builder: (context, constraints) {
//                         double screenWidth = MediaQuery.of(context).size.width;
//                         bool isNarrow = screenWidth < 350;

//                         Widget buildStatCard(
//                           String value,
//                           String label,
//                           IconData icon, {
//                           bool enableNavigation = false,
//                           VoidCallback? onTap,
//                         }) {
//                           return GestureDetector(
//                             onTap: enableNavigation ? onTap : null,
//                             child: Container(
//                               constraints: BoxConstraints(
//                                 minHeight:
//                                     MediaQuery.of(context).size.height * 0.12,
//                                 maxWidth: screenWidth * 0.45,
//                               ),
//                               padding: EdgeInsets.all(
//                                 MediaQuery.of(context).size.width * 0.035,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(10),
//                                 border: Border.all(color: AppColors.border),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.05),
//                                     blurRadius: 4,
//                                     offset: Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Icon(
//                                     icon,
//                                     color: AppColors.primary,
//                                     size: screenWidth * 0.05,
//                                   ),
//                                   SizedBox(
//                                     height:
//                                         MediaQuery.of(context).size.height *
//                                         0.01,
//                                   ),
//                                   Text(
//                                     value,
//                                     style: TextStyle(
//                                       fontSize: screenWidth * 0.045,
//                                       fontWeight: FontWeight.bold,
//                                       color: AppColors.textPrimary,
//                                     ),
//                                     overflow: TextOverflow.ellipsis,
//                                     textAlign: TextAlign.center,
//                                   ),
//                                   SizedBox(height: 5),
//                                   Text(
//                                     label,
//                                     style: TextStyle(
//                                       fontSize: screenWidth * 0.03,
//                                       color: AppColors.textSecondary,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                     maxLines: 2,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         }

//                         if (isNarrow) {
//                           return Column(
//                             children: [
//                               buildStatCard(
//                                 '${loginData?.connectedWebsites ?? 0}',
//                                 'Connected Sites',
//                                 Icons.language,
//                                 enableNavigation: true,
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) => WebsitesScreen(),
//                                     ),
//                                   );
//                                 },
//                               ),
//                               SizedBox(
//                                 height:
//                                     MediaQuery.of(context).size.height * 0.015,
//                               ),
//                               buildStatCard(
//                                 '₦$monthlySpending',
//                                 'Amount Spent',
//                                 Icons.trending_up,
//                                 enableNavigation: false,
//                               ),
//                             ],
//                           );
//                         } else {
//                           return Row(
//                             children: [
//                               Expanded(
//                                 child: buildStatCard(
//                                   '${loginData?.connectedWebsites ?? 0}',
//                                   'Connected Sites',
//                                   Icons.language,
//                                   enableNavigation: true,
//                                   onTap: () {
//                                     Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (context) => WebsitesScreen(),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                               SizedBox(
//                                 width: MediaQuery.of(context).size.width * 0.03,
//                               ),
//                               Expanded(
//                                 child: buildStatCard(
//                                   '₦$monthlySpending',
//                                   'Amount Spent',
//                                   Icons.trending_up,
//                                   enableNavigation: false,
//                                 ),
//                               ),
//                             ],
//                           );
//                         }
//                       },
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),

//                     // Recent Activity - Responsive
//                     Container(
//                       width: double.infinity,
//                       constraints: BoxConstraints(
//                         minHeight: MediaQuery.of(context).size.height * 0.25,
//                         maxWidth: MediaQuery.of(context).size.width * 0.95,
//                       ),
//                       padding: EdgeInsets.all(
//                         MediaQuery.of(context).size.width * 0.035,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.border),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 4,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   'Recent Transactions',
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                 ),
//                               ),
//                               GestureDetector(
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) =>
//                                           TransactionsScreen(),
//                                     ),
//                                   );
//                                 },
//                                 child: Text(
//                                   'View All',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: AppColors.primary,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(
//                             height: MediaQuery.of(context).size.height * 0.02,
//                           ),

//                           if (isLoadingTransactions) ...[
//                             for (int i = 0; i < 3; i++)
//                               Container(
//                                 padding: EdgeInsets.symmetric(vertical: 12),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       width: 32,
//                                       height: 32,
//                                       decoration: BoxDecoration(
//                                         color: Colors.grey[300],
//                                         borderRadius: BorderRadius.circular(8),
//                                       ),
//                                     ),
//                                     SizedBox(width: 12),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Container(
//                                             height: 14,
//                                             width: double.infinity,
//                                             decoration: BoxDecoration(
//                                               color: Colors.grey[300],
//                                               borderRadius:
//                                                   BorderRadius.circular(4),
//                                             ),
//                                           ),
//                                           SizedBox(height: 4),
//                                           Container(
//                                             height: 12,
//                                             width: 100,
//                                             decoration: BoxDecoration(
//                                               color: Colors.grey[300],
//                                               borderRadius:
//                                                   BorderRadius.circular(4),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Container(
//                                       height: 14,
//                                       width: 60,
//                                       decoration: BoxDecoration(
//                                         color: Colors.grey[300],
//                                         borderRadius: BorderRadius.circular(4),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                           ] else if (transactions.isNotEmpty) ...[
//                             ...transactions.map((transaction) {
//                               // Use purpose field instead of title
//                               String title =
//                                   transaction['purpose']?.toString() ??
//                                   'Unknown Transaction';
//                               String date =
//                                   transaction['date']?.toString() ??
//                                   'Unknown Date';
//                               String? process = transaction['process']
//                                   ?.toString();

//                               // Format amount and determine transaction type
//                               String amount = '₦0.00';
//                               // ignore: unused_local_variable
//                               bool isIncoming = false;
//                               Color transactionColor = AppColors.textPrimary;

//                               try {
//                                 if (transaction['amount'] != null) {
//                                   double? amountValue = double.tryParse(
//                                     transaction['amount'].toString(),
//                                   );
//                                   if (amountValue != null) {
//                                     String formattedAmount =
//                                         '₦${amountValue.abs().toStringAsFixed(2)}';

//                                     // Determine if it's incoming or outgoing based on process
//                                     if (process != null &&
//                                         process.toLowerCase().contains('in')) {
//                                       isIncoming = true;
//                                       amount = '+$formattedAmount';
//                                       transactionColor =
//                                           Colors.green; // Green for incoming
//                                     } else {
//                                       isIncoming = false;
//                                       amount = '-$formattedAmount';
//                                       transactionColor =
//                                           Colors.red; // Red for outgoing
//                                     }
//                                   }
//                                 }
//                               } catch (e) {
//                                 amount = '₦0.00';
//                               }

//                               IconData icon = _getTransactionIcon(transaction);

//                               return Container(
//                                 padding: EdgeInsets.symmetric(vertical: 12),
//                                 decoration: BoxDecoration(
//                                   border: Border(
//                                     bottom: BorderSide(
//                                       color: Color(0xFFF3F4F6),
//                                       width: 0.5,
//                                     ),
//                                   ),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       width: 32,
//                                       height: 32,
//                                       decoration: BoxDecoration(
//                                         color: transactionColor.withOpacity(
//                                           0.1,
//                                         ),
//                                         borderRadius: BorderRadius.circular(8),
//                                       ),
//                                       child: Icon(
//                                         icon,
//                                         size: 16,
//                                         color: transactionColor,
//                                       ),
//                                     ),
//                                     SizedBox(width: 12),
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             title,
//                                             style: TextStyle(
//                                               fontSize: 14,
//                                               fontWeight: FontWeight.w500,
//                                               color: AppColors.textPrimary,
//                                             ),
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                           SizedBox(height: 2),
//                                           Row(
//                                             children: [
//                                               Text(
//                                                 date,
//                                                 style: TextStyle(
//                                                   fontSize: 12,
//                                                   color:
//                                                       AppColors.textSecondary,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.end,
//                                       children: [
//                                         Text(
//                                           amount,
//                                           style: TextStyle(
//                                             fontSize: 14,
//                                             fontWeight: FontWeight.w600,
//                                             color:
//                                                 transactionColor, // Use the determined color
//                                           ),
//                                         ),
//                                         // SizedBox(height: 2),
//                                         // Icon(
//                                         //   Icons.arrow_forward_ios,
//                                         //   size: 10,
//                                         //   color: AppColors.textSecondary,
//                                         // ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               );
//                             }),
//                           ] else ...[
//                             // Show "No recent transactions found" message
//                             Container(
//                               padding: EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: AppColors.background,
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     Icons.info_outline,
//                                     color: AppColors.textSecondary,
//                                     size: 18,
//                                   ),
//                                   SizedBox(width: 8),
//                                   Expanded(
//                                     child: Text(
//                                       'No recent transactions found.',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: AppColors.textSecondary,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.06),
//                     // Manage Tickets Button (placed after Recent Transactions)
//                     Container(
//                       width: double.infinity,
//                       height: MediaQuery.of(context).size.height * 0.06,
//                       constraints: BoxConstraints(
//                         minHeight: 45,
//                         maxHeight: 60,
//                         maxWidth: MediaQuery.of(context).size.width * 0.95,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             Colors.orange.shade600,
//                             Colors.deepOrange.shade500,
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.orange.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: ElevatedButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => TicketsScreen(),
//                             ),
//                           );
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.transparent,
//                           shadowColor: Colors.transparent,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         child: Text(
//                           'Manage Tickets',
//                           style: TextStyle(
//                             fontSize: MediaQuery.of(context).size.width * 0.04,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),

//                     // Main CTA Button - Manage All Services
//                     Container(
//                       width: double.infinity,
//                       height: MediaQuery.of(context).size.height * 0.06,
//                       constraints: BoxConstraints(
//                         minHeight: 45,
//                         maxHeight: 60,
//                         maxWidth: MediaQuery.of(context).size.width * 0.95,
//                       ),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.primary, AppColors.secondary],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(10),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.primary.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: ElevatedButton(
//                         onPressed: () {
//                           Navigator.pushNamed(context, '/websites');
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.transparent,
//                           shadowColor: Colors.transparent,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                         ),
//                         child: Text(
//                           'Manage Web Services',
//                           style: TextStyle(
//                             fontSize: MediaQuery.of(context).size.width * 0.04,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: MediaQuery.of(context).size.height * 0.02),
//                   ],
//                 ),
//               ),
//             ),

//             // Logout Button positioned in upper right
//             Positioned(
//               top: 16,
//               right: 16,
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.9),
//                   borderRadius: BorderRadius.circular(8),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 4,
//                       offset: Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: IconButton(
//                   onPressed: _handleLogout,
//                   icon: Icon(
//                     Icons.logout,
//                     color: Colors.red,
//                     size: isSmallScreen ? 20 : 24,
//                   ),
//                   tooltip: 'Logout',
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:autobiz_app/arena/view/widgets/arena_campaign_card.dart';
import 'package:autobiz_app/arena/view/widgets/marketplace_button.dart';
import 'package:autobiz_app/core/widgets/top_snack_bar.dart';
import 'package:autobiz_app/complete_kyc/view/complete_kyc_screen.dart';
import 'package:autobiz_app/const/app_colors.dart';
import 'package:autobiz_app/generate_account/view/generate_account_number.dart';
import 'package:autobiz_app/hosting_screen/presentation/notifier/refresh_data_notifier.dart';
import 'package:autobiz_app/login_screen/presentation/notifier/login_screen_notifier.dart';
import 'package:autobiz_app/login_screen/view/login_screen.dart';
import 'package:autobiz_app/dashboard_screen/view/profile_screen.dart';
import 'package:autobiz_app/data/local_data_storage.dart';
import 'package:autobiz_app/notification/notification_notifier.dart';
import 'package:autobiz_app/notification/notification_screen.dart';
import 'package:autobiz_app/tickets/views/tickets_screen.dart';
import 'package:autobiz_app/transaction_screen/presentation/model/get_history_request.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/get_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/presentation/notifier/recent_history_notifier.dart';
import 'package:autobiz_app/transaction_screen/view/transaction_screen.dart';
import 'package:autobiz_app/utils/enums.dart';
import 'package:autobiz_app/website_screen/view/website_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({
    super.key,
    this.onWebsites,
    this.onMarketplace,
    this.onTransactions,
    this.onSupport,
  });

  final VoidCallback? onWebsites;
  final VoidCallback? onMarketplace;
  final VoidCallback? onTransactions;
  final VoidCallback? onSupport;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      if (!mounted) return;
      _loadRecentTransactions();
      ref.read(notificationsProvider.notifier).init();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pick up notifications saved while the app was in the background.
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationsProvider.notifier).reload();
    }
  }

  Future<void> _loadRecentTransactions() async {
    final now = DateTime.now();
    final filter = FilterData(
      process: 'all',
      startDate: now.subtract(const Duration(days: 30)).toIso8601String(),
      endDate: now.toIso8601String(),
      amountMin: 0,
      amountMax: 999999,
    );
    await Future.wait([
      ref.read(recentHistoryNotifierProvider.notifier).recentHistory(),
      ref
          .read(getHistoryNotifierProvider.notifier)
          .getHistory(filterData: filter),
      ref.read(refreshDataNotifierProvider.notifier).refreshData(),
    ]);
  }

  Future<void> _signOut() async {
    try {
      await ref.read(localStorageProvider).clearSession();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
      ref.invalidate(loginScreenNotifierProvider);
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          const SnackBar(
            content: Text('Could not sign out. Please try again.'),
          ),
          isSuccess: false,
        );
      }
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Account Actions'),
          content: Text('What would you like to do?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showDeleteAccountDialog();
              },
              child: Text(
                'Delete Account',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _signOut();
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text('Delete Account'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete your account?',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              SizedBox(height: 12),
              Text(
                'This action will:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              SizedBox(height: 8),
              _buildWarningPoint('• Permanently delete all your data'),
              _buildWarningPoint('• Remove all connected websites'),
              _buildWarningPoint('• Cannot be undone'),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This action is permanent and irreversible',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showDeleteConfirmationInput();
              },
              child: Text(
                'Delete Account',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWarningPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 8, bottom: 4),
      child: Text(
        text,
        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
      ),
    );
  }

  void _showDeleteConfirmationInput() {
    final TextEditingController confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Deletion'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Type DELETE to confirm:',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              SizedBox(height: 12),
              TextField(
                controller: confirmController,
                decoration: InputDecoration(
                  hintText: 'DELETE',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.red, width: 2),
                  ),
                ),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          actions: [
            TextButton(
              onPressed: () {
                confirmController.dispose();
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                if (confirmController.text.trim() == 'DELETE') {
                  confirmController.dispose();
                  Navigator.of(context).pop();
                  _deleteAccount();
                } else {
                  showTopSnackBar(
                    context,
                    SnackBar(content: Text('Please type DELETE to confirm')),
                    isSuccess: false,
                  );
                }
              },
              child: Text(
                'Delete Forever',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _deleteAccount() {
    // Clear local data (SharedPreferences, local storage, etc.)
    // Add your local data clearing logic here if needed

    // Show success message
    showTopSnackBar(
      context,
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('Account deleted successfully'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
      isSuccess: true,
    );

    // Navigate to login screen
    Future.delayed(Duration(milliseconds: 500), () {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    });
  }

  // Navigate to Complete KYC Screen
  void _navigateToCompleteKyc() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CompleteKycScreen()),
    );
  }

  // Navigate to Notifications Screen
  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  Widget _buildAccountCard(Map<String, dynamic> account) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account['bank_name']?.toString() ?? 'Unknown Bank',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  account['account_number']?.toString() ?? 'N/A',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (account['customer_name'] != null) ...[
                  SizedBox(height: 2),
                  Text(
                    account['customer_name'].toString(),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (account['payment_gateway'] != null) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      account['payment_gateway'].toString(),
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (account['account_number'] != null)
            GestureDetector(
              onTap: () async {
                try {
                  await Clipboard.setData(
                    ClipboardData(text: account['account_number'].toString()),
                  );
                  if (mounted) {
                    showTopSnackBar(
                      context,
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Account number copied to clipboard!',
                              ),
                            ),
                          ],
                        ),
                        duration: Duration(seconds: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      isSuccess: true,
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    showTopSnackBar(
                      context,
                      SnackBar(content: Text('Failed to copy account number')),
                      isSuccess: false,
                    );
                  }
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Copy',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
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

  Widget _buildNotificationBell(int unreadCount) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.indigoInk,
              size: 22,
            ),
            tooltip: 'Notifications',
          ),
          if (unreadCount > 0)
            Positioned(
              top: 4,
              right: 4,
              child: IgnorePointer(
                child: Container(
                  constraints: BoxConstraints(minWidth: 16, minHeight: 16),
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Center(
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = ref
        .watch(loginScreenNotifierProvider)
        .loginScreenResponse
        ?.data;
    final updated = ref
        .watch(refreshDataNotifierProvider)
        .refreshDataResponse
        ?.data;
    final recent = ref.watch(recentHistoryNotifierProvider);
    final history = ref.watch(getHistoryNotifierProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final accounts = (account?.userAutoWalletAccount ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final transactions = <Map<String, dynamic>>[];
    for (final row in [
      ...?recent.recentHistoryResponse?.data,
      ...?history.getHistoryResponse?.data,
    ].whereType<Map<String, dynamic>>()) {
      final alreadyShown = transactions.any((entry) {
        final id = row['wt_id'] ?? row['wallet_id'];
        return (id != null && id == (entry['wt_id'] ?? entry['wallet_id'])) ||
            (row['purpose'] == entry['purpose'] &&
                row['date'] == entry['date']);
      });
      if (!alreadyShown) transactions.add(row);
    }
    final displayName = account?.fullname?.trim();
    final balance = _naira(updated?.walletBalance ?? account?.walletBalance);
    final spent = _naira(
      updated?.totalAmountSpentThisMonth ?? account?.totalAmountSpentThisMonth,
    );
    final loading =
        recent.recentHistoryState.isLoading ||
        history.getHistoryState.isLoading;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadRecentTransactions,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Autobiz',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              _buildNotificationBell(unread),
                              IconButton(
                                tooltip: 'Profile',
                                icon: const Icon(Icons.account_circle_outlined),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ProfileScreen(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: _handleLogout,
                                tooltip: 'Logout',
                                icon: const Icon(Icons.logout_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            displayName == null || displayName.isEmpty
                                ? 'Welcome back'
                                : 'Welcome back, $displayName',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 14),
                          _walletOverview(balance, spent),
                          const SizedBox(height: 22),
                          _sectionHeading('Services'),
                          const SizedBox(height: 10),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = switch (constraints.maxWidth) {
                                >= 720 => 4,
                                >= 285 => 2,
                                _ => 1,
                              };
                              const gap = 10.0;
                              final width =
                                  (constraints.maxWidth - gap * (columns - 1)) /
                                  columns;
                              return Wrap(
                                spacing: gap,
                                runSpacing: gap,
                                children: [
                                  SizedBox(
                                    width: width,
                                    child: _serviceCard(
                                      icon: Icons.language,
                                      title: 'Websites',
                                      subtitle:
                                          '${account?.connectedWebsites ?? 0} connected',
                                      onTap: () => _open(
                                        widget.onWebsites,
                                        const WebsitesScreen(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: width,
                                    child: _serviceCard(
                                      icon: Icons.storefront_outlined,
                                      title: 'Market place',
                                      subtitle: 'Autobiz Arena',
                                      onTap: () => _open(
                                        widget.onMarketplace,
                                        const MarketplaceScreen(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: width,
                                    child: _serviceCard(
                                      icon: Icons.receipt_long_outlined,
                                      title: 'Activity',
                                      subtitle: 'Wallet history',
                                      onTap: () => _open(
                                        widget.onTransactions,
                                        const TransactionsScreen(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: width,
                                    child: _serviceCard(
                                      icon: Icons.support_agent_outlined,
                                      title: 'Support',
                                      subtitle: 'Manage tickets',
                                      onTap: () => _open(
                                        widget.onSupport,
                                        const TicketsScreen(),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          const ArenaCampaignCard(),
                          const SizedBox(height: 12),
                          _walletAccounts(
                            accounts,
                            verified:
                                account?.kyc?.isBvnVerified == 'yes' ||
                                account?.kyc?.isNinVerified == 'yes',
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _sectionHeading('Recent activity'),
                              ),
                              TextButton(
                                onPressed: () => _open(
                                  widget.onTransactions,
                                  const TransactionsScreen(),
                                ),
                                child: const Text('View all'),
                              ),
                            ],
                          ),
                          Card(
                            margin: EdgeInsets.zero,
                            child: Column(
                              children: [
                                if (loading && transactions.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: CircularProgressIndicator(),
                                  )
                                else if (transactions.isEmpty)
                                  const ListTile(
                                    leading: Icon(Icons.inbox_outlined),
                                    title: Text('No recent transactions'),
                                  )
                                else
                                  for (final (index, transaction)
                                      in transactions.take(5).indexed) ...[
                                    if (index > 0)
                                      const Divider(
                                        height: 1,
                                        indent: 16,
                                        endIndent: 16,
                                      ),
                                    _transactionRow(transaction),
                                  ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(VoidCallback? destination, Widget screen) {
    if (destination != null) {
      destination();
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen));
    }
  }

  Widget _sectionHeading(String label) =>
      Text(label, style: Theme.of(context).textTheme.titleLarge);

  Widget _walletOverview(String balance, String spent) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.indigoInk, AppColors.secondary],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                'Wallet balance',
                style: TextStyle(
                  color: AppColors.primarySoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 20,
              color: AppColors.primarySoft,
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          balance,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: Colors.white24),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            const Text(
              'Spent this month',
              style: TextStyle(color: AppColors.primarySoft),
            ),
            Text(
              spent,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _serviceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(icon, size: 18, color: AppColors.primary),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _walletAccounts(
    List<Map<String, dynamic>> accounts, {
    required bool verified,
  }) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Wallet accounts',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (accounts.isEmpty) ...[
            Text(
              verified
                  ? 'Generate your wallet account number.'
                  : 'Complete identity verification to get a wallet account number.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: verified
                    ? () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const GenerateAccountNumber(),
                        ),
                      )
                    : _navigateToCompleteKyc,
                child: Text(
                  verified ? 'Generate Account Number' : 'Complete KYC',
                ),
              ),
            ),
          ] else ...[
            for (final (index, account) in accounts.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              _buildAccountCard(account),
            ],
          ],
        ],
      ),
    ),
  );

  Widget _transactionRow(Map<String, dynamic> transaction) {
    final credit =
        transaction['process']?.toString().toLowerCase().contains('in') == true;
    final value = _naira(
      transaction['amount']?.toString().replaceFirst('-', ''),
    );
    final color = credit ? AppColors.success : AppColors.textPrimary;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.primarySoft,
        foregroundColor: AppColors.primary,
        child: Icon(_getTransactionIcon(transaction), size: 19),
      ),
      title: Text(
        transaction['purpose']?.toString() ?? 'Transaction',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: transaction['date'] == null
          ? null
          : Text(transaction['date'].toString()),
      trailing: Text(
        '${credit ? '+' : '−'}$value',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  String _naira(Object? value) {
    final normalized =
        value?.toString().replaceAll(RegExp(r'[₦,\s]'), '') ?? '';
    final amount = num.tryParse(normalized);
    if (amount == null || !amount.isFinite) return '₦0.00';
    return NumberFormat.currency(symbol: '₦', decimalDigits: 2).format(amount);
  }
}
