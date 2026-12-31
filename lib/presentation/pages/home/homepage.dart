import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/login_controller.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/socket_io.dart';
import 'package:vidyanexis/presentation/pages/home/notifications_page.dart';
import 'package:vidyanexis/presentation/widgets/notification_overlay.dart';
import 'package:vidyanexis/presentation/pages/reports/followup_reports.dart';
import 'package:vidyanexis/presentation/pages/reports/followup_amount_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/solar_lead_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_status_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_stage_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_page_report.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_creation_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/deleted_lead_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/quotation_report.dart';
import 'package:vidyanexis/presentation/pages/home/process_flow_page.dart';
import 'package:vidyanexis/presentation/pages/reports/out_of_warrenty_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/attendance_report.dart';
import 'package:vidyanexis/presentation/pages/reports/ta_report_screen.dart';
import 'package:vidyanexis/presentation/pages/travel_allowance/travel_allowance_page.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_check_in_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/target_page_report.dart';
import 'package:vidyanexis/presentation/pages/reports/work_completion_report_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/models/side_bar_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/presentation/pages/home/task_page.dart';
import 'package:vidyanexis/presentation/pages/reports/enquiry_source_summary_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/source_category_summary_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/employee_sales_customer_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/employee_summary_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/employee_lead_summary_report_screen.dart';
import 'package:vidyanexis/presentation/pages/inventory/inventory_page.dart';
import 'package:vidyanexis/presentation/pages/inventory/expense_management.dart';
import 'package:vidyanexis/presentation/pages/reports/expense_report_screen.dart';
import 'package:vidyanexis/presentation/pages/home/customer_details_page.dart';
import 'package:vidyanexis/presentation/pages/home/customer_page.dart';
import 'package:vidyanexis/presentation/pages/home/dashboard_page.dart';
import 'package:vidyanexis/presentation/pages/home/lead_page.dart';
import 'package:vidyanexis/presentation/pages/reports/amc_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/conversion_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/invoice_reports_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/service_page_report.dart';
import 'package:vidyanexis/presentation/pages/reports/stock_return_report.dart';
import 'package:vidyanexis/presentation/pages/reports/task_page_report.dart';
import 'package:vidyanexis/presentation/pages/reports/task_aging_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/task_deadline_report_screen.dart';
import 'package:vidyanexis/controller/overdue_task_status_provider.dart';
import 'package:vidyanexis/presentation/pages/reports/overdue_task_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/overdue_task_status_report_screen.dart';
import 'package:vidyanexis/presentation/widgets/home/overdue_task_status_reminder_dialog.dart';
import 'package:vidyanexis/presentation/pages/reports/balance_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/ledger_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_summary_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/payment_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/receipt_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/time_track_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/upcoming_payment_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/upcoming_warrenty_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/work_summary_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/stock_report.dart';
import 'package:vidyanexis/presentation/pages/reports/solar_lead_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/total_outstanding_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/outstanding_report_page.dart';
import 'package:vidyanexis/presentation/pages/settings/settings_page.dart';
import 'package:vidyanexis/presentation/pages/agency_payment/agency_payment_page.dart';
import 'package:vidyanexis/presentation/pages/advance/advance_page.dart';
import 'package:vidyanexis/presentation/pages/reports/task_summary_report_screen.dart';
import 'package:vidyanexis/presentation/widgets/home/side_bar_widget.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_status_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/lead_stage_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/commission_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/sub_contract_report_page.dart';
import 'package:vidyanexis/presentation/pages/reports/customer_outstanding_report_page.dart';
import 'package:vidyanexis/presentation/pages/customer/lead_search_page.dart';
import 'package:vidyanexis/presentation/pages/reports/stock_use_report.dart';
import 'package:vidyanexis/presentation/pages/reports/sales_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/sales_report_screen_phone.dart';
import 'package:vidyanexis/presentation/pages/reports/customer_task_month_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/accounts_summary_page_report.dart';
import 'package:vidyanexis/presentation/pages/reports/duplicate_entry_attempts_report_screen.dart';
import 'package:vidyanexis/presentation/pages/reports/project_duration_report_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:vidyanexis/presentation/pages/login/login_page.dart';

class HomePage extends StatefulWidget {
  static String route = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Cached username – loaded once in initState to avoid async I/O on every rebuild.
  String _cachedUserName = '';

