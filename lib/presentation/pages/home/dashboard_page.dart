import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/presentation/pages/home/notifications_page.dart';
import 'package:vidyanexis/presentation/pages/home/task_summary_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/pages/dashboard/task_overview_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/custom_tab.dart';
import 'package:vidyanexis/controller/attendance_report_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/add_attendance.dart';
import 'package:vidyanexis/presentation/pages/dashboard/lead_overview_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/work_overview_tab.dart';

// import 'package:vidyanexis/presentation/widgets/home/dashboard_task_count_card.dart';
// import 'package:vidyanexis/presentation/pages/home/task_page.dart';
import 'package:vidyanexis/presentation/pages/dashboard/amc_notification_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/payment_reminder_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/dashboard_count_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/dashboard_renvolt_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/customer_outstanding_summary_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/user_activity_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/attendance_dashboard_tab.dart';
import 'package:vidyanexis/presentation/pages/travel_allowance/travel_allowance_page.dart';
import 'package:vidyanexis/controller/location_tracking_provider.dart';
import 'package:vidyanexis/presentation/pages/location/location_tracking_page.dart';
import 'package:vidyanexis/presentation/pages/dashboard/lead_flow_tab.dart';
import 'package:vidyanexis/presentation/pages/dashboard/task_count_summary_tab.dart';

class DashBoardPage extends StatefulWidget {
  const DashBoardPage({super.key});

  @override
  State<DashBoardPage> createState() => _DashBoardPageState();
}

class _DashBoardPageState extends State<DashBoardPage> {
  int userId = 0;
  String userName = "";
  String userType = "";

  bool _isFirstBuild = true;
  bool _hasLoadedInitialTab = false;
  int _safeTabIndex(List<int> allowedTabs, int tabIndex) {
    if (allowedTabs.isEmpty) return 0;
    return tabIndex.clamp(0, allowedTabs.length - 1);
  }

