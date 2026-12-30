import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/ledger_report_provider.dart';
import 'package:vidyanexis/controller/models/ledger_report_model.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/presentation/widgets/reports/common_report_widgets.dart';
import 'package:vidyanexis/utils/csv_function.dart';

class LedgerReportPage extends StatefulWidget {
  const LedgerReportPage({super.key});

  @override
  State<LedgerReportPage> createState() => _LedgerReportPageState();
}

class _LedgerReportPageState extends State<LedgerReportPage> {
  final TextEditingController customerController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final NumberFormat _currencyFormat = NumberFormat('#,##0.##', 'en_IN');
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LedgerReportProvider>();
      provider.fetchCustomerSuggestions('');
      if (provider.search.isNotEmpty) {
        customerController.text = provider.search;
      }
      provider.getLedgerReport(context);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    customerController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) => _currencyFormat.format(value);

  String _formatCurrency(double value) => '₹ ${_currencyFormat.format(value)}';

  String _displayDate(LedgerReportModel item, LedgerReportProvider provider) {
    if (item.date.isNotEmpty) return item.date;
    if (item.isOpeningBalance) return '(Before ${provider.formattedFromDate})';
    if (item.isClosingBalance) return provider.formattedToDate;
    return '';
  }

  void _openCustomerPickerDialog(LedgerReportProvider provider) {
    final searchBoxController =
        TextEditingController(text: customerController.text);
    provider.fetchCustomerSuggestions(searchBoxController.text);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final suggestions =
                context.watch<LedgerReportProvider>().customerSuggestions;
            final isLoading =
                context.watch<LedgerReportProvider>().isLoadingCustomers;

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              title: Text(
                'Select Customer',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              content: SizedBox(
                width: 380,
                height: 360,
                child: Column(
                  children: [
                    TextField(
                      controller: searchBoxController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search customer name...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        suffixIcon: searchBoxController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  searchBoxController.clear();
                                  setDialogState(() {});
                                  provider.fetchCustomerSuggestions('');
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      ),
                      onChanged: (value) {
                        setDialogState(() {});
                        _debounce?.cancel();
                        _debounce = Timer(const Duration(milliseconds: 300), () {
                          provider.fetchCustomerSuggestions(value);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : suggestions.isEmpty
                              ? Center(
                                  child: Text(
                                    'No customers found',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  itemCount: suggestions.length,
                                  separatorBuilder: (_, __) => const Divider(
                                    height: 1,
                                    color: Color(0xFFF1F5F9),
                                  ),
                                  itemBuilder: (context, index) {
                                    final name = suggestions[index];
                                    final isSelected =
                                        name == provider.search;
                                    return ListTile(
                                      dense: true,
                                      selected: isSelected,
                                      selectedTileColor:
                                          const Color(0xFFEFF6FF),
                                      title: Text(
                                        name,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: const Color(0xFF1E293B),
                                        ),
                                      ),
                                      trailing: isSelected
                                          ? const Icon(Icons.check,
                                              size: 18,
                                              color: Color(0xFF1D5DE5))
                                          : null,
                                      onTap: () {
                                        customerController.text = name;
                                        provider.setSearch(name);
                                        Navigator.of(dialogContext).pop();
                                        provider.getLedgerReport(this.context);
                                      },
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (provider.search.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      customerController.clear();
                      provider.setSearch('');
                      Navigator.of(dialogContext).pop();
                      provider.getLedgerReport(this.context);
                    },
                    child: const Text('Clear'),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerReportProvider>();
    final bool isWeb = AppStyles.isWebScreen(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      drawer: isWeb ? null : const SidebarDrawer(),
      appBar: isWeb
          ? null
          : CustomAppBar(
              title: 'Ledger Report',
              showSearch: false,
              onSearch: (_) {},
              searchController: customerController,
              showExcel: true,
              onExcelTap: () => _exportData(provider),
            ),
      body: isWeb ? _buildWebBody(provider) : _buildMobileBody(provider),
    );
  }

  Widget _buildWebBody(LedgerReportProvider provider) {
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
            _buildBalanceSummaryBanner(provider),
            const SizedBox(height: 16),
            _buildLedgerDetailsCard(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildWebTopBar(LedgerReportProvider provider) {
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
          'Ledger Report',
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
              'Ledger Report',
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

  Widget _buildWebFiltersCard(LedgerReportProvider provider) {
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
                  child: _buildCustomerPickerField(provider),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      provider.setSearch(customerController.text);
                      provider.getLedgerReport(context);
                    },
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
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomerPickerField(LedgerReportProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Name',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => _openCustomerPickerDialog(provider),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: provider.search.isNotEmpty
                    ? AppColors.primaryBlue
                    : const Color(0xFFCBD5E1),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: Color(0xFF64748B)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    provider.search.isNotEmpty
                        ? provider.search
                        : 'Select Customer...',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: provider.search.isNotEmpty
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: provider.search.isNotEmpty
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                if (provider.search.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      customerController.clear();
                      provider.setSearch('');
                      provider.getLedgerReport(context);
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child:
                          Icon(Icons.close, size: 16, color: Color(0xFF64748B)),
                    ),
                  ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    size: 20, color: Color(0xFF64748B)),
              ],
            ),
          ),
        ),
      ],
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
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: Color(0xFFEF4444)),
              ),
            ],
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

  Widget _buildBalanceSummaryBanner(LedgerReportProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF3FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD6E4FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFF1D5DE5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.info_outline, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Balance Summary',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
               
              ],
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: _buildSummaryMetric(
              value: _formatCurrency(provider.summaryBalance),
              label: 'Balance',
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: _buildSummaryMetric(
              value: _formatCurrency(provider.summaryTotalDr),
              label: 'Total Dr',
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: _buildSummaryMetric(
              value: _formatCurrency(provider.summaryTotalCr),
              label: 'Total Cr',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryDivider() {
    return Container(
      width: 1,
      height: 38,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: const Color(0xFFCBD5E1),
    );
  }

  Widget _buildSummaryMetric({required String value, required String label}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: const Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLedgerDetailsCard(LedgerReportProvider provider) {
    final rows = provider.transactionAndBalanceRows;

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
                  'Ledger Details',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                if (provider.search.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      provider.search,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1D5DE5),
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  '${rows.length} records',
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
          if (provider.ledgerList.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: CommonEmptyState(
                message: provider.apiMessage.isNotEmpty
                    ? provider.apiMessage
                    : 'No ledger records found',
              ),
            )
          else ...[
            _buildTableHeader(),
            ...List.generate(
              rows.length,
              (i) => _buildTableRow(rows[i], i + 1, provider),
            ),
            if (provider.totalRow != null)
              _buildTotalFooterRow(provider.totalRow!),
          ],
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    final headerStyle = GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF334155),
    );
    return Container(
      color: const Color(0xFFF1F5F9),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text('#', style: headerStyle)),
          Expanded(flex: 4, child: Text('Particular', style: headerStyle)),
          Expanded(flex: 2, child: Text('Date', style: headerStyle)),
          Expanded(
            flex: 2,
            child: Text('Dr (₹)', style: headerStyle, textAlign: TextAlign.right),
          ),
          Expanded(
            flex: 2,
            child: Text('Cr (₹)', style: headerStyle, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(
    LedgerReportModel item,
    int rowNumber,
    LedgerReportProvider provider,
  ) {
    final bool isBold = item.isOpeningBalance || item.isClosingBalance;
    final rowStyle = GoogleFonts.plusJakartaSans(
      fontSize: 13,
      fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
      color: const Color(0xFF1E293B),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              '$rowNumber',
              style: rowStyle.copyWith(color: const Color(0xFF64748B)),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(item.particular, style: rowStyle),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _displayDate(item, provider),
              style: rowStyle.copyWith(color: const Color(0xFF475569)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatNumber(item.dr),
              style: rowStyle,
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatNumber(item.cr),
              style: rowStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalFooterRow(LedgerReportModel totalRow) {
    final totalStyle = GoogleFonts.plusJakartaSans(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: const Color(0xFF0F172A),
    );
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFDCE8FF),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          const SizedBox(width: 56),
          Expanded(flex: 4, child: Text(totalRow.particular, style: totalStyle)),
          const Expanded(flex: 2, child: SizedBox()),
          Expanded(
            flex: 2,
            child: Text(
              _formatCurrency(totalRow.dr),
              style: totalStyle,
              textAlign: TextAlign.right,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatCurrency(totalRow.cr),
              style: totalStyle,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(LedgerReportProvider provider) {
    final opening = provider.openingBalanceRow;
    final closing = provider.closingBalanceRow;
    final transactions = provider.transactionRows;
    final double closingAmount = closing != null
        ? (closing.dr > 0 ? closing.dr : closing.cr)
        : provider.summaryBalance;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Filters Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person,
                        size: 16, color: Color(0xFF1D5DE5)),
                    const SizedBox(width: 6),
                    Text(
                      'Customer Name',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => _openCustomerPickerDialog(provider),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            size: 18, color: Color(0xFF64748B)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            provider.search.isNotEmpty
                                ? provider.search
                                : 'Search Customer...',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: provider.search.isNotEmpty
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: provider.search.isNotEmpty
                                  ? const Color(0xFF0F172A)
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                        if (provider.search.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              customerController.clear();
                              provider.setSearch('');
                              provider.getLedgerReport(context);
                            },
                            child: const Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: Icon(Icons.close,
                                  size: 18, color: Color(0xFF64748B)),
                            ),
                          ),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 20, color: Color(0xFF64748B)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildMobileDateField(
                        label: 'From Date',
                        value: provider.formattedFromDate,
                        onTap: () => provider.selectFromDate(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMobileDateField(
                        label: 'To Date',
                        value: provider.formattedToDate,
                        onTap: () => provider.selectToDate(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () => provider.getLedgerReport(context),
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
          const SizedBox(height: 12),

          // 2. Three Colored KPI Cards
          Row(
            children: [
              Expanded(
                child: _buildMobileKpiTile(
                  bgColor: const Color(0xFFEEF4FF),
                  icon: Icons.account_balance_wallet_rounded,
                  iconColor: const Color(0xFF1D5DE5),
                  value: _formatCurrency(provider.summaryBalance),
                  valueColor: const Color(0xFF153E90),
                  label: 'Balance',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMobileKpiTile(
                  bgColor: const Color(0xFFFFF1EE),
                  icon: Icons.arrow_downward_rounded,
                  iconColor: const Color(0xFFEA580C),
                  value: _formatCurrency(provider.summaryTotalDr),
                  valueColor: const Color(0xFFB91C1C),
                  label: 'Total Dr',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMobileKpiTile(
                  bgColor: const Color(0xFFECFDF3),
                  icon: Icons.arrow_upward_rounded,
                  iconColor: const Color(0xFF16A34A),
                  value: _formatCurrency(provider.summaryTotalCr),
                  valueColor: const Color(0xFF15803D),
                  label: 'Total Cr',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3. Ledger Summary Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D5DE5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.article_outlined,
                          size: 16, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ledger Summary',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Opening Balance',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            opening?.date.isNotEmpty == true
                                ? opening!.date
                                : 'Before ${provider.formattedFromDate}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildMobileSummaryLine(
                        'Debit',
                        _formatCurrency(opening?.dr ?? 0),
                        const Color(0xFF475569),
                        const Color(0xFF0F172A),
                      ),
                      const SizedBox(height: 4),
                      _buildMobileSummaryLine(
                        'Credit',
                        _formatCurrency(opening?.cr ?? 0),
                        const Color(0xFF475569),
                        const Color(0xFF0F172A),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Period Transactions',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF153E90),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildMobileSummaryLine(
                        'Total Debit',
                        _formatCurrency(provider.summaryTotalDr),
                        const Color(0xFFEA580C),
                        const Color(0xFFEA580C),
                      ),
                      const SizedBox(height: 4),
                      _buildMobileSummaryLine(
                        'Total Credit',
                        _formatCurrency(provider.summaryTotalCr),
                        const Color(0xFF16A34A),
                        const Color(0xFF16A34A),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD6E4FF)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.balance_rounded,
                                  size: 18, color: Color(0xFF1D5DE5)),
                              const SizedBox(width: 6),
                              Text(
                                'Closing Balance',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D5DE5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Final',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '₹ ${NumberFormat('#,##0.00', 'en_IN').format(closingAmount)}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF153E90),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'As of ${closing?.date.isNotEmpty == true ? closing!.date : provider.formattedToDate}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: const Color(0xFFCBD5E1),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                _buildMobileSummaryLine(
                                  'Debit',
                                  _formatCurrency(closing?.dr ?? 0),
                                  const Color(0xFF475569),
                                  const Color(0xFF0F172A),
                                ),
                                const SizedBox(height: 4),
                                _buildMobileSummaryLine(
                                  'Credit',
                                  _formatCurrency(closing?.cr ?? 0),
                                  const Color(0xFF475569),
                                  const Color(0xFF0F172A),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Transactions Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.format_list_bulleted_rounded,
                            size: 18, color: Color(0xFF1D5DE5)),
                        const SizedBox(width: 8),
                        Text(
                          'Transactions',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EFFD),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${transactions.length} Entries',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1D5DE5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.receipt_long_outlined,
                              size: 28, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No transactions found',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                provider.apiMessage.isNotEmpty
                                    ? provider.apiMessage
                                    : 'Transactions will appear here when available.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: transactions.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 14,
                      color: Color(0xFFF1F5F9),
                    ),
                    itemBuilder: (context, index) =>
                        _buildMobileCard(transactions[index], provider),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDateField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 14, color: Color(0xFF1D5DE5)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 15, color: Color(0xFF64748B)),
                const SizedBox(width: 8),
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

  Widget _buildMobileKpiTile({
    required Color bgColor,
    required IconData icon,
    required Color iconColor,
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileSummaryLine(
    String label,
    String value,
    Color labelColor,
    Color valueColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCard(
    LedgerReportModel item,
    LedgerReportProvider provider,
  ) {
    final bool isTotal = item.isTotalRow;
    final bool isClosing = item.isClosingBalance;
    final bool isSummary = item.isSummaryRow;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isTotal
            ? const Color(0xFFDCE8FF)
            : isClosing
                ? const Color(0xFFEFF6FF)
                : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isClosing ? AppColors.primaryBlue : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.particular,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: isSummary ? FontWeight.w700 : FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              Text(
                _displayDate(item, provider),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dr: ${_formatCurrency(item.dr)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: item.dr > 0
                      ? AppColors.textRed
                      : const Color(0xFF64748B),
                ),
              ),
              Text(
                'Cr: ${_formatCurrency(item.cr)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: item.cr > 0
                      ? AppColors.darkGreen
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _exportData(LedgerReportProvider provider) {
    exportToExcel(
      headers: [
        'Particular',
        'Date',
        'Dr (₹)',
        'Cr (₹)',
      ],
      data: provider.ledgerList.map((item) {
        return {
          'Particular': item.particular,
          'Date': _displayDate(item, provider),
          'Dr (₹)': item.dr.toStringAsFixed(2),
          'Cr (₹)': item.cr.toStringAsFixed(2),
        };
      }).toList(),
      fileName: 'Ledger_Report',
    );
  }
}
