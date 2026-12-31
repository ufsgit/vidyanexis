import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/lead_summary_report_provider.dart';
import 'package:vidyanexis/controller/models/lead_summary_report_model.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/presentation/widgets/reports/common_report_widgets.dart';
import 'package:vidyanexis/utils/csv_function.dart';

class LeadSummaryReportPage extends StatefulWidget {
  const LeadSummaryReportPage({super.key});

  @override
  State<LeadSummaryReportPage> createState() => _LeadSummaryReportPageState();
}

class _LeadSummaryReportPageState extends State<LeadSummaryReportPage> {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final ScrollController horizontalScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeadSummaryReportProvider>().getLeadSummaryReport(context);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    scrollController.dispose();
    horizontalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeadSummaryReportProvider>();
    final bool isWeb = AppStyles.isWebScreen(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      drawer: isWeb ? null : const SidebarDrawer(),
      appBar: isWeb
          ? null
          : CustomAppBar(
              title: 'Lead Summary Report',
              onSearch: (query) => provider.setSearch(query),
              onClearTap: () {
                searchController.clear();
                provider.setSearch('');
              },
              searchController: searchController,
              showExcel: true,
              onExcelTap: () => _exportData(provider),
            ),
      body: isWeb ? _buildWebBody(provider) : _buildMobileBody(provider),
    );
  }

  Widget _buildWebBody(LeadSummaryReportProvider provider) {
    return Scrollbar(
      controller: scrollController,
      thumbVisibility: true,
      trackVisibility: true,
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWebTopBar(provider),
            const SizedBox(height: 16),
            _buildWebFiltersCard(provider),
            const SizedBox(height: 16),
            _buildReportTableCard(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildWebTopBar(LeadSummaryReportProvider provider) {
    return Row(
      children: [
        Builder(
          builder: (context) => IconButton(
            onPressed: () {
              ScaffoldState? parent;
              context.visitAncestorElements((element) {
                if (element is StatefulElement &&
                    element.state is ScaffoldState) {
                  final scaffold = element.state as ScaffoldState;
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
                color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.sort,
                size: 20,
                color: AppColors.secondaryBlue,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text(
          'Lead Summary Report',
          style: TextStyle(
            fontSize: 24,
            color: Color(0xFF152D70),
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Row(
          children: [
            const Icon(Icons.home_outlined, size: 16, color: Color(0xFF64748B)),
            const SizedBox(width: 6),
            Text(
              'Reports',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.chevron_right,
                  size: 16, color: Color(0xFF94A3B8)),
            ),
            Text(
              'Lead Summary Report',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        CommonReportExportButton(
          onPressed: () => _exportData(provider),
          label: 'Export',
        ),
      ],
    );
  }

  Widget _buildWebFiltersCard(LeadSummaryReportProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => provider.toggleFilterExpanded(),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt,
                      size: 18, color: Color(0xFF1D4ED8)),
                  const SizedBox(width: 8),
                  Text(
                    'Filters',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    provider.isFilterExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
          if (provider.isFilterExpanded) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildDatePickerField(
                    label: 'From Date',
                    value: provider.formattedFromDate,
                    onTap: () => provider.selectFromDate(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: _buildDatePickerField(
                    label: 'To Date',
                    value: provider.formattedToDate,
                    onTap: () => provider.selectToDate(context),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Search Employee',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: TextField(
                          controller: searchController,
                          textAlignVertical: TextAlignVertical.center,
                          onChanged: (value) => provider.setSearch(value),
                          decoration: InputDecoration(
                            hintText: 'Filter by employee name...',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: const Color(0xFF94A3B8),
                            ),
                            prefixIcon: const Icon(Icons.search,
                                size: 18, color: Color(0xFF64748B)),
                            suffixIcon: searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close,
                                        size: 16, color: Color(0xFF64748B)),
                                    onPressed: () {
                                      searchController.clear();
                                      provider.setSearch('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => provider.getLeadSummaryReport(context),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      'View Report',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D5DE5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CommonReportResetButton(
                  onReset: () {
                    searchController.clear();
                    provider.resetFilters(context);
                  },
                  label: 'Reset',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDatePickerField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: Color(0xFF64748B)),
                const SizedBox(width: 10),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportTableCard(LeadSummaryReportProvider provider) {
    final rows = provider.filteredRows;
    final statusCols = provider.statusColumns;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Text(
                  'Employee Lead Breakdown',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const Spacer(),
                Text(
                  '${rows.length} employees',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: CommonEmptyState(message: 'No lead summary records found'),
            )
          else
            Scrollbar(
              controller: horizontalScrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: horizontalScrollController,
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTableHeader(statusCols),
                    ...List.generate(
                      rows.length,
                      (index) =>
                          _buildTableRow(rows[index], index, statusCols),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static const List<(Color bg, Color fg)> _palette = [
    (Color(0xFFFCE7F3), Color(0xFFBE185D)), // Pink
    (Color(0xFFF3E8FF), Color(0xFF7E22CE)), // Purple
    (Color(0xFFE0E7FF), Color(0xFF4338CA)), // Indigo
    (Color(0xFFE0F2FE), Color(0xFF0369A1)), // Sky Blue
    (Color(0xFFDCFCE7), Color(0xFF15803D)), // Emerald
    (Color(0xFFFEF3C7), Color(0xFFB45309)), // Amber
    (Color(0xFFFFE4E6), Color(0xFFBE123C)), // Rose
    (Color(0xFFCCFBF1), Color(0xFF0F766E)), // Teal
  ];

  (Color bg, Color fg) _colorForIndex(int index) =>
      _palette[index % _palette.length];

  String _initials(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return '?';
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return cleaned.length >= 2
        ? cleaned.substring(0, 2).toUpperCase()
        : cleaned.toUpperCase();
  }

  Widget _buildTableHeader(List<String> statusCols) {
    final headerStyle = GoogleFonts.plusJakartaSans(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: const Color(0xFF64748B),
    );
    return Container(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(width: 48, child: Text('SL', style: headerStyle)),
          SizedBox(
            width: 200,
            child: Text('EMPLOYEE NAME', style: headerStyle),
          ),
          for (final col in statusCols)
            SizedBox(
              width: 125,
              child: Text(
                col.toUpperCase(),
                style: headerStyle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          SizedBox(
            width: 115,
            child: Text(
              'TOTAL LEADS',
              style: headerStyle.copyWith(color: const Color(0xFFDC2626)),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(
    LeadSummaryRow row,
    int index,
    List<String> statusCols,
  ) {
    final rowBg = index % 2 == 0 ? Colors.white : const Color(0xFFFAFBFD);
    final avatarColor = _colorForIndex(index);

    return Container(
      decoration: BoxDecoration(
        color: rowBg,
        border: const Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              '${index + 1}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          SizedBox(
            width: 200,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: avatarColor.$1,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _initials(row.employeeName),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: avatarColor.$2,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    row.employeeName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1D4ED8),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          for (int colIdx = 0; colIdx < statusCols.length; colIdx++)
            Builder(
              builder: (_) {
                final count = row.statusCounts[statusCols[colIdx]] ?? 0;
                final colColor = _colorForIndex(colIdx);
                return SizedBox(
                  width: 125,
                  child: Center(
                    child: count > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: colColor.$1,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '$count',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colColor.$2,
                              ),
                            ),
                          )
                        : Text(
                            '0',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFFCBD5E1),
                            ),
                          ),
                  ),
                );
              },
            ),
          SizedBox(
            width: 115,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${row.totalLeads}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(LeadSummaryReportProvider provider) {
    final rows = provider.filteredRows;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildDatePickerField(
                        label: 'From Date',
                        value: provider.formattedFromDate,
                        onTap: () => provider.selectFromDate(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildDatePickerField(
                        label: 'To Date',
                        value: provider.formattedToDate,
                        onTap: () => provider.selectToDate(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () => provider.getLeadSummaryReport(context),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      'Apply Filters',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D5DE5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : rows.isEmpty
                  ? const CommonEmptyState(
                      message: 'No lead summary records found')
                  : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => _buildMobileCard(
                      rows[index], index, provider.statusColumns),
                ),
        ),
      ],
    );
  }

  Widget _buildMobileCard(
    LeadSummaryRow row,
    int index,
    List<String> statusCols,
  ) {
    final activeStatuses = statusCols
        .where((col) => (row.statusCounts[col] ?? 0) > 0)
        .toList();
    final avatarColor = _colorForIndex(index);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: avatarColor.$1,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _initials(row.employeeName),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: avatarColor.$2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  row.employeeName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1D4ED8),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Total: ${row.totalLeads}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (activeStatuses.isEmpty)
            Text(
              'No leads in selected period',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: const Color(0xFF94A3B8),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: activeStatuses.map((col) {
                final count = row.statusCounts[col] ?? 0;
                final colColor = _colorForIndex(statusCols.indexOf(col));
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: colColor.$1,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$col: $count',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colColor.$2,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  void _exportData(LeadSummaryReportProvider provider) {
    final statusCols = provider.statusColumns;
    exportToExcel(
      headers: [
        'Employee Name',
        ...statusCols,
        'Total Leads',
      ],
      data: provider.filteredRows.map((row) {
        final map = <String, dynamic>{
          'Employee Name': row.employeeName,
        };
        for (final col in statusCols) {
          map[col] = row.statusCounts[col] ?? 0;
        }
        map['Total Leads'] = row.totalLeads;
        return map;
      }).toList(),
      fileName: 'Lead_Summary_Report',
    );
  }
}