  @override
  void initState() {
    super.initState();
    print('[PERF-BOOT] DashboardPage created');

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final dashInitStart = DateTime.now().millisecondsSinceEpoch;
      print('[PERF-BOOT] Dashboard shell visible');
      print(
          '[PERF-RELOAD] Dashboard Page initState postFrameCallback started at ${DateTime.now().toIso8601String()}');

      // Safe to call notifyListeners here â€” first frame is already committed
      final dashBoardProvider =
          context.read<DashboardProvider>();
      dashBoardProvider.changeTab(0);

      final dropDownProvider =
          context.read<DropDownProvider>();
      final settingsProvider =
          context.read<SettingsProvider>();

      SharedPreferences preferences = await SharedPreferences.getInstance();
      if (!mounted) return;
      userId = int.tryParse(preferences.getString('userId') ?? "0") ?? 0;
      userName = preferences.getString('userName') ?? "";
      userType = preferences.getString('userType') ?? "";

      if (userType != "1" && dashBoardProvider.selectedUser != userId) {
        dashBoardProvider.setUserFilterStatus(userId);
      }

      // 1. Priority 1: Load data for the active dashboard tab FIRST
      final allowedTabs = <int>[
        if ((settingsProvider.menuIsViewMap[84]).toString() == '1') 6,
        if ((settingsProvider.menuIsViewMap[233]).toString() == '1') 12, // Task Count Summary
        if ((settingsProvider.menuIsViewMap[49]).toString() == '1') 0,
        if ((settingsProvider.menuIsViewMap[50]).toString() == '1') 1,
        if ((settingsProvider.menuIsViewMap[76]).toString() == '1') 4,
        if ((settingsProvider.menuIsViewMap[77]).toString() == '1') 5,
        if ((settingsProvider.menuIsViewMap[51]).toString() == '1') 2,
        if ((settingsProvider.menuIsViewMap[52]).toString() == '1') 3,
        if ((settingsProvider.menuIsViewMap[152]).toString() == '1') 7,
        if (userType == "1") 8,
        if (userType == "1") 9,
        if (settingsProvider.hasTravelAllowancePermission) 10,
        11, // Lead Flow
      ];

      if (allowedTabs.isNotEmpty && settingsProvider.menuIsViewMap.isNotEmpty) {
        _hasLoadedInitialTab = true;
        if (!mounted) return;
        final safeIndex = _safeTabIndex(allowedTabs, dashBoardProvider.tabIndex);
        final activeTab = allowedTabs[safeIndex];
        final apiStart = DateTime.now().millisecondsSinceEpoch;
        print('[PERF-DATA] dashboard API started');
        await dashBoardProvider.loadDataForTab(activeTab, context);
        print(
            '[PERF-DATA] dashboard API completed: ${DateTime.now().millisecondsSinceEpoch - apiStart} ms');
      }

      // Immediately display dashboard shell & card data
      if (mounted) {
        setState(() {});
        print('[PERF-DATA] dashboard data rendered');
        print(
            '[PERF-RELOAD] Dashboard UI updated / fully usable: ${DateTime.now().millisecondsSinceEpoch - dashInitStart} ms');
      }

      // 2. Priority 2: Non-critical background requests (Dropdowns & Attendance)
      dropDownProvider.getUserDetails(context);
      dropDownProvider.getFollowUpStatus(context, "1");
      settingsProvider.searchBranch(context);
      settingsProvider.searchDepartment('', context);

      if (userId != 0 && mounted) {
        final attendanceProvider =
            context.read<AttendanceReportProvider>();
        print('[PERF-RELOAD] Attendance check started in background');
        attendanceProvider.checkIsCheckedIn(userId).then((_) {
          print('[PERF-RELOAD] Attendance check completed in background');
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isFirstBuild) {
      print('[PERF-BOOT] DashboardPage first build');
      _isFirstBuild = false;
    }
    DashboardProvider dashBoardProvider =
        context.watch<DashboardProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    final allowedTabs = <int>[
      if ((settingsProvider.menuIsViewMap[84]).toString() == '1') 6,
      if ((settingsProvider.menuIsViewMap[233]).toString() == '1') 12, // Task Count Summary
      if ((settingsProvider.menuIsViewMap[49]).toString() == '1') 0,
      if ((settingsProvider.menuIsViewMap[50]).toString() == '1') 1,
      if ((settingsProvider.menuIsViewMap[76]).toString() == '1') 4,
      if ((settingsProvider.menuIsViewMap[77]).toString() == '1') 5,
      if ((settingsProvider.menuIsViewMap[51]).toString() == '1') 2,
      if ((settingsProvider.menuIsViewMap[52]).toString() == '1') 3,
      if ((settingsProvider.menuIsViewMap[152]).toString() == '1') 7,
      if (userType == "1") 8,
      if (userType == "1") 9,
      if (settingsProvider.hasTravelAllowancePermission) 10,
      11, // Lead Flow
    ];

    if (allowedTabs.isNotEmpty && !_hasLoadedInitialTab && settingsProvider.menuIsViewMap.isNotEmpty) {
      _hasLoadedInitialTab = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final safeIndex = _safeTabIndex(allowedTabs, dashBoardProvider.tabIndex);
        dashBoardProvider.loadDataForTab(allowedTabs[safeIndex], context);
      });
    }

    Widget dateFilterBtn = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: allowedTabs.isEmpty
            ? null
            : () => onClickTopButton(
                  context,
                  allowedTabs[
                      _safeTabIndex(allowedTabs, dashBoardProvider.tabIndex)],
                ),
        borderRadius: BorderRadius.circular(4),
        child: Ink(
          height: AppStyles.isWebScreen(context) ? 38 : 34,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              const Icon(Icons.calendar_today_rounded,
                  size: 13, color: AppColors.secondaryBlue),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  dashBoardProvider.fromDate == null &&
                          dashBoardProvider.toDate == null
                      ? 'All Dates'
                      : '${dashBoardProvider.formattedFromDate} - ${dashBoardProvider.formattedToDate}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryBlue,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Widget staffFilterBtn = Material(
      color: Colors.transparent,
      child: Ink(
        height: AppStyles.isWebScreen(context) ? 38 : 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(4),
        ),
        child: allowedTabs.isEmpty
            ? const SizedBox.shrink()
            : _buildAssignedStaffFilter(
                dashBoardProvider,
                allowedTabs[
                    _safeTabIndex(allowedTabs, dashBoardProvider.tabIndex)],
              ),
      ),
    );

