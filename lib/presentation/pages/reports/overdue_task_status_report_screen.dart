import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/overdue_task_status_model.dart';
import 'package:vidyanexis/controller/overdue_task_status_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';
import 'package:vidyanexis/presentation/widgets/common/custom_filter_button.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/table_cell.dart';
import 'package:vidyanexis/presentation/widgets/reports/common_report_widgets.dart';
import 'package:vidyanexis/utils/csv_function.dart';

class OverdueTaskStatusReportScreen extends StatefulWidget {
  static const String route = '/overdueTaskStatusReport';
  final bool fromDashBoard;

  const OverdueTaskStatusReportScreen({super.key, this.fromDashBoard = false});

  @override
  State<OverdueTaskStatusReportScreen> createState() =>
      _OverdueTaskStatusReportScreenState();
}

class _OverdueTaskStatusReportScreenState
    extends State<OverdueTaskStatusReportScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNodeWeb = FocusNode();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final reportProvider =
          Provider.of<OverdueTaskStatusProvider>(context, listen: false);
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);

      dropDownProvider.getUserDetails(context);
      dropDownProvider.getTaskType(context);
      settingsProvider.searchDepartment('', context);

      reportProvider.fetchOverdueTasksStatus(context);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNodeWeb.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
      case 'done':
      case 'closed':
        return const Color(0xFF10B981);
      case 'pending':
      case 'in progress':
      case 'open':
        return const Color(0xFFF59E0B);
      case 'cancelled':
      case 'rejected':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF3B82F6);
    }
  }

  void _exportData(OverdueTaskStatusProvider provider) {
    final headers = [
      'S.No',
      'Task ID',
      'Task Master ID',
      'Customer ID',
      'Customer Name',
      'Task Type',
      'Status',
      'Assigned To',
      'Task Date',
      'Entry Date',
      'Duration (Days)',
      'Total Days',
      'Overdue Days',
      'Location',
      'Remark',
    ];

    final data = provider.filteredReports.asMap().entries.map((entry) {
      final index = entry.key + 1;
      final item = entry.value;
      return {
        'S.No': index,
        'Task ID': item.taskId?.toString() ?? '-',
        'Task Master ID': item.taskMasterId?.toString() ?? '-',
        'Customer ID': item.customerId?.toString() ?? '-',
        'Customer Name': item.customerName ?? '',
        'Task Type': item.taskTypeName ?? '',
        'Status': item.taskStatusName ?? '',
        'Assigned To': item.toUserName ?? '',
        'Task Date': item.taskDate ?? '',
        'Entry Date': item.entryDate ?? '',
        'Duration (Days)': item.duration?.toString() ?? '0',
        'Total Days': item.totalDays?.toString() ?? '0',
        'Overdue Days': item.overdueDays?.toString() ?? '0',
        'Location': item.location ?? '',
        'Remark': item.remark ?? '',
      };
    }).toList();

    exportToExcel(
      headers: headers,
      data: data,
      fileName: 'Overdue_Task_Status_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = Provider.of<OverdueTaskStatusProvider>(context);
    final dropDownProvider = Provider.of<DropDownProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final sideProvider = Provider.of<SidebarProvider>(context);
    final isWeb = AppStyles.isWebScreen(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: isWeb ? null : const SidebarDrawer(),
      appBar: isWeb
          ? null
          : CustomAppBar(
              title: 'Overdue Task Status',
              leadingWidget: (widget.fromDashBoard ||
                      sideProvider.reportPage != null ||
                      sideProvider.selectedName == 'Overdue Task Status Report')
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        if (widget.fromDashBoard) {
                          Navigator.pop(context);
                        } else {
                          sideProvider.closeReportPage(fallback: 'Leads');
                        }
                      },
                    )
                  : null,
              onSearchTap: () {
                sideProvider.startSearch();
              },
              onSearch: (query) {
                reportProvider.setSearchQuery(query);
              },
              onClearTap: () {
                searchController.clear();
                sideProvider.stopSearch();
                reportProvider.setSearchQuery('');
              },
              searchController: searchController,
              showExcel: true,
              onExcelTap: () => _exportData(reportProvider),
            ),
      body: isWeb
          ? _buildWebBody(
              context, reportProvider, dropDownProvider, settingsProvider)
          : _buildMobileBody(
              context, reportProvider, dropDownProvider, settingsProvider),
      bottomNavigationBar: _buildPaginationControls(context),
    );
  }

  Widget _buildWebBody(
    BuildContext context,
    OverdueTaskStatusProvider reportProvider,
    DropDownProvider dropDownProvider,
    SettingsProvider settingsProvider,
  ) {
    final reports = reportProvider.paginatedReports;

    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      trackVisibility: true,
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: _buildWebHeader(context, reportProvider),
          ),
          if (reportProvider.isFilter)
            SliverToBoxAdapter(
              child: _buildWebFilter(
                  context, reportProvider, dropDownProvider, settingsProvider),
            ),
          SliverToBoxAdapter(
            child: _buildSummaryCards(reportProvider),
          ),
          SliverToBoxAdapter(
            child: _buildTableHeader(),
          ),
          if (reportProvider.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (reports.isEmpty)
            const SliverFillRemaining(
              child: CommonEmptyState(
                  message: 'No overdue task status records found'),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = reports[index];
                  final globalIndex = (reportProvider.currentPage - 1) *
                          reportProvider.pageSize +
                      index;
                  return _buildTableRow(item, globalIndex);
                },
                childCount: reports.length,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWebHeader(
      BuildContext context, OverdueTaskStatusProvider reportProvider) {
    return Container(
      color: Colors.grey[50],
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Builder(
            builder: (ctx) {
              final sideProvider =
                  Provider.of<SidebarProvider>(ctx, listen: false);
              final canGoBack = widget.fromDashBoard ||
                  sideProvider.reportPage != null ||
                  sideProvider.selectedName == 'Overdue Task Status Report';

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canGoBack) ...[
                    IconButton(
                      tooltip: 'Back',
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 22,
                        color: Color(0xFF152D70),
                      ),
                      onPressed: () {
                        if (widget.fromDashBoard) {
                          Navigator.pop(ctx);
                        } else {
                          sideProvider.closeReportPage(fallback: 'Leads');
                        }
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                  IconButton(
                    tooltip: 'Menu',
                    onPressed: () {
                      ScaffoldState? parent;
                      ctx.visitAncestorElements((element) {
                        if (element is StatefulElement &&
                            element.state is ScaffoldState) {
                          ScaffoldState scaffold =
                              element.state as ScaffoldState;
                          if (scaffold.hasDrawer) {
                            parent = scaffold;
                            return false;
                          }
                        }
                        return true;
                      });
                      parent?.openDrawer();
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.sort,
                        size: 20,
                        color: AppColors.secondaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              );
            },
          ),
          Text(
            'Overdue Task Status Report',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              color: const Color(0xFF152D70),
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Container(
            width: 280,
            height: 38,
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
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNodeWeb,
              textAlignVertical: TextAlignVertical.center,
              onChanged: (val) {
                reportProvider.setSearchQuery(val);
              },
              decoration: InputDecoration(
                hintText: 'Search customer, task, user...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF94A3B8),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                suffixIcon: const Icon(Icons.search,
                    color: Color(0xFF64748B), size: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => reportProvider.fetchOverdueTasksStatus(context),
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF152D70)),
          ),
          const SizedBox(width: 8),
          CustomFilterButton(
            onPressed: () {
              reportProvider.toggleFilter();
            },
            isFilter: reportProvider.isFilter,
          ),
          const SizedBox(width: 16),
          CommonReportExportButton(
            onPressed: () => _exportData(reportProvider),
            label: 'Export',
          ),
        ],
      ),
    );
  }

  Widget _buildWebFilter(
    BuildContext context,
    OverdueTaskStatusProvider reportProvider,
    DropDownProvider dropDownProvider,
    SettingsProvider settingsProvider,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<int>(
              value: reportProvider.selectedTaskTypeId ?? 0,
              decoration: InputDecoration(
                labelText: 'Task Type',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              items: [
                const DropdownMenuItem<int>(value: 0, child: Text('All')),
                ...dropDownProvider.taskType.map(
                  (t) => DropdownMenuItem<int>(
                    value: t.taskTypeId,
                    child: Text(
                      t.taskTypeName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (val) => reportProvider.setTaskTypeId(val, context),
            ),
          ),
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<int>(
              value: reportProvider.selectedToUserId ?? 0,
              decoration: InputDecoration(
                labelText: 'Assigned To',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              items: [
                const DropdownMenuItem<int>(value: 0, child: Text('All')),
                ...dropDownProvider.searchUserDetails.map(
                  (u) => DropdownMenuItem<int>(
                    value: u.userDetailsId,
                    child: Text(
                      u.userDetailsName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (val) => reportProvider.setToUserId(val, context),
            ),
          ),
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<int>(
              value: reportProvider.selectedDepartmentId ?? 0,
              decoration: InputDecoration(
                labelText: 'Department',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              items: [
                const DropdownMenuItem<int>(value: 0, child: Text('All')),
                ...settingsProvider.departmentModel.map(
                  (d) => DropdownMenuItem<int>(
                    value: d.departmentId,
                    child: Text(
                      d.departmentName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (val) => reportProvider.setDepartmentId(val, context),
            ),
          ),
          CommonReportResetButton(
            onReset: () {
              searchController.clear();
              reportProvider.resetFilters(context);
            },
            label: 'Reset',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(OverdueTaskStatusProvider reportProvider) {
    final all = reportProvider.filteredReports;
    final totalTasks = all.length;
    final criticalOverdue =
        all.where((t) => (t.overdueDays ?? 0) >= 7).length;
    final moderateOverdue = all
        .where((t) => (t.overdueDays ?? 0) > 0 && (t.overdueDays ?? 0) < 7)
        .length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          _buildSummaryChip(
            title: 'Total Overdue Tasks',
            count: totalTasks.toString(),
            color: const Color(0xFFEF4444),
            icon: Icons.warning_amber_rounded,
          ),
          _buildSummaryChip(
            title: 'Critical (>= 7 Days)',
            count: criticalOverdue.toString(),
            color: const Color(0xFFB91C1C),
            icon: Icons.error_outline_rounded,
          ),
          _buildSummaryChip(
            title: 'Recent Overdue (< 7 Days)',
            count: moderateOverdue.toString(),
            color: const Color(0xFFF59E0B),
            icon: Icons.timelapse_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryChip({
    required String title,
    required String count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                count,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFEFF3F8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      child: Row(
        children: [
          _headerCell('S.No', flex: 1),
          _headerCell('Task ID', flex: 1),
          _headerCell('Customer', flex: 2),
          _headerCell('Task Type', flex: 2),
          _headerCell('Status', flex: 2),
          _headerCell('Assigned To', flex: 2),
          _headerCell('Task Date', flex: 2),
          _headerCell('Duration / Total', flex: 2),
          _headerCell('Overdue', flex: 1),
          _headerCell('Remark', flex: 2),
        ],
      ),
    );
  }

  Widget _headerCell(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildTableRow(OverdueTaskStatusModel item, int index) {
    final statusColor = _statusColor(item.taskStatusName);
    final overdueDays = item.overdueDays ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : const Color(0xFFF8FAFC),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
          left: BorderSide(color: Color(0xFFE2E8F0)),
          right: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Row(
        children: [
          TableWidget(
            flex: 1,
            padding: const EdgeInsets.only(right: 8),
            title: '${index + 1}',
          ),
          TableWidget(
            flex: 1,
            padding: const EdgeInsets.only(right: 8),
            title: item.taskId?.toString() ?? '-',
          ),
          TableWidget(
            flex: 2,
            padding: const EdgeInsets.only(right: 8),
            title: (item.customerName?.isNotEmpty == true)
                ? item.customerName!
                : '-',
          ),
          TableWidget(
            flex: 2,
            padding: const EdgeInsets.only(right: 8),
            title: (item.taskTypeName?.isNotEmpty == true)
                ? item.taskTypeName!
                : '-',
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (item.taskStatusName?.isNotEmpty == true)
                      ? item.taskStatusName!
                      : '-',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ),
          ),
          TableWidget(
            flex: 2,
            padding: const EdgeInsets.only(right: 8),
            title:
                (item.toUserName?.isNotEmpty == true) ? item.toUserName! : '-',
          ),
          TableWidget(
            flex: 2,
            padding: const EdgeInsets.only(right: 8),
            title: (item.taskDate?.isNotEmpty == true) ? item.taskDate! : '-',
          ),
          TableWidget(
            flex: 2,
            padding: const EdgeInsets.only(right: 8),
            title: '${item.duration ?? 0}d / ${item.totalDays ?? 0}d',
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${overdueDays}d',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ),
          ),
          TableWidget(
            flex: 2,
            padding: EdgeInsets.zero,
            title: (item.remark?.isNotEmpty == true) ? item.remark! : '-',
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(
    BuildContext context,
    OverdueTaskStatusProvider reportProvider,
    DropDownProvider dropDownProvider,
    SettingsProvider settingsProvider,
  ) {
    final reports = reportProvider.paginatedReports;

    if (reportProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (reports.isEmpty) {
      return const CommonEmptyState(
          message: 'No overdue task status records found');
    }

    return RefreshIndicator(
      onRefresh: () => reportProvider.fetchOverdueTasksStatus(context),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          return _buildMobileCard(reports[index]);
        },
      ),
    );
  }

  Widget _buildMobileCard(OverdueTaskStatusModel item) {
    final statusColor = _statusColor(item.taskStatusName);
    final overdueDays = item.overdueDays ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (item.customerName?.isNotEmpty == true)
                      ? item.customerName!
                      : 'Customer #${item.customerId ?? '-'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (item.taskStatusName?.isNotEmpty == true)
                      ? item.taskStatusName!
                      : 'Pending',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${item.taskTypeName ?? '-'} (Task #${item.taskId ?? '-'})',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'Assigned: ${item.toUserName ?? '-'}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                'Task Date: ${item.taskDate ?? '-'}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                'Duration: ${item.duration ?? 0}d / Total: ${item.totalDays ?? 0}d',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          if (item.remark != null && item.remark!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Remark: ${item.remark}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: const Color(0xFF475569),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 12,
                      color: Color(0xFFEF4444),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$overdueDays days overdue',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls(BuildContext context) {
    final reportProvider = Provider.of<OverdueTaskStatusProvider>(context);

    if (reportProvider.totalCount == 0) return const SizedBox.shrink();

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 16),
            onPressed: reportProvider.hasPreviousPage
                ? () => reportProvider.fetchPreviousPage()
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            'Showing ${reportProvider.startLimit} – ${reportProvider.endLimit} of ${reportProvider.totalCount}',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: reportProvider.hasNextPage
                ? () => reportProvider.fetchNextPage()
                : null,
          ),
        ],
      ),
    );
  }
}