  PackageInfo? packageInfo;
  String logo = '';

  bool _isFirstBuild = true;

  final Map<int, int> departmentMenuPermissionMap = {
    6: 236, // Accounts
    7: 237, // Accounts Manager
    3: 238, // Admin
    8: 239, // Creative Head
    5: 240, // Documentation
    1: 241, // HR
    2: 242, // Marketing
    4: 243, // Operation
  };

  @override
  void initState() {
    super.initState();
    final homeInitStart = DateTime.now().millisecondsSinceEpoch;
    print('[PERF-BOOT] HomePage created');
    initDevicePlugin();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      MicrotecSocket.initSocket();
      context.read<NotificationProvider>()
          .fetchOverdueTaskCount(context: context);

      final preferences = await SharedPreferences.getInstance();
      if (!mounted) return;

      // Cache username once so build() never needs to read SharedPreferences again.
      final loadedName = preferences.getString('userName') ?? 'Admin';
      if (mounted && _cachedUserName != loadedName) {
        setState(() => _cachedUserName = loadedName);
      }

      String userId = preferences.getString('userId') ?? "0";
      final settingsProvider =
          context.read<SettingsProvider>();
      await Future.wait([
        settingsProvider.getMenuPermissionData(userId, context),
        settingsProvider.getCompanyDetails(),
      ]);
      if (mounted) {
        final sideProvider =
            context.read<SidebarProvider>();
        if (!sideProvider.hasUserNavigated) {
          sideProvider.initLandingPage(
            jbDefault: settingsProvider.jbDefault,
            hasDashboard:
                settingsProvider.menuIsViewMap[12].toString() == '1',
            hasLead: settingsProvider.menuIsViewMap[3].toString() == '1',
          );
        }
      }
      if (settingsProvider.departmentMenu == 1) {
        settingsProvider.searchDepartment('', context);
      }
      if (mounted &&
          (settingsProvider.menuIsViewMap[251] ?? 0).toString() == '1') {
        final overdueStatusProvider =
            context.read<OverdueTaskStatusProvider>();
        final count = await overdueStatusProvider.fetchOverdueTaskStatusCount();
        if (mounted && count > 0) {
          OverdueTaskStatusReminderDialog.show(
            context,
            count: count,
            message: overdueStatusProvider.reminderMessage,
            onViewReport: () {
              final sideProvider =
                  context.read<SidebarProvider>();
              sideProvider.updateSelectedName('Overdue Task Status Report');
              sideProvider.setReportPage(const OverdueTaskStatusReportScreen());
            },
          );
        }
      }
      print(
          '[PERF-BOOT] HomePage postFrameCallback complete: ${DateTime.now().millisecondsSinceEpoch - homeInitStart} ms');
    });
  }

  Future<void> initDevicePlugin() async {
    await PackageInfo.fromPlatform().then((value) {
      packageInfo = value;
      setState(() {});
    });
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Logout'),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final loginController =
                    context.read<LoginController>();
                final dropDownProvider =
                    context.read<DropDownProvider>();
                final router = GoRouter.of(context);

                Navigator.of(ctx).pop();

                // Clean up socket and user cache on logout
                MicrotecSocket.disconnect();
                dropDownProvider.clearUserCache();

                SharedPreferences prefs = await SharedPreferences.getInstance();

                // Backup attendance state
                String? userId = prefs.getString('userId');
                bool? isCheckedIn;
                String? checkInDate;
                String? checkInTime;
                int? attendanceId;

                if (userId != null) {
                  isCheckedIn = prefs.getBool('is_checked_in_$userId');
                  checkInDate = prefs.getString('check_in_date_$userId');
                  checkInTime = prefs.getString('check_in_time_$userId');
                  attendanceId = prefs.getInt('attendance_id_$userId');
                  await loginController.logout(
                      userId: int.tryParse(userId) ?? 0);
                }

                // Backup branding state
                String? cachedLogo = prefs.getString('cached_company_logo');
                String? cachedTitle = prefs.getString('cached_company_title');
                String? baseUrl = prefs.getString('company_base_url');
                int? cachedJbDefault = prefs.getInt('cached_jb_default');

                await prefs.clear();
                HttpRequest.clearCachedToken();
                SettingsProvider().clearSessionCaches();

                // Restore attendance state
                if (userId != null) {
                  if (isCheckedIn != null) {
                    await prefs.setBool('is_checked_in_$userId', isCheckedIn);
                  }
                  if (checkInDate != null) {
                    await prefs.setString('check_in_date_$userId', checkInDate);
                  }
                  if (checkInTime != null) {
                    await prefs.setString('check_in_time_$userId', checkInTime);
                  }
                  if (attendanceId != null) {
                    await prefs.setInt('attendance_id_$userId', attendanceId);
                  }
                }

                // Restore branding state
                if (cachedLogo != null) {
                  await prefs.setString('cached_company_logo', cachedLogo);
                }
                if (cachedTitle != null) {
                  await prefs.setString('cached_company_title', cachedTitle);
                }
                if (baseUrl != null) {
                  await prefs.setString('company_base_url', baseUrl);
                }
                if (cachedJbDefault != null) {
                  await prefs.setInt('cached_jb_default', cachedJbDefault);
                }

                if (context.mounted) {
                  final sideProvider =
                      context.read<SidebarProvider>();
                  sideProvider.initLandingPage(
                    jbDefault: cachedJbDefault ?? 0,
                    force: true,
                  );
                  router.go(LoginPage.route);
                }
              },
              child: const Text(
                'Confirm',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFirstBuild) {
      print('[PERF-BOOT] HomePage first build');
      _isFirstBuild = false;
    }
    final sideProvider = context.watch<SidebarProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final settingsProvider = context.watch<SettingsProvider>();
    String logo = settingsProvider.displayLogo;

    final bool showDashboardFirst = settingsProvider.jbDefault == 1;

    final dashboardOption = (settingsProvider.menuIsViewMap[12].toString() == '1')
        ? SidebarOption(
            title: 'Dashboard',
            iconPath: 'assets/images/dashboard_icon.svg',
            baseContent: const DashBoardPage(),
          )
        : null;

    final leadsOption = (settingsProvider.menuIsViewMap[3].toString() == '1')
        ? SidebarOption(
            title: 'Leads',
            iconPath: 'assets/images/Leads.svg',
            baseContent: const LeadPage(),
          )
        : null;

    final List<SidebarOption> sidebarOptions = [
      if (showDashboardFirst && dashboardOption != null) dashboardOption,
      if (leadsOption != null) leadsOption,
      if (!showDashboardFirst && dashboardOption != null) dashboardOption,
      if (settingsProvider.menuIsViewMap[4].toString() == '1')
        SidebarOption(
            title: 'Customers',
            iconPath: 'assets/images/user-group-03.svg',
            baseContent: const CustomerPage(),
            overlayContent: sideProvider.replaceCustomer
                ? null
                : CustomerDetailsScreen(
                    customerId: sideProvider.customerId,
                    report: 'false',
                  )),
      if (settingsProvider.menuIsViewMap[120].toString() == '1')
        SidebarOption(
          title: 'Lead Search',
          iconPath: 'assets/images/Leads.svg',
          baseContent: const LeadSearchPage(),
        ),
      if (settingsProvider.menuIsViewMap[35].toString() == '1')
        SidebarOption(
          title: 'Task',
          iconPath: 'assets/images/task.svg',
          baseContent: const TaskPage(),
        ),

      // Show departments below Task when departmentMenu is enabled
      if (settingsProvider.departmentMenu == 1) ...[
        ...settingsProvider.departmentModel.where((department) {
          final menuId = departmentMenuPermissionMap[department.departmentId];

          return menuId != null &&
              settingsProvider.menuIsViewMap[menuId].toString() == '1';
        }).map(
          (department) => SidebarOption(
            title: department.departmentName ?? '',
            iconPath: 'assets/images/task.svg',
            baseContent: TaskPage(
              key: ValueKey(
                'department_task_${department.departmentId}',
              ),
              initialDepartmentFilter: department.departmentId,
            ),
          ),
        ),
      ],

      if (settingsProvider.menuIsViewMap[29].toString() == '1')
        SidebarOption(
          title: 'Inventory',
          iconPath: 'assets/images/inventory.svg',
          baseContent: const InventoryPage(),
        ),
      // if (settingsProvider.menuIsViewMap[40].toString() == '1')
      // SidebarOption(
      //   title: 'Forms',
      //   iconPath: 'assets/images/Reports.svg',
      //   baseContent: const Center(child: FormBuilderPage()),
      // ),
      // SidebarOption(
      //   title: 'Workers',
      //   iconPath: 'assets/images/Workers.svg',
      //   content: const Center(
      //     child: Text(
      //       'Workers',
      //       style: TextStyle(fontSize: 24),
      //     ),
      //   ),
      // ),
      // SidebarOption(
      //   title: 'Chats',
      //   iconPath: 'assets/images/comment-01.svg',
      //   content: const Center(
      //     child: Text(
      //       'Chats Content',
      //       style: TextStyle(fontSize: 24),
      //     ),
      //   ),
      // ),
      if (settingsProvider.menuIsViewMap[2].toString() == '1')
        SidebarOption(
            title: 'Settings',
            iconPath: 'assets/images/settings-02.svg',
            baseContent: const SettingsPage()),
      if ((settingsProvider.menuIsViewMap[245] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Agency payment',
          iconPath: 'assets/images/banknotes.svg',
          baseContent: const AgencyPaymentPage(),
        ),
      if (settingsProvider.menuIsViewMap[268].toString() == '1')
        SidebarOption(
          title: 'Advance',
          iconPath: 'assets/images/banknotes.svg',
          baseContent: const AdvancePage(),
        ),
      if (settingsProvider.menuIsViewMap[36].toString() == '1')
        SidebarOption(
          title: 'Process Flow',
          iconPath: 'assets/images/flow.svg',
          baseContent: const ProcessFlowPage(),
        ),
      if ((settingsProvider.menuIsViewMap[48] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Expense Management',
          iconPath: 'assets/images/inventory.svg',
          baseContent: const ExpenseManagement(),
        ),
      // Expense Report - linking to the same permission as Expense Management for now
      if ((settingsProvider.menuIsViewMap[48] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Expense Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: ExpenseReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[7].toString() == '1')
        SidebarOption(
          title: 'Task Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TaskPageReport()),
        ),
      if (settingsProvider.menuIsViewMap[89].toString() == '1')
        SidebarOption(
          title: 'Task Summary Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TaskSummaryReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[182].toString() == '1')
        SidebarOption(
          title: 'Task Aging Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TaskAgingReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[208].toString() == '1')
        SidebarOption(
          title: 'Task Deadline Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TaskDeadlineReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[7].toString() == '1' ||
          (settingsProvider.menuIsViewMap[246] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Overdue Task',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: OverdueTaskReportScreen()),
        ),
      if ((settingsProvider.menuIsViewMap[251] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Overdue Task Status Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: OverdueTaskStatusReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[123].toString() == '1')
        SidebarOption(
          title: 'Task Calendar',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: CustomerTaskMonthReportScreen()),
        ),

      if (settingsProvider.menuIsViewMap[8].toString() == '1')
        SidebarOption(
          title: 'Complaint Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: ServicePageReport()),
        ),

      if (settingsProvider.menuIsViewMap[9].toString() == '1')
        SidebarOption(
          title: 'Periodic Service Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: AmcReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[112].toString() == '1')
        SidebarOption(
          title: 'Out Of Warranty Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: OutOfWarrentyReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[117].toString() == '1')
        SidebarOption(
          title: 'Upcoming Warranty Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: UpcomingWarrentyReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[10].toString() == '1')
        SidebarOption(
          title: 'Conversion Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: ConversionReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[11].toString() == '1')
        SidebarOption(
          title: 'Invoice Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: InvoiceReportsScreen()),
        ),
      if (settingsProvider.menuIsViewMap[25].toString() == '1')
        SidebarOption(
          title: 'Work Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: WorkSummaryScreen()),
        ),
      if (settingsProvider.menuIsViewMap[80].toString() == '1')
        SidebarOption(
          title: 'Stock Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: StockReport()),
        ),
      if (settingsProvider.menuIsViewMap[121].toString() == '1')
        SidebarOption(
          title: 'Check list Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: StockUseReport()),
        ),
      if (settingsProvider.menuIsViewMap[122].toString() == '1')
        SidebarOption(
          title: 'Stock Return Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: StockReturnReport()),
        ),

      if (settingsProvider.menuIsViewMap[24].toString() == '1')
        SidebarOption(
          title: 'Time Track Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TimeTrackReportPage()),
        ),

      if (settingsProvider.menuIsViewMap[119].toString() == '1')
        SidebarOption(
          title: 'Enquiry Source Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: EnquirySourceSummaryReportScreen()),
        ),
      if ((settingsProvider.menuIsViewMap[218] ?? 0).toString() == '1')
        SidebarOption(
          title: 'Source category Summary',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: SourceCategorySummaryReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[119].toString() == '1' ||
          settingsProvider.menuIsViewMap[89].toString() == '1')
        SidebarOption(
          title: 'Employee Summary Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: EmployeeSummaryReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[195].toString() == '1')
        SidebarOption(
          title: 'Employee Lead Summary Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: EmployeeLeadSummaryReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[273].toString() == '1')
        SidebarOption(
          title: 'Lead Summary Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LeadSummaryReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[119].toString() == '1' ||
          settingsProvider.menuIsViewMap[89].toString() == '1')
        SidebarOption(
          title: 'Employee Sales Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: EmployeeSalesCustomerReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[26].toString() == '1')
        SidebarOption(
          title: 'Attendance Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: AttendanceReport()),
        ),
      if (settingsProvider.hasTravelAllowancePermission)
        SidebarOption(
          title: 'Travel Allowance',
          iconPath: 'assets/images/inventory.svg',
          baseContent: const TravelAllowancePage(),
        ),
      if (settingsProvider.menuIsViewMap[26].toString() == '1' ||
          (settingsProvider.menuIsViewMap[201] ?? 0).toString() == '1')
        SidebarOption(
          title: 'TA Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const TAReportScreen(),
        ),
      if (settingsProvider.menuIsViewMap[96].toString() == '1')
        SidebarOption(
          title: 'Check-in Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const LeadCheckInReportScreen(),
        ),
      if (settingsProvider.menuIsViewMap[115].toString() == '1')
        SidebarOption(
          title: 'Followup Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: FollowupReports()),
        ),
      if (settingsProvider.menuIsViewMap[153].toString() == '1')
        SidebarOption(
          title: 'Followup Amount Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: FollowupAmountReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[118].toString() == '1')
        SidebarOption(
          title: 'Quotation Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: QuotationReport()),
        ),
      if (settingsProvider.menuIsViewMap[56].toString() == '1')
        SidebarOption(
          title: 'Lead Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LeadPageReport()),
        ),
      if (settingsProvider.menuIsViewMap[56].toString() == '1' ||
          settingsProvider.menuIsViewMap[168].toString() == '1')
        SidebarOption(
          title: 'Deleted Lead Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: DeletedLeadReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[163].toString() == '1')
        SidebarOption(
          title: 'Work Completion Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: WorkCompletionReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[113].toString() == '1')
        SidebarOption(
          title: 'Commission Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: CommissionReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[114].toString() == '1')
        SidebarOption(
          title: 'Sub Contract Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: SubContractReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[97].toString() == '1')
        SidebarOption(
          title: 'Solar Lead Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: SolarLeadReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[98].toString() == '1')
        SidebarOption(
          title: 'Sales Pipeline',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LeadStatusReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[56].toString() == '1')
        SidebarOption(
          title: 'Lead Creation Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LeadCreationReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[181].toString() == '1')
        SidebarOption(
          title: 'Stage Report',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LeadStageReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[99].toString() == '1')
        SidebarOption(
          title: 'Balance Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: BalanceReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[270].toString() == '1')
        SidebarOption(
          title: 'Ledger Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: LedgerReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[72].toString() == '1')
        SidebarOption(
          title: 'Payment Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: PaymentReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[88].toString() == '1')
        SidebarOption(
          title: 'Receipt Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: ReceiptReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[73].toString() == '1')
        SidebarOption(
          title: 'Upcoming Payment Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: UpcomingPaymentReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[74].toString() == '1')
        SidebarOption(
          title: 'Total Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TotalOutstandingReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[75].toString() == '1')
        SidebarOption(
          title: 'Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: OutstandingReportPage()),
        ),
      if (settingsProvider.menuIsViewMap[152].toString() == '1')
        SidebarOption(
          title: 'Customer Outstanding Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: CustomerOutstandingReportPage()),
        ),
      // SidebarOption(
      //   title: 'Feedback Reports',
      //   iconPath: 'assets/images/Reports.svg',
      //   baseContent: const Center(child: FeedbackReportScreen()),
      // ),
      // if (settingsProvider.menuIsViewMap[40].toString() == '1')
      //   SidebarOption(
      //     title: 'Employee Location Reports',
      //     iconPath: 'assets/images/location.svg',
      //     baseContent: const Center(child: EmployeeLocationReportScreen()),
      //   ),
      if (settingsProvider.menuIsViewMap[144].toString() == '1')
        SidebarOption(
          title: 'Sales Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: AppStyles.isWebScreen(context)
              ? const Center(child: SalesReportScreen())
              : const SalesReportScreenPhone(),
        ),
      if (settingsProvider.menuIsViewMap[172].toString() == '1')
        SidebarOption(
          title: 'Target Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: TargetPageReport()),
        ),
      if (settingsProvider.menuIsViewMap[172].toString() == '1')
        SidebarOption(
          title: 'Accounts Summary Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: AccountsSummaryPageReport()),
        ),
      if (settingsProvider.menuIsViewMap[186].toString() == '1')
        SidebarOption(
          title: 'Duplicate Entry Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent:
              const Center(child: DuplicateEntryAttemptsReportScreen()),
        ),
      if (settingsProvider.menuIsViewMap[183].toString() == '1')
        SidebarOption(
          title: 'Project Duration Reports',
          iconPath: 'assets/images/Reports.svg',
          baseContent: const Center(child: ProjectDurationReportScreen()),
        ),
    ];

    bool hideMainAppBar =
        (sideProvider.selectedName == 'Leads' && !sideProvider.replaceLead) ||
            (sideProvider.selectedName == 'Customers' &&
                !sideProvider.replaceCustomer) ||
            sideProvider.selectedName == 'Inventory' ||
            sideProvider.selectedName == 'Process Flow' ||
            sideProvider.selectedName == 'Expense Management' ||
            sideProvider.selectedName == 'Travel Allowance' ||
            sideProvider.selectedName == 'Settings' ||
            (AppStyles.isWebScreen(context) &&
                (sideProvider.selectedName.contains('Report') ||
                    sideProvider.selectedName.contains('Summary') ||
                    sideProvider.selectedName == 'Sales Pipeline' ||
                    sideProvider.selectedName == 'Task Calendar' ||
                    sideProvider.selectedName == 'Source category Summary' ||
                    sideProvider.selectedName == 'Overdue Task' ||
                    sideProvider.selectedName == 'Overdue Tasks'));
    return Scaffold(
      appBar: hideMainAppBar
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              leadingWidth: 56,
              leading: Builder(
                builder: (context) => IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.sort,
                      size: 20,
                      color: AppColors.textBlue800,
                    ),
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              title: [
                if (settingsProvider.menuIsViewMap[3].toString() == '1')
                  'Leads',
                if (settingsProvider.menuIsViewMap[12].toString() == '1') ...[
                  'Dashboard',
                  'DashBoard',
                ],
                if (settingsProvider.menuIsViewMap[4].toString() == '1')
                  'Customers',
                if (settingsProvider.menuIsViewMap[120].toString() == '1')
                  'Lead Search',
                if (settingsProvider.menuIsViewMap[35].toString() == '1')
                  'Task',
                if ((settingsProvider.menuIsViewMap[245] ?? 0).toString() == '1')
                  'Agency payment',
              ].contains(sideProvider.selectedName)
                  ? Text(
                      sideProvider.selectedName == 'Task'
                          ? 'Tasks'
                          : (sideProvider.selectedName == 'DashBoard' ||
                                  sideProvider.selectedName == 'Dashboard')
                              ? 'Dashboard'
                              : sideProvider.selectedName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        color: const Color(0xFF1E293B),
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
              actions: [
                // Cached username – no async I/O per rebuild.
                Builder(
                  builder: (context) {
                    final userName = _cachedUserName;
                    if (userName.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6.0, horizontal: 4.0),
                      child: PopupMenuButton<String>(
                        offset: const Offset(0, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 8,
                        color: Colors.white,
                        onSelected: (value) {
                          if (value == 'logout') {
                            _showLogoutDialog(context);
                          }
                        },
                        itemBuilder: (context) => [
                          // Logout option only

                          PopupMenuItem<String>(
                            value: 'logout',
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF3B30)
                                        .withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.logout_rounded,
                                      color: Color(0xFFFF3B30), size: 16),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Logout',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: const Color(0xFFFF3B30),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0052FF)
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF0052FF)
                                  .withValues(alpha: 0.25),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: const Color(0xFF0052FF),
                                child: Text(
                                  userName.isNotEmpty
                                      ? userName[0].toUpperCase()
                                      : 'U',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userName,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF0052FF),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: const Color(0xFF0052FF)
                                    .withValues(alpha: 0.8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<NotificationProvider, int>(
                  builder: (context, _) {
final notificationProvider = context.read<NotificationProvider>();
                    final count = notificationProvider.totalCount;

                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 28,
                          ),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(
                              builder: (context) {
                                return const NotificationsPage();
                              },
                            ));
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              child: Text(
                                count > 99 ? '99+' : count.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),

      // drawer: screenWidth < _breakpoint
      //     ?
      drawer: Drawer(
        child: CustomSidebar(
          userName: _cachedUserName,
          options: sidebarOptions,
          isDrawer: true,
          logo: logo,
          width: screenWidth * 0.85,
          appVersion: (null != packageInfo
              ? "${packageInfo!.version}.${packageInfo!.buildNumber}"
              : "0.0"),
        ),
      ),
      body: Row(
        children: [
          // if (screenWidth >= _breakpoint)
          //   FutureBuilder<String>(
          //     future: getUserName(),
          //     builder: (context, snapshot) {
          //       if (snapshot.hasError) {
          //         return const Text('Error loading username');
          //       } else {
          //         final userName = snapshot.data ?? '';
          //         return CustomSidebar(
          //           onPressed: () {
          //             // leadsProvider.getSearchLeads(context);
          //             // leadsProvider.saveLead(context);
          //           },
          //           options: sidebarOptions,
          //           width: 200,
          //           isDrawer: false,
          //           userName: userName,
          //         );
          //       }
          //     },
          //   ),
          Expanded(
            child: BlocBuilder<SidebarProvider, int>(
              builder: (context, _) {
final provider = context.read<SidebarProvider>();
                Widget baseContent = sidebarOptions.isNotEmpty
                    ? sidebarOptions.first.baseContent
                    : const SizedBox.shrink();

                Widget? overlayContent;

                final bool isReportSelected = provider.selectedName ==
                        'Overdue Task' ||
                    provider.selectedName.toLowerCase().contains('report') ||
                    provider.selectedName.toLowerCase().contains('summary') ||
                    provider.selectedName == 'Sales Pipeline' ||
                    provider.selectedName == 'Task Calendar' ||
                    provider.selectedName == 'Source category Summary';

                if (provider.reportPage != null && isReportSelected) {
                  baseContent = provider.reportPage!;
                } else if (sidebarOptions.isNotEmpty) {
                  if (provider.reportPage != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      provider.setReportPage(null);
                    });
                  }
                  // Find the selected page only if the user has permission for it.
                  final matchingOptions = sidebarOptions
                      .where((option) => option.title == provider.selectedName)
                      .toList();

                  // If the selected page is unavailable, use the first permitted page.
                  final selectedOption = matchingOptions.isNotEmpty
                      ? matchingOptions.first
                      : sidebarOptions.first;

                  baseContent = selectedOption.baseContent;

                  if (selectedOption.title == 'Leads' &&
                      !provider.replaceLead) {
                    overlayContent = CustomerDetailsScreen(
                      customerId: provider.customerId,
                      report: 'false',
                    );
                  } else if (selectedOption.title == 'Customers' &&
                      !provider.replaceCustomer) {
                    overlayContent = CustomerDetailsScreen(
                      customerId: provider.customerId,
                      report: 'false',
                    );
                  }
                }

                return Container(
                  color: Colors.grey.shade50,
                  child: Stack(
                    children: [
                      baseContent,
                      if (overlayContent != null)
                        Positioned.fill(
                          child: Material(
                            color: Colors.black54,
                            child: overlayContent!,
                          ),
                        ),
                      const NotificationOverlay(),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
