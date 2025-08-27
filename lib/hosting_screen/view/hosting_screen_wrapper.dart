// import 'package:autobiz_app/const/app_colors.dart';
// import 'package:autobiz_app/hosting_screen/view/hosting_screen.dart';
// import 'package:autobiz_app/utils/enums.dart';
// import 'package:autobiz_app/website_screen/presentation/model/get_connected_website_response.dart';
// import 'package:autobiz_app/website_screen/presentation/notifier/get_connected_website_notifier.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class HostingWrapperScreen extends ConsumerStatefulWidget {
//   const HostingWrapperScreen({super.key});

//   @override
//   ConsumerState<HostingWrapperScreen> createState() =>
//       _HostingWrapperScreenState();
// }

// class _HostingWrapperScreenState extends ConsumerState<HostingWrapperScreen> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadWebsites();
//     });
//   }

//   void _loadWebsites() {
//     ref
//         .read(getConnectedWebsiteNotifierProvider.notifier)
//         .getConnectedWebsite();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final websiteState = ref.watch(getConnectedWebsiteNotifierProvider);
//     final websites = websiteState.getConnectedWebsiteResponse?.data ?? [];

//     // If only one website, go directly to hosting
//     if (websites.length == 1 &&
//         websiteState.getConnectedWebsiteState == LoadState.idle) {
//       final domain =
//           (websites.first.domainName ??
//                   websites.first.domainUrl ??
//                   'demo.autobiz.app')
//               .toLowerCase();
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => HostingScreen(domain: domain),
//           ),
//         );
//       });
//       return Scaffold(
//         backgroundColor: AppColors.background,
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
//               ),
//               SizedBox(height: 16),
//               Text(
//                 'Loading hosting dashboard...',
//                 style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.background,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             SizedBox(width: 30),
//             Text(
//               'Selected Domain',
//               style: TextStyle(
//                 color: AppColors.textPrimary,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//         centerTitle: false,
//       ),
//       body: websiteState.getConnectedWebsiteState.isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(
//                     valueColor: AlwaysStoppedAnimation<Color>(
//                       AppColors.primary,
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'Loading your websites...',
//                     style: TextStyle(
//                       color: AppColors.textSecondary,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : websiteState.errorMessage != null
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.error_outline, size: 64, color: AppColors.error),
//                   SizedBox(height: 16),
//                   Text(
//                     'Failed to load websites',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     websiteState.errorMessage!,
//                     style: TextStyle(
//                       color: AppColors.textSecondary,
//                       fontSize: 14,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   SizedBox(height: 24),
//                   ElevatedButton(
//                     onPressed: _loadWebsites,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primary,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: Text('Retry', style: TextStyle(color: Colors.white)),
//                   ),
//                 ],
//               ),
//             )
//           : websites.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       color: AppColors.primary,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Icon(
//                       Icons.language_outlined,
//                       size: 40,
//                       color: AppColors.primary,
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   Text(
//                     'No Connected Websites',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 40),
//                     child: Text(
//                       'Connect a website first to manage hosting. Go to Websites section to add your first domain.',
//                       style: TextStyle(
//                         color: AppColors.textSecondary,
//                         fontSize: 14,
//                         height: 1.5,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                   SizedBox(height: 30),
//                   ElevatedButton.icon(
//                     onPressed: () {
//                       Navigator.pushNamed(context, '/websites');
//                     },
//                     icon: Icon(Icons.add, color: Colors.white),
//                     label: Text(
//                       'Add Website',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primary,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 24,
//                         vertical: 12,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : RefreshIndicator(
//               onRefresh: () async => _loadWebsites(),
//               child: SingleChildScrollView(
//                 physics: AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.primary, AppColors.primary],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: AppColors.primary),
//                       ),
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.info_outline,
//                             color: AppColors.primary,
//                             size: 20,
//                           ),
//                           SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Select a domain to manage its hosting settings, plans, and usage statistics.',
//                               style: TextStyle(
//                                 color: AppColors.primary,
//                                 fontSize: 14,
//                                 height: 1.4,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 24),
//                     Text(
//                       'Your Websites (${websites.length})',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     ListView.builder(
//                       shrinkWrap: true,
//                       physics: NeverScrollableScrollPhysics(),
//                       itemCount: websites.length,
//                       itemBuilder: (context, index) {
//                         final website = websites[index];
//                         return Padding(
//                           padding: EdgeInsets.only(bottom: 12),
//                           child: _buildDomainCard(context, website),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildDomainCard(BuildContext context, GetConnectedDatum website) {
//     return GestureDetector(
//       onTap: () {
//         final domain = (website.domainName ?? website.domainUrl ?? 'N/A')
//             .toLowerCase();
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => HostingScreen(domain: domain),
//           ),
//         );
//       },
//       child: Container(
//         padding: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.border),
//           boxShadow: [
//             BoxShadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 2)),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 48,
//               height: 48,
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [AppColors.primary, AppColors.primary],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(Icons.language, color: Colors.white, size: 24),
//             ),
//             SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     website.domainName ?? 'N/A',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   SizedBox(height: 6),
//                   Row(
//                     children: [
//                       Container(
//                         width: 8,
//                         height: 8,
//                         decoration: BoxDecoration(
//                           color: website.status == 'active'
//                               ? AppColors.success
//                               : Colors.orange,
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         website.status?.toUpperCase() ?? 'N/A',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: AppColors.textSecondary,
//                           fontWeight: FontWeight.w500,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       Spacer(),
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.primary,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: Text(
//                           'Manage Hosting',
//                           style: TextStyle(
//                             fontSize: 10,
//                             color: AppColors.primary,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(width: 12),
//             Container(
//               padding: EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.primary,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(
//                 Icons.arrow_forward_ios,
//                 size: 14,
//                 color: AppColors.primary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