    Widget attendanceBtn = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: BlocBuilder<AttendanceReportProvider, int>(
        builder: (context, _) {
final attendanceProvider = context.read<AttendanceReportProvider>();
          if (settingsProvider.menuIsViewMap[26].toString() != '1') {
            return const SizedBox.shrink();
          }

          final isWeb = AppStyles.isWebScreen(context);
          final btnHeight = isWeb ? 38.0 : 74.0;

          if (attendanceProvider.isCompletedToday) {
            return Container(
              height: btnHeight,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFDCFCE7)),
              ),
              child: isWeb
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF16A34A), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Done',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF16A34A),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF16A34A), size: 18),
                        const SizedBox(height: 2),
                        Text(
                          'Done',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF16A34A),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
            );
          }

          return Container(
            height: btnHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF0052FF),
            ),
            child: ElevatedButton(
              onPressed: () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return const AddAttendanceWidget(
                        editId: '0', isEdit: false, user: '', userId: 0);
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: isWeb ? 16 : 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: isWeb
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fingerprint_rounded, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Attendance',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.fingerprint_rounded, size: 20),
                        const SizedBox(height: 2),
                        Text(
                          'Attendance',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );

    Widget trackingStatusBtn = BlocBuilder<LocationTrackingProvider, int>(
      builder: (context, _) {
final trackingProvider = context.read<LocationTrackingProvider>();
        final isWeb = AppStyles.isWebScreen(context);
        final btnHeight = isWeb ? 38.0 : 74.0;
        final isTracking = trackingProvider.isTracking;
        final pending = trackingProvider.pendingLocationCount;
        final isSyncing = trackingProvider.isSyncing;
        final isOnline = trackingProvider.isOnline;

        Color dotColor;
        String statusLabel;
        if (isTracking) {
          dotColor = isSyncing
              ? AppColors.secondaryBlue
              : (!isOnline ? Colors.orange : const Color(0xFF16A34A));
          statusLabel =
              isSyncing ? 'Syncing' : (!isOnline ? 'Offline' : 'Tracking');
        } else {
          dotColor = Colors.grey.shade400;
          statusLabel = 'GPS Off';
        }

        return Container(
          height: btnHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isTracking
                  ? AppColors.techityfyGrey.withValues(alpha: 0.3)
                  : Colors.grey.shade300,
              width: 1,
            ),
            color: Colors.white,
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LocationTrackingPage()),
              );
            },
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isWeb ? 12 : 8),
              child: isWeb
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Duty GPS ($statusLabel)',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textBlack,
                          ),
                        ),
                        if (pending > 0) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$pending',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.red.shade800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: dotColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.my_location_rounded,
                              size: 16,
                              color: isTracking
                                  ? AppColors.techityfyGrey
                                  : Colors.grey.shade500,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          statusLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isTracking
                                ? AppColors.techityfyGrey
                                : AppColors.textGrey3,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );

    return Scaffold(
      drawer: AppStyles.isWebScreen(context) ? null : const SidebarDrawer(),
      appBar: !AppStyles.isWebScreen(context)
          ? CustomAppBar(
              title: 'Dashboard',
              showSearch: false,
              showFilterIcon: false,
              showSort: false,
              onSearch: (String query) {},
            )
          : null,
      backgroundColor: AppColors.scaffoldColor,
      body: RefreshIndicator(
        onRefresh: () => dashBoardProvider.refreshDashboardData(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding:
              EdgeInsets.zero, // Remove padding here, add inside containers

          children: [
            // Premium Header Section
            Container(
              padding: const EdgeInsets.only(
                  top: 4, left: 16, right: 16, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AppStyles.isWebScreen(context)
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 4,
                          child: CustomTab(
                              dashBoardProvider: dashBoardProvider,
                              userType: userType),
                        ),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: dateFilterBtn),
                        const SizedBox(width: 12),
                        Expanded(flex: 2, child: staffFilterBtn),
                        const SizedBox(width: 12),
                        attendanceBtn,
                        const SizedBox(width: 12),
                        trackingStatusBtn,
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTab(
                            dashBoardProvider: dashBoardProvider,
                            userType: userType),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  dateFilterBtn,
                                  const SizedBox(height: 6),
                                  staffFilterBtn,
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            attendanceBtn,
                            const SizedBox(width: 8),
                            trackingStatusBtn,
                          ],
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 16),

            // Tab Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Builder(builder: (context) {
                if (allowedTabs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final safeIndex =
                    _safeTabIndex(allowedTabs, dashBoardProvider.tabIndex);
                final activeTab = allowedTabs[safeIndex];

                switch (activeTab) {
                  case 6:
                    return settingsProvider.dashboardRenvolt == 1
                        ? DashboardRenvoltTab(
                            dashBoardProvider: dashBoardProvider)
                        : DashboardCountTab(
                            dashBoardProvider: dashBoardProvider);
                  case 0:
                    return LeadsOverViewTab(
                      dashBoardProvider: dashBoardProvider,
                      taskAllocationData:
                          dashBoardProvider.taskAllocationSummaryData,
                      followUpLeadData: dashBoardProvider.followUpSummaryData,
                      leadConversionData: dashBoardProvider.conversionData,
                      countLeadData: dashBoardProvider.conversionCountData,
                      pieData: dashBoardProvider.leadProgressReport,
                    );
                  case 1:
                    return WorkOverViewTab(
                      dashboardProvider: dashBoardProvider,
                      taskData: dashBoardProvider.taskAllocationSummaryData,
                      data: dashBoardProvider.conversionData,
                      countLeadData: dashBoardProvider.conversionCountData,
                    );
                  case 4:
                    return const AmcNotificationTab();
                  case 5:
                    return const PaymentReminderTab();
                  case 2:
                    return const TaskOverviewTab();
                  case 3:
                    return const TaskSummaryPage();
                  case 7:
                    return const CustomerOutstandingSummaryTab();
                  case 8:
                    return const UserActivityTab();
                  case 9:
                    return AttendanceDashboardTab(
                        dashBoardProvider: dashBoardProvider);
                  case 10:
                    return const TravelAllowancePage(
                        isEmbeddedInDashboard: true);
                                    case 11:
                    return const LeadFlowTab();
                  case 12:
                    return TaskCountSummaryTab(
                        dashBoardProvider: dashBoardProvider);
                  default:
                    return const SizedBox.shrink();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  void onClickTopButton(BuildContext context, int activeTab) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (contextx) => BlocBuilder<DashboardProvider, int>(
        builder: (contextx, _) {
final dashBoardProvider = contextx.read<DashboardProvider>();
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            contentPadding: const EdgeInsets.all(10),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Center(
                      child: Text(
                        'Choose Date',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List<Widget>.generate(dateButtonTitles.length,
                          (index) {
                        String title = dateButtonTitles[index];
                        return ActionChip(
                          onPressed: () {
                            dashBoardProvider.setDateFilter(title);
                            dashBoardProvider.selectDateFilterOption(index);
                          },
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(title),
                          backgroundColor:
                              dashBoardProvider.selectedDateFilterIndex == index
                                  ? const Color(0xFF0052FF)
                                  : Colors.white,
                          labelStyle: TextStyle(
                            color: dashBoardProvider.selectedDateFilterIndex ==
                                    index
                                ? Colors.white
                                : Colors.black,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Pick a date',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: dashBoardProvider.fromDate ??
                                    DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (pickedDate != null) {
                                dashBoardProvider.setFromDate(pickedDate);
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: dashBoardProvider.fromDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(dashBoardProvider.fromDate!)
                                  : 'From Date',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate:
                                    dashBoardProvider.toDate ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                              );
                              if (pickedDate != null) {
                                dashBoardProvider.setToDate(pickedDate);
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              hintText: dashBoardProvider.toDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(dashBoardProvider.toDate!)
                                  : 'To Date',
                              suffixIcon: const Icon(Icons.calendar_month),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          print(
                              '[PERF-RELOAD] Date filter changed (apply clicked)');
                          dashBoardProvider.formatDate();
                          dashBoardProvider.loadDataForTab(activeTab, context);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          backgroundColor: const Color(0xFF0052FF),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Apply',
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      height: 40,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          print('[PERF-RELOAD] Date filter cleared');
                          dashBoardProvider.selectDateFilterOption(null);
                          dashBoardProvider.loadDataForTab(activeTab, context);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                          backgroundColor: AppColors.textRed.withOpacity(0.1),
                          foregroundColor: AppColors.textRed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Clear',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<String> dateButtonTitles = [
    // 'Yesterday',
    'Today',
    'Tomorrow',
    // 'This Week',
    // 'This Month',
  ];

  // Filters (no date): User, Client, Project Type, Expense Type
  Widget _buildAssignedStaffFilter(
      DashboardProvider dashBoardProvider, int activeTab) {
    return BlocBuilder<DropDownProvider, int>(
      builder: (context, _) {
final dropDownProvider = context.read<DropDownProvider>();
        bool isAdmin = userType == "1" || userType == "0";
        int dropdownValue;
        List<DropdownMenuItem<int>> dropdownItems;

        if (isAdmin) {
          dropdownItems = [
                DropdownMenuItem<int>(
                  value: 0,
                  child: Text(
                    'All Staff',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryBlue,
                    ),
                  ),
                ),
              ] +
              dropDownProvider.searchUserDetails
                  .map((user) => DropdownMenuItem<int>(
                        value: user.userDetailsId,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: Text(
                            user.userDetailsName ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondaryBlue,
                            ),
                          ),
                        ),
                      ))
                  .toList();
          dropdownValue = dashBoardProvider.selectedUser ?? 0;
        } else {
          dropdownItems = [
            DropdownMenuItem<int>(
              value: userId,
              child: Text(
                userName.isNotEmpty ? userName : 'Current User',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryBlue,
                ),
              ),
            ),
          ];
          dropdownValue = userId;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: dropdownItems.any((item) => item.value == dropdownValue)
                  ? dropdownValue
                  : 0,
              isDense: true,
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded,
                  size: 14, color: AppColors.secondaryBlue.withOpacity(0.5)),
              items: dropdownItems,
              selectedItemBuilder: (BuildContext context) {
                return dropdownItems.map<Widget>((DropdownMenuItem<int> item) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Icon(Icons.person_search_rounded,
                          size: 13, color: AppColors.secondaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: item.child,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.secondaryBlue,
              ),
              onChanged: isAdmin
                  ? (int? newValue) {
                      if (newValue != null) {
                        dashBoardProvider.setUserFilterStatus(newValue);
                        dashBoardProvider.loadDataForTab(activeTab, context);
                      }
                    }
                  : null,
            ),
          ),
        );
      },
    );
  }

  Widget filterWidget(
      {required DashboardProvider dashBoardProvider, required int activeTab}) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onClickTopButton(context, activeTab),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                      color: dashBoardProvider.fromDate != null ||
                              dashBoardProvider.toDate != null
                          ? AppColors.secondaryBlue.withOpacity(0.5)
                          : Colors.grey[200]!,
                      width: 1.2),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 14, color: Colors.black.withOpacity(0.5)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        dashBoardProvider.fromDate == null &&
                                dashBoardProvider.toDate == null
                            ? 'All Dates'
                            : '${dashBoardProvider.formattedFromDate} - ${dashBoardProvider.formattedToDate}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textBlack,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 16, color: Colors.black45),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildAssignedStaffFilter(dashBoardProvider, activeTab),
          ),
          if (dashBoardProvider.fromDate != null ||
              dashBoardProvider.toDate != null ||
              dashBoardProvider.selectedUser != 0) ...[
            const SizedBox(width: 6),
            IconButton(
              onPressed: () {
                dashBoardProvider.selectDateFilterOption(null);
                dashBoardProvider.selectedLeadCountKeyword = null;
                if (userType != "1") {
                  dashBoardProvider.setUserFilterStatus(userId);
                } else {
                  dashBoardProvider.setUserFilterStatus(0);
                }
                dashBoardProvider.loadDataForTab(activeTab, context);
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: Colors.redAccent.withOpacity(0.1),
                foregroundColor: Colors.redAccent,
                padding: EdgeInsets.zero,
                minimumSize: const Size(36, 36),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ]
        ],
      ),
    );
  }

  /*
  Widget _buildTaskReports(
      BuildContext context, DashboardProvider dashBoardProvider) {
    // Access DropDownProvider to map names to IDs for navigation
    final dropDownProvider = context.watch<DropDownProvider>();

    // Calculate Counts
    int pendingCount = 0;
    int currentCount = 0;

    for (var status in dashBoardProvider.taskAllocationSummaryDataStatus) {
      final name = status.taskStatusName.toLowerCase();
      if (name.contains('pending') || name.contains('not started')) {
        pendingCount += status.count;
      } else if (name.contains('in progress')) {
        currentCount += status.count;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // final isMobile = !AppStyles.isWebScreen(context); // This variable is no longer needed

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: DashboardTaskCountCard(
                    isLoading: dashBoardProvider.isDashBoardLoading,
                    title: 'Pending Tasks',
                    count: pendingCount,
                    baseColor: const Color(0xFFEAB308), // Yellow/Warning
                    onTap: () {
                      // Find ID for Pending/Not Started
                      int? pendingId;
                      try {
                        pendingId = dropDownProvider.leadStatuses.firstWhere(
                          (element) {
                            final name =
                                element.statusName?.toLowerCase() ?? '';
                            return name.contains('pending') ||
                                name.contains('not started');
                          },
                        ).statusId;
                      } catch (_) {}

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskPage(initialStatusFilter: pendingId),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(
                    width: 16), // Fixed spacing for both mobile and web
                Expanded(
                  child: DashboardTaskCountCard(
                    isLoading: dashBoardProvider.isDashBoardLoading,
                    title: 'Current Tasks',
                    count: currentCount,
                    baseColor: const Color(0xFF3B82F6), // Blue/Info
                    onTap: () {
                      // Find ID for In Progress
                      int? currentId;
                      try {
                        currentId = dropDownProvider.leadStatuses.firstWhere(
                          (element) {
                            final name =
                                element.statusName?.toLowerCase() ?? '';
                            return name.contains('in progress');
                          },
                        ).statusId;
                      } catch (_) {}

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TaskPage(initialStatusFilter: currentId),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  */
}
//

