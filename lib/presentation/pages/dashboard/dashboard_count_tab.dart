import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/customer_provider.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/models/task_page_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/presentation/pages/dashboard/customer_data_page.dart';
import 'package:vidyanexis/presentation/pages/dashboard/lead_data_page.dart';
import 'package:vidyanexis/presentation/pages/dashboard/task_data_page.dart';
import 'package:vidyanexis/presentation/pages/home/customer_page.dart';
import 'package:vidyanexis/presentation/pages/home/customer_page_phone.dart';
import 'package:vidyanexis/presentation/pages/home/lead_page.dart';
import 'package:vidyanexis/presentation/pages/home/lead_page_phone.dart';
import 'package:vidyanexis/presentation/pages/home/task_page.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/leads_report_provider.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_page_report.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/controller/models/search_lead_status_model.dart';
import 'package:vidyanexis/controller/models/follow_up_status_model.dart';

class DashboardCountTab extends StatelessWidget {
  final DashboardProvider dashBoardProvider;

  const DashboardCountTab({
    super.key,
    required this.dashBoardProvider,
  });

  @override
  Widget build(BuildContext context) {
    if (dashBoardProvider.leadCountMap.isEmpty &&
        dashBoardProvider.isDashBoardLoading) {
      return _buildSkeleton(context);
    }

    if (dashBoardProvider.leadCountMap.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Text('No data available'),
        ),
      );
    }

    final settingsProvider = Provider.of<SettingsProvider>(context);
    final bool isStatusWise = settingsProvider.statusWiseCount == 1;

    final List<MapEntry<String, int>> items;
    if (isStatusWise) {
      items = dashBoardProvider.leadCountMap.entries
          .where((e) =>
              !e.key.endsWith('_Status_Id') &&
              e.key != 'Status_Wise_Lead_Count')
          .toList();
    } else {
      // Only render the required keys if they exist in the map
      final allowedKeys = [
        if (settingsProvider.menuIsViewMap[130] == 1 ||
            settingsProvider.menuIsViewMap[139] == 1)
          'Total_Leads',
        if (settingsProvider.menuIsViewMap[131] == 1 ||
            settingsProvider.menuIsViewMap[140] == 1)
          'Fresh_Leads',
        if (settingsProvider.menuIsViewMap[132] == 1 ||
            settingsProvider.menuIsViewMap[141] == 1)
          settingsProvider.newDashboardCount == 1
              ? 'Confirmed_Leads' // only for comorin
              : 'Upcoming_Followup',
        if (settingsProvider.menuIsViewMap[124] == 1 ||
            settingsProvider.menuIsViewMap[133] == 1)
          'New_Leads',
        if (settingsProvider.menuIsViewMap[125] == 1 ||
            settingsProvider.menuIsViewMap[134] == 1)
          'Missed_Leads',
        if (settingsProvider.menuIsViewMap[126] == 1 ||
            settingsProvider.menuIsViewMap[135] == 1)
          'Followup_Leads',
        if (settingsProvider.menuIsViewMap[127] == 1 ||
            settingsProvider.menuIsViewMap[136] == 1)
          'Not_Interested',
        if (settingsProvider.menuIsViewMap[128] == 1 ||
            settingsProvider.menuIsViewMap[137] == 1)
          'Transferred_Leads',
        if (settingsProvider.menuIsViewMap[129] == 1 ||
            settingsProvider.menuIsViewMap[138] == 1)
          'Completed_Leads',
        if (settingsProvider.menuIsViewMap[187] == 1) 'Total_Task',
        if (settingsProvider.menuIsViewMap[228] == 1) 'Converted_Customers',
        if (settingsProvider.menuIsViewMap[229] == 1)
          'Converted_Documents_Pending',
        if (settingsProvider.menuIsViewMap[230] == 1) 'On_Hold_Leads',
        if (settingsProvider.menuIsViewMap[231] == 1) 'Follow_Up_Tasks',
        if (settingsProvider.menuIsViewMap[232] == 1) 'No_Feasibility_Tasks',
      ];
      items = dashBoardProvider.leadCountMap.entries
          .where((e) => allowedKeys.contains(e.key))
          .toList();
    }

    if (items.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(
          child: Text('No data available'),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2; // Mobile gets 2 cards per row
          double aspectRatio = 1.05; // Generous height to avoid title wrap overflow on mobile

          if (constraints.maxWidth > 1200) {
            crossAxisCount = 4; // 4 cards per row for large screens (4, 4, 1)
            aspectRatio = 2.4;
          } else if (constraints.maxWidth > 900) {
            crossAxisCount = 4;
            aspectRatio = 2.0;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
            aspectRatio = 1.6;
          } else if (constraints.maxWidth > 400) {
            crossAxisCount = 2;
            aspectRatio = 1.15;
          }

          final double spacing = 24.0;
          final double availableWidth =
              constraints.maxWidth - (spacing * (crossAxisCount - 1));
          final double itemWidth = availableWidth / crossAxisCount;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: aspectRatio,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final String keyword = item.key;
              final int count = item.value;
              final theme = _getCardThemeForKeyword(keyword);

              return _DashboardCard(
                keyword: keyword,
                count: count,
                theme: theme,  
                onTap: () async {
                  if (isStatusWise) {
                    final targetStatusId =
                        await _resolveStatusId(context, keyword);
                    debugPrint(
                        'Status Wise Tap: keyword="$keyword" -> Status_Id=$targetStatusId');

                    final dropDownProvider =
                        Provider.of<DropDownProvider>(context, listen: false);
                    final leadReportProvider =
                        Provider.of<LeadReportProvider>(context, listen: false);

                    if (targetStatusId != null && targetStatusId > 0) {
                      if (!dropDownProvider.leadStatuses
                          .any((s) => s.statusId == targetStatusId)) {
                        dropDownProvider.leadStatuses.add(
                          SearchLeadStatusModel(
                            statusId: targetStatusId,
                            statusName: keyword,
                          ),
                        );
                      }
                      leadReportProvider.setStatus(targetStatusId);
                    } else {
                      leadReportProvider.setStatus(0);
                    }

                    leadReportProvider.clearDateFilter();
                    leadReportProvider.resetPagination();

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const LeadPageReport(fromDashBoard: true),
                      ),
                    );

                    // Refresh counts when user returns
                    if (context.mounted) {
                      await dashBoardProvider.getLeadDashboardCount(
                          context: context);
                    }
                    return;
                  }

                  //Only for future solar
                  if (settingsProvider.futureSolarDashboard == 1) {
                  final side =
                      Provider.of<SidebarProvider>(context, listen: false);
                  final isWeb = AppStyles.isWebScreen(context);
                  int? statusId;

                  if (keyword == 'Converted_Documents_Pending') {
                    statusId = dashBoardProvider
                        .leadCountMap['Converted_Documents_Pending_Status_Id'];
                  } else if (keyword == 'On_Hold_Leads') {
                    statusId = dashBoardProvider
                        .leadCountMap['On_Hold_Leads_Status_Id'];
                  } else if (keyword == 'Follow_Up_Tasks') {
                    statusId = dashBoardProvider
                        .leadCountMap['Follow_Up_Tasks_Status_Id'];
                  } else if (keyword == 'No_Feasibility_Tasks') {
                    statusId = dashBoardProvider
                        .leadCountMap['No_Feasibility_Tasks_Status_Id'];
                  }

                  debugPrint('Keyword: $keyword');
                  debugPrint('Status ID: $statusId');

                  // Let the current frame finish so the UI feels responsive
                  WidgetsBinding.instance.addPostFrameCallback((_) async {
                    if (keyword == 'Total_Task' ||
                        keyword == 'Follow_Up_Tasks' ||
                        keyword == 'No_Feasibility_Tasks' ||
                        keyword == 'Converted_Documents_Pending') {
                      // Task
                      context.read<TaskPageProvider>().setDashboardStatus(0);
                      if (statusId != null) {
                        context
                            .read<TaskPageProvider>()
                            .setDashboardStatus(statusId);
                      }
                      if (isWeb) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const TaskPage(fromDashBoard: true)),
                        );
                      } else {
                        side.setReportPage(const TaskPage());
                      }
                    } else if (keyword == 'Converted_Customers' ||
                        keyword == 'On_Hold_Leads') {
                      // Customer
                      context.read<CustomerProvider>().setDashboardStatus(0);
                      if (statusId != null) {
                        context
                            .read<CustomerProvider>()
                            .setDashboardStatus(statusId);
                      }
                      if (isWeb) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const CustomerPage(fromDashBoard: true)),
                        );
                      } else {
                        side.setReportPage(const CustomerPagePhone());
                      }
                    } else {
                      // Lead
                      context.read<LeadsProvider>().setDashboardStatus(0);
                      if (statusId != null) {
                        context
                            .read<LeadsProvider>()
                            .setDashboardStatus(statusId);
                      }
                      if (isWeb) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const LeadPage(fromDashBoard: true)),
                        );
                      } else {
                        side.setReportPage(const LeadPagePhone());
                      }
                    }
                  });
                  } else {
                    // for every other project except future solar
                    if (keyword == 'Total_Task' ||
                        keyword == 'Follow_Up_Tasks' ||
                        keyword == 'No_Feasibility_Tasks' ||
                        keyword == 'Converted_Documents_Pending') {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TotalTaskDataPage(
                            source: keyword,
                            fromDate: dashBoardProvider.formattedFromDate,
                            toDate: dashBoardProvider.formattedToDate,
                            user: dashBoardProvider.selectedUser,
                          ),
                        ),
                      );
                    } else if (keyword == 'Converted_Customers' ||
                        keyword == 'On_Hold_Leads') {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomerDataPage(
                            source: keyword,
                            fromDate: dashBoardProvider.formattedFromDate,
                            toDate: dashBoardProvider.formattedToDate,
                            user: dashBoardProvider.selectedUser,
                          ),
                        ),
                      );
                    } else {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LeadDataPage(
                            source: keyword,
                            fromDate: dashBoardProvider.formattedFromDate,
                            toDate: dashBoardProvider.formattedToDate,
                            user: dashBoardProvider.selectedUser,
                          ),
                        ),
                      );
                    }

                    // Refresh counts when user returns from any card page
                    if (context.mounted) {
                      await dashBoardProvider.getLeadDashboardCount(
                          context: context);
                    }
                  }
                },  
              );
            },
          );
        },
      ),
    );
  }

  Future<int?> _resolveStatusId(BuildContext context, String keyword) async {
    final dropDownProvider =
        Provider.of<DropDownProvider>(context, listen: false);

    String norm(String s) =>
        s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

    final normKey = norm(keyword);
    if (normKey.isEmpty) return null;

    int? searchInList(Iterable<dynamic> list) {
      // 1. Exact normalized match
      for (var item in list) {
        String name = '';
        int id = 0;
        if (item is SearchLeadStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is FollowUpStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is Map) {
          name = (item['Status_Name'] ??
                  item['status_name'] ??
                  item['StatusName'] ??
                  item['name'] ??
                  '')
              .toString();
          id = int.tryParse((item['Status_Id'] ??
                      item['status_id'] ??
                      item['StatusId'] ??
                      item['id'] ??
                      0)
                  .toString()) ??
              0;
        }
        if (id > 0 && norm(name) == normKey) {
          return id;
        }
      }
      // 2. Contains match
      for (var item in list) {
        String name = '';
        int id = 0;
        if (item is SearchLeadStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is FollowUpStatusModel) {
          name = item.statusName ?? '';
          id = item.statusId ?? 0;
        } else if (item is Map) {
          name = (item['Status_Name'] ??
                  item['status_name'] ??
                  item['StatusName'] ??
                  item['name'] ??
                  '')
              .toString();
          id = int.tryParse((item['Status_Id'] ??
                      item['status_id'] ??
                      item['StatusId'] ??
                      item['id'] ??
                      0)
                  .toString()) ??
              0;
        }
        if (id > 0 &&
            (norm(name).contains(normKey) || normKey.contains(norm(name)))) {
          return id;
        }
      }
      return null;
    }

    // 1. Search in cached lists in DropDownProvider
    int? foundId = searchInList(dropDownProvider.leadStatuses) ??
        searchInList(dropDownProvider.followUpData) ??
        searchInList(dropDownProvider.followUpStatusList);
    if (foundId != null && foundId > 0) return foundId;

    // 2. Fetch directly from status/Search_status API
    try {
      final endpoints = [
        '${HttpUrls.searchStatus}?Status_Name=${Uri.encodeComponent(keyword)}&status_Name=${Uri.encodeComponent(keyword)}',
        '${HttpUrls.searchStatus}?Status_Name=&status_Name=&Page_Index=1&PageSize=1000',
        '${HttpUrls.searchStatus}?Status_Name=&status_Name=&ViewIn_Id=1&Page_Index=1&PageSize=1000',
      ];

      for (var ep in endpoints) {
        final response = await HttpRequest.httpGetRequest(endPoint: ep);
        if (response.statusCode == 200 && response.data != null) {
          List<dynamic> rawList = [];
          final data = response.data;
          if (data is List) {
            if (data.isNotEmpty && data.first is List) {
              rawList = data.first as List;
            } else {
              rawList = data;
            }
          } else if (data is Map) {
            if (data['data'] is List) {
              if ((data['data'] as List).isNotEmpty &&
                  (data['data'] as List).first is List) {
                rawList = (data['data'] as List).first as List;
              } else {
                rawList = data['data'] as List;
              }
            } else if (data['Data'] is List) {
              rawList = data['Data'] as List;
            }
          }

          if (rawList.isNotEmpty) {
            // Update dropDownProvider.leadStatuses if empty
            final newModels = rawList
                .whereType<Map>()
                .map((m) => SearchLeadStatusModel.fromJson(
                    Map<String, dynamic>.from(m)))
                .toList();
            if (newModels.isNotEmpty && dropDownProvider.leadStatuses.isEmpty) {
              dropDownProvider.setLeadStatuses(newModels);
            }

            final matchId = searchInList(rawList);
            if (matchId != null && matchId > 0) {
              return matchId;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error searching status id: $e');
    }

    // 3. Fallback: numeric parse if keyword itself is numeric
    return int.tryParse(keyword.trim());
  }

  _CardTheme _getCardThemeForKeyword(String keyword) {
    const blue = [Color(0xFFEDF3FC), Color(0xFFE3ECFA)];
    const blueAccent = Color(0xFF1D6FE8);
    const indigo = [Color(0xFFEDEBF9), Color(0xFFE5E3F6)];
    const indigoAccent = Color(0xFF5B4CE6);
    const purple = [Color(0xFFF5EAF7), Color(0xFFEEE0F2)];
    const purpleAccent = Color(0xFFB832C7);
    const rose = [Color(0xFFFCEAEB), Color(0xFFF8DFE2)];
    const roseAccent = Color(0xFFE12D4D);
    const green = [Color(0xFFE9F6EC), Color(0xFFDFEFE3)];
    const greenAccent = Color(0xFF16A34A);
    const amber = [Color(0xFFFAF0E6), Color(0xFFF5E7DA)];
    const amberAccent = Color(0xFFEA8C00);

    switch (keyword) {
      case 'Total_Leads':
        return const _CardTheme(blue, blueAccent, Icons.group_outlined);
      case 'Fresh_Leads':
        return const _CardTheme(amber, amberAccent, Icons.bolt_outlined);
      case 'Missed_Leads':
        return const _CardTheme(rose, roseAccent, Icons.error_outline);
      case 'Completed_Leads':
        return const _CardTheme(
            green, greenAccent, Icons.check_circle_outline);
      case 'Followup_Leads':
        return const _CardTheme(
            indigo, indigoAccent, Icons.calendar_today_outlined);
      case 'Upcoming_Followup':
        return const _CardTheme(purple, purpleAccent, Icons.access_time_outlined);
      case 'New_Leads':
        return const _CardTheme(green, greenAccent, Icons.fiber_new_outlined);
      case 'Not_Interested':
        return const _CardTheme(rose, roseAccent, Icons.block_outlined);
      case 'Transferred_Leads':
        return const _CardTheme(blue, blueAccent, Icons.swap_horiz_outlined);
      case 'Converted_Customers':
        return const _CardTheme(green, greenAccent, Icons.swap_horiz_outlined);
      case 'Converted_Documents_Pending':
        return const _CardTheme(amber, amberAccent, Icons.swap_horiz_outlined);
      case 'On_Hold_Leads':
        return const _CardTheme(
            amber, amberAccent, Icons.pending_actions_outlined);
      case 'Follow_Up_Tasks':
        return const _CardTheme(
            indigo, indigoAccent, Icons.calendar_today_outlined);
      case 'No_Feasibility_Tasks':
        return const _CardTheme(rose, roseAccent, Icons.error_outline);
    }

    final lower = keyword.toLowerCase();
    if (lower.contains('fresh') || lower.contains('new')) {
      return const _CardTheme(amber, amberAccent, Icons.bolt_outlined);
    } else if (lower.contains('inspection')) {
      return const _CardTheme(blue, blueAccent, Icons.visibility_outlined);
    } else if (lower.contains('installation')) {
      return const _CardTheme(
          indigo, indigoAccent, Icons.build_circle_outlined);
    } else if (lower.contains('agreement') || lower.contains('upload')) {
      return const _CardTheme(blue, blueAccent, Icons.upload_file_outlined);
    } else if (lower.contains('redeemed') && !lower.contains('not')) {
      return const _CardTheme(green, greenAccent, Icons.check_circle_outline);
    } else if (lower.contains('disbursed') && !lower.contains('pending')) {
      return const _CardTheme(green, greenAccent, Icons.check_circle_outline);
    } else if (lower.contains('not redeemed') ||
        lower.contains('rejected') ||
        lower.contains('cancel')) {
      return const _CardTheme(rose, roseAccent, Icons.highlight_off_outlined);
    } else if (lower.contains('disbursal') || lower.contains('subsidy')) {
      return const _CardTheme(
          purple, purpleAccent, Icons.currency_rupee_outlined);
    } else if (lower.contains('pending') ||
        lower.contains('hold') ||
        lower.contains('open')) {
      return const _CardTheme(
          amber, amberAccent, Icons.pending_actions_outlined);
    } else if (lower.contains('hot')) {
      return const _CardTheme(rose, roseAccent, Icons.whatshot_outlined);
    } else if (lower.contains('cold')) {
      return const _CardTheme(blue, blueAccent, Icons.ac_unit_outlined);
    } else if (lower.contains('warm')) {
      return const _CardTheme(amber, amberAccent, Icons.wb_sunny_outlined);
    } else if (lower.contains('done') || lower.contains('complete')) {
      return const _CardTheme(green, greenAccent, Icons.task_alt_outlined);
    }

    const palettes = [
      _CardTheme(blue, blueAccent, Icons.assignment_outlined),
      _CardTheme(indigo, indigoAccent, Icons.search_outlined),
      _CardTheme(purple, purpleAccent, Icons.insert_chart_outlined),
      _CardTheme(rose, roseAccent, Icons.pie_chart_outline),
      _CardTheme(green, greenAccent, Icons.analytics_outlined),
      _CardTheme(amber, amberAccent, Icons.trending_up_outlined),
    ];
    return palettes[keyword.hashCode.abs() % palettes.length];
  }

  Widget _buildSkeleton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.4,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 30,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Container(
                      height: 20,
                      width: 20,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CardTheme {
  final List<Color> gradientColors;
  final Color accentColor;
  final IconData icon;
  const _CardTheme(this.gradientColors, this.accentColor, this.icon);
}

class _DashboardCard extends StatefulWidget {
  final String keyword;
  final int count;
  final _CardTheme theme;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.keyword,
    required this.count,
    required this.theme,
    required this.onTap,
  });

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final String displayTitle =
        widget.keyword.replaceAll('_', ' ').toUpperCase();

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered ? 1.03 : 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _isHovered ? -4.0 : 0.0, 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.theme.gradientColors,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.theme.accentColor
                    .withValues(alpha: _isHovered ? 0.35 : 0.0),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.theme.accentColor
                      .withValues(alpha: _isHovered ? 0.22 : 0.08),
                  blurRadius: _isHovered ? 18 : 10,
                  offset: Offset(0, _isHovered ? 8 : 4),
                )
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Primary Metric
                    Text(
                      widget.count.toString(),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Title
                    Expanded(
                      child: Text(
                        displayTitle,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                          letterSpacing: 0.3,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                // Top-Right Icon Badge
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.theme.icon,
                      color: widget.theme.accentColor,
                      size: 20,
                    ),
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
