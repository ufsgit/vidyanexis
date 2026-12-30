import 'package:vidyanexis/presentation/widgets/common/custom_filter_button.dart';
import 'package:flutter/material.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/customer_outstanding_report_provider.dart';
import 'package:vidyanexis/presentation/pages/reports/customer_outstanding_report_mobile.dart';
import 'package:vidyanexis/utils/csv_function.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidyanexis/presentation/pages/home/customer_details_page.dart';
import 'package:vidyanexis/presentation/widgets/reports/common_report_widgets.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/presentation/widgets/common/common_empty_state.dart';

class CustomerOutstandingReportPage extends StatefulWidget {
  static String route = '/customer_outstanding_report';
  const CustomerOutstandingReportPage({super.key});

  @override
  State<CustomerOutstandingReportPage> createState() =>
      _CustomerOutstandingReportPageState();
}

class _CustomerOutstandingReportPageState
    extends State<CustomerOutstandingReportPage> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNodeWeb = FocusNode();
  final FocusNode searchFocusNodeMobile = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<CustomerOutstandingReportProvider>();
      provider.getReport(context);
      context.read<DropDownProvider>()
          .getEnquirySource(context);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNodeWeb.dispose();
    searchFocusNodeMobile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppStyles.isWebScreen(context)) {
      return const CustomerOutstandingReportMobile();
    }

    final provider = context.watch<CustomerOutstandingReportProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header section
          Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () {
                          ScaffoldState? parent;
                          context.visitAncestorElements((element) {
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
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Customer Outstanding Report',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBlack,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 280,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFFCBD5E1), width: 1.0),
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
                        onTap: () {
                          Future.microtask(() {
                            if (searchController.text.isNotEmpty &&
                                searchController.selection.baseOffset == 0 &&
                                searchController.selection.extentOffset ==
                                    searchController.text.length) {
                              searchController.selection =
                                  TextSelection.collapsed(
                                      offset: searchController.text.length);
                            }
                          });
                        },
                        onSubmitted: (val) {
                          provider.setSearch(val.trim());
                          provider.getReport(context);
                        },
                        onChanged: (val) {
                          provider.setSearch(val.trim());
                        },
                        decoration: InputDecoration(
                          hintText: 'Search here....',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF94A3B8),
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          suffixIcon: GestureDetector(
                            onTap: () {
                              provider.setSearch(searchController.text.trim());
                              provider.getReport(context);
                            },
                            child: const Icon(Icons.search,
                                color: Color(0xFF64748B), size: 18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    CustomFilterButton(
                      onPressed: () => provider.toggleFilter(),
                      isFilter: provider.isFilter,
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        exportToExcel(
                          headers: [
                            'Customer Name',
                            'Enquiry Source',
                            'Phone no',
                            'Project Start Date',
                            'Expected Duration',
                            'Actual Duration',
                            'Difference',
                            'Project Cost',
                            'Received',
                            'Balance',
                          ],
                          data: provider.reportData.map((item) {
                            return {
                              'Customer Name': item.customerName,
                              'Enquiry Source': item.enquirySource,
                              'Phone no': item.phone,
                              'Project Start Date': item.projectStartDate ?? '',
                              'Expected Duration': item.expectedDuration,
                              'Actual Duration': item.actualDuration ?? '',
                              'Difference': item.difference ?? '',
                              'Project Cost': item.projectCost,
                              'Received': item.received,
                              'Balance': item.balance,
                            };
                          }).toList(),
                          fileName: 'Customer_Outstanding_Report',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      child: const Text('Export to Excel',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                if (provider.isFilter) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      CommonReportDateFilter(
                        fromDate: provider.fromDate?.toString(),
                        toDate: provider.toDate?.toString(),
                        formattedFromDate: provider.formattedFromDate,
                        formattedToDate: provider.formattedToDate,
                        onTap: () => _onClickDateRange(context),
                      ),
                      const SizedBox(width: 16),
                      _buildEnquirySourceDropdown(context, provider),
                      const Spacer(),
                      CommonReportResetButton(
                        onReset: () {
                          searchController.clear();
                          provider.resetFilters(context);
                        },
                        label: 'Clear All',
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Table section
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                child: SizedBox(
                  width: MediaQuery.of(context).size.width > 1200
                      ? MediaQuery.of(context).size.width
                      : 1200,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 24),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            _buildTableHeader('No.', flex: 1),
                            _buildTableHeader('Customer Name', flex: 3),
                            _buildTableHeader('Enquiry Source', flex: 2),
                            _buildTableHeader('Phone no', flex: 2),
                            _buildTableHeader('Start Date', flex: 2),
                            _buildTableHeader('Exp. Duration', flex: 2),
                            _buildTableHeader('Act. Duration', flex: 2),
                            _buildTableHeader('Difference', flex: 2),
                            _buildTableHeader('Project Cost', flex: 2),
                            _buildTableHeader('Received', flex: 2),
                            _buildTableHeader('Balance', flex: 2),
                          ],
                        ),
                      ),
                      // Table Body
                      Expanded(
                        child: provider.reportData.isEmpty
                            ? const CommonEmptyState(message: 'No data found')
                            : ListView.separated(
                                itemCount: provider.reportData.length,
                                separatorBuilder: (context, index) =>
                                    Divider(height: 1, color: Colors.grey[100]),
                                itemBuilder: (context, index) {
                                  final item = provider.reportData[index];
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 24),
                                    child: Row(
                                      children: [
                                        Expanded(
                                            flex: 1,
                                            child: Text('${index + 1}',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                          flex: 3,
                                          child: InkWell(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      CustomerDetailsScreen(
                                                    customerId: item.customerId
                                                        .toString(),
                                                    report: 'true',
                                                  ),
                                                ),
                                              );
                                            },
                                            focusColor: Colors.transparent,
                                            hoverColor: Colors.transparent,
                                            splashColor: Colors.transparent,
                                            highlightColor: Colors.transparent,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                CircleAvatar(
                                                  radius: 14,
                                                  backgroundColor: AppColors
                                                      .primaryBlue
                                                      .withOpacity(0.1),
                                                  child: Icon(Icons.person,
                                                      size: 16,
                                                      color: AppColors
                                                          .primaryBlue),
                                                ),
                                                const SizedBox(width: 10),
                                                Flexible(
                                                  child: Text(
                                                    item.customerName,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 13),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Icon(Icons.chevron_right,
                                                    size: 18,
                                                    color:
                                                        AppColors.primaryBlue),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                            flex: 2,
                                            child: Text(item.enquirySource,
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text(item.phone,
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text(item.projectStartDate ?? '-',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text('${item.expectedDuration}',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text(item.actualDuration?.toString() ?? '-',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text(item.difference?.toString() ?? '-',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text('₹${item.projectCost}',
                                                style: const TextStyle(
                                                    fontSize: 13))),
                                        Expanded(
                                            flex: 2,
                                            child: Text('₹${item.received}',
                                                style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.green))),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            '₹${item.balance}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.red,
                                                fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                      // Table Footer
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 24),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border:
                              Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(flex: 1, child: SizedBox()),
                            const Expanded(
                                flex: 3,
                                child: Text('TOTAL',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold))),
                            const Expanded(flex: 10, child: SizedBox()),
                            Expanded(
                                flex: 2,
                                child: Text('₹${provider.totalProjectCost}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold))),
                            Expanded(
                                flex: 2,
                                child: Text('₹${provider.totalReceived}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green))),
                            Expanded(
                                flex: 2,
                                child: Text('₹${provider.totalBalance}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red))),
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
    );
  }

  Widget _buildTableHeader(String title,
      {int? flex, double? width, bool center = false}) {
    final child = Text(
      title.toUpperCase(),
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey[600],
        letterSpacing: 0.5,
      ),
    );
    return flex != null
        ? Expanded(flex: flex, child: child)
        : SizedBox(
            width: width,
            child: center ? Center(child: child) : child,
          );
  }

  Widget _buildEnquirySourceDropdown(
      BuildContext context, CustomerOutstandingReportProvider provider) {
    return BlocBuilder<DropDownProvider, int>(
      builder: (context, _) {
final dropDownProvider = context.read<DropDownProvider>();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          height: 35,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: provider.selectedEnquirySourceId != null
                  ? AppColors.primaryBlue
                  : Colors.grey[300]!,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Source: ',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              DropdownButton<int>(
                value: provider.selectedEnquirySourceId,
                hint: const Text('All',
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                underline: const SizedBox(),
                items: [
                  const DropdownMenuItem<int>(
                    value: null,
                    child: Text('All',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                  ...dropDownProvider.enquiryData.map((source) {
                    return DropdownMenuItem<int>(
                      value: source.enquirySourceId,
                      child: Text(source.enquirySourceName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                    );
                  }),
                ],
                onChanged: (value) {
                  provider.setEnquirySource(value);
                  provider.getReport(context);
                },
                icon: const Icon(Icons.arrow_drop_down_outlined,
                    color: Colors.black45, size: 20),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterItem(BuildContext context, String label, String value,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.0),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Text('$label: ',
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
    );
  }

  void _onClickDateRange(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (contextx) => BlocBuilder<CustomerOutstandingReportProvider, int>(
        builder: (contextx, _) {
final provider = contextx.read<CustomerOutstandingReportProvider>();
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
                    Center(
                      child: Text(
                        'Choose Date',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List<Widget>.generate(_dateButtonTitles.length,
                          (index) {
                        final String title = _dateButtonTitles[index];
                        final bool isSelected =
                            provider.selectedDateFilterIndex == index;
                        return ChoiceChip(
                          onSelected: (selected) {
                            if (selected) {
                              provider.selectDateFilterOption(index);
                            } else {
                              provider.selectDateFilterOption(null);
                            }
                          },
                          selected: isSelected,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          label: Text(
                            title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF475569),
                            ),
                          ),
                          selectedColor: AppColors.primaryBlue,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : Colors.grey[300]!,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Pick a custom date',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () => provider.selectDate(contextx, true),
                            style: GoogleFonts.plusJakartaSans(fontSize: 13),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              hintText: provider.fromDate != null
                                  ? provider.formattedFromDate
                                  : 'From',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: Colors.grey[500],
                              ),
                              suffixIcon:
                                  const Icon(Icons.calendar_month, size: 18),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            onTap: () => provider.selectDate(contextx, false),
                            style: GoogleFonts.plusJakartaSans(fontSize: 13),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide:
                                    BorderSide(color: Colors.grey[300]!),
                              ),
                              hintText: provider.toDate != null
                                  ? provider.formattedToDate
                                  : 'To',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: Colors.grey[500],
                              ),
                              suffixIcon:
                                  const Icon(Icons.calendar_month, size: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(contextx);
                          provider.getReport(context);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: Text(
                          'Apply Filter',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(contextx);
                          provider.clearDateFilter(context);
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.textRed.withOpacity(0.08),
                          foregroundColor: AppColors.textRed,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: Text(
                          'Clear Filter',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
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

  final List<String> _dateButtonTitles = [
    'Yesterday',
    'Today',
    'Tomorrow',
    'This Week',
    'This Month',
    'Financial Year',
  ];
}
