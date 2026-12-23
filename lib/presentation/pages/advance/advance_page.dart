import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/advance_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/advance_model.dart';
import 'package:vidyanexis/presentation/widgets/advance/add_advance_dialog.dart';
import 'package:vidyanexis/presentation/widgets/home/side_drawer_mobile.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_app_bar_mobile.dart';
import 'package:vidyanexis/utils/csv_function.dart';

class AdvancePage extends StatefulWidget {
  const AdvancePage({super.key});

  @override
  State<AdvancePage> createState() => _AdvancePageState();
}

class _AdvancePageState extends State<AdvancePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdvanceProvider>(context, listen: false);
      provider.getAdvances(context);

      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);
      if (dropDownProvider.staffData.isEmpty) {
        dropDownProvider.getUserDetails(context);
      }
    });
  }

  void _showAddDialog(BuildContext context, {AdvanceModel? editModel}) {
    showDialog(
      context: context,
      builder: (_) => AddAdvanceDialog(editModel: editModel),
    );
  }

  void _confirmDelete(BuildContext context, AdvanceModel item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Delete Advance',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this advance entry for ${item.userName}?',
          style: GoogleFonts.plusJakartaSans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AdvanceProvider>(context, listen: false)
                  .deleteAdvance(context, item.advanceId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdvanceProvider>(context);
    final dropDownProvider = Provider.of<DropDownProvider>(context);
    final isWeb = AppStyles.isWebScreen(context);
    final items = provider.filteredList;
    final users = dropDownProvider.staffData
        .where((u) => u.workingStatus == '1')
        .toList();

    return Scaffold(
      drawer: isWeb ? null : const SidebarDrawer(),
      appBar: !isWeb
          ? CustomAppBar(
              title: 'Advance',
              showSearch: false,
              showFilterIcon: false,
              showSort: false,
              onSearch: (_) {},
            )
          : null,
      backgroundColor: AppColors.scaffoldColor,
      body: Column(
        children: [
          // ── App Bar (web) ────────────────────────────────────────────────────
          if (isWeb) _buildWebHeader(context, provider, users),

          // ── Filter bar ──────────────────────────────────────────────────────
          _buildFilterBar(context, provider, users, isWeb),

          // ── List ─────────────────────────────────────────────────────────────
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? _buildEmptyState()
                    : isWeb
                        ? _buildWebTable(context, items)
                        : _buildMobileList(context, items),
          ),
        ],
      ),

      // ── Mobile FAB ───────────────────────────────────────────────────────────
      floatingActionButton: !isWeb
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              backgroundColor: AppColors.secondaryBlue,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Add Advance',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
            )
          : null,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Web top header
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildWebHeader(
      BuildContext context, AdvanceProvider provider, users) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Text(
            'Advance Management',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          
          // ── Export button ───────────────────────────────────────────────────
          Container(
            height: 42, // matches ElevatedButton height better
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                final allAdvances = provider
                    .filteredList; // or provider.list if you want everything

                if (allAdvances.isNotEmpty) {
                  exportToExcel(
                    headers: [
                      'User Name',
                      'Date',
                      'Description',
                      'Amount',
                    ],
                    data: allAdvances.map((item) {
                      return {
                        'User Name': item.userName,
                        'Date': _formatDate(item.date),
                        'Description': item.description,
                        'Amount': '₹${_formatAmount(item.amount)}',
                      };
                    }).toList(),
                    fileName: 'Advance_Report',
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No data found to export')),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.file_download_outlined,
                      size: 18,
                      color: Color(0xFF0EA5E9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Export',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => _showAddDialog(context),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              'Add Advance',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Filter bar: search + user dropdown
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildFilterBar(
      BuildContext context, AdvanceProvider provider, users, bool isWeb) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: isWeb ? 24 : 16, vertical: 12),
      child: Row(
        children: [
          // Search box
          Expanded(
            child: TextField(
              controller: provider.searchController,
              onChanged: provider.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by user or description…',
                hintStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: Colors.grey[400]),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 18, color: Colors.grey),
                suffixIcon: provider.searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          provider.searchController.clear();
                          provider.onSearchChanged('');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // User filter dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: provider.filterUserId,
                hint: Text(
                  'All Users',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13),
                ),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: Colors.black87),
                items: [
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(
                      'All Users',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    ),
                  ),
                  ...users.map<DropdownMenuItem<int?>>((u) {
                    return DropdownMenuItem<int?>(
                      value: u.userDetailsId,
                      child: Text(
                        u.userDetailsName,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                ],
                onChanged: (val) => provider.setFilterUser(val),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Web table
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildWebTable(BuildContext context, List<AdvanceModel> items) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2.5),
              1: FlexColumnWidth(1.8),
              2: FlexColumnWidth(3),
              3: FlexColumnWidth(1.5),
              4: FixedColumnWidth(100),
            },
            children: [
              // Header
              TableRow(
                decoration: BoxDecoration(color: Colors.grey[100]),
                children: [
                  _tableHeader('User Name'),
                  _tableHeader('Date'),
                  _tableHeader('Description'),
                  _tableHeader('Amount'),
                  _tableHeader('Actions'),
                ],
              ),
              // Rows
              ...items.map((item) => _buildTableRow(context, item)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tableHeader(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      ),
    );
  }

  TableRow _buildTableRow(BuildContext context, AdvanceModel item) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
      ),
      children: [
        _tableCell(item.userName),
        _tableCell(_formatDate(item.date)),
        _tableCell(item.description),
        _tableCell('₹${_formatAmount(item.amount)}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _actionIconBtn(
                icon: Icons.edit_rounded,
                color: AppColors.secondaryBlue,
                tooltip: 'Edit',
                onTap: () => _showAddDialog(context, editModel: item),
              ),
              const SizedBox(width: 4),
              _actionIconBtn(
                icon: Icons.delete_outline_rounded,
                color: Colors.red,
                tooltip: 'Delete',
                onTap: () => _confirmDelete(context, item),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tableCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.black87),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _actionIconBtn({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Mobile card list
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildMobileList(BuildContext context, List<AdvanceModel> items) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildMobileCard(context, item);
      },
    );
  }

  Widget _buildMobileCard(BuildContext context, AdvanceModel item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor:
                      AppColors.secondaryBlue.withValues(alpha: 0.1),
                  child: Text(
                    item.userName.isNotEmpty
                        ? item.userName[0].toUpperCase()
                        : '?',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.secondaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.userName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                _actionIconBtn(
                  icon: Icons.edit_rounded,
                  color: AppColors.secondaryBlue,
                  tooltip: 'Edit',
                  onTap: () => _showAddDialog(context, editModel: item),
                ),
                _actionIconBtn(
                  icon: Icons.delete_outline_rounded,
                  color: Colors.red,
                  tooltip: 'Delete',
                  onTap: () => _confirmDelete(context, item),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow(Icons.calendar_today_rounded, _formatDate(item.date)),
            const SizedBox(height: 6),
            _infoRow(Icons.description_rounded, item.description),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Text(
                '₹${_formatAmount(item.amount)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: Colors.black54),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.account_balance_wallet_outlined,
              size: 60, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No advance entries found.',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 15, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────────
  String _formatDate(String raw) {
    if (raw.isEmpty) return '';
    try {
      final date = DateTime.parse(raw.split('T').first);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return raw;
    }
  }

  String _formatAmount(double amt) {
    return NumberFormat('#,##0.00').format(amt);
  }
}
