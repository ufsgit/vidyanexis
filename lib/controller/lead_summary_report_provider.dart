import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/controller/models/lead_summary_report_model.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';

class LeadSummaryReportProvider extends BaseControllerCubit {
  LeadSummaryReportData _reportData =
      LeadSummaryReportData(statusColumns: [], rows: []);
  LeadSummaryReportData get reportData => _reportData;

  DateTime _fromDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime get fromDate => _fromDate;

  DateTime _toDate =
      DateTime(DateTime.now().year, DateTime.now().month + 1, 0);
  DateTime get toDate => _toDate;

  String get apiFromDate => DateFormat('yyyy-MM-dd').format(_fromDate);
  String get apiToDate => DateFormat('yyyy-MM-dd').format(_toDate);

  String get formattedFromDate => DateFormat('dd-MM-yyyy').format(_fromDate);
  String get formattedToDate => DateFormat('dd-MM-yyyy').format(_toDate);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isFilterExpanded = false;
  bool get isFilterExpanded => _isFilterExpanded;

  String _search = '';
  String get search => _search;

  void toggleFilterExpanded() {
    _isFilterExpanded = !_isFilterExpanded;
    notifyListeners();
  }

  void setSearch(String query) {
    _search = query.trim();
    notifyListeners();
  }

  void setFromDate(DateTime date) {
    _fromDate = date;
    if (_toDate.isBefore(date)) {
      _toDate = date;
    }
    notifyListeners();
  }

  void setToDate(DateTime date) {
    _toDate = date;
    if (_fromDate.isAfter(date)) {
      _fromDate = date;
    }
    notifyListeners();
  }

  void resetFilters(BuildContext context) {
    final now = DateTime.now();
    _fromDate = DateTime(now.year, now.month, 1);
    _toDate = DateTime(now.year, now.month + 1, 0);
    _search = '';
    notifyListeners();
    getLeadSummaryReport(context);
  }

  List<String> get statusColumns => _reportData.statusColumns;

  List<LeadSummaryRow> get filteredRows {
    if (_search.isEmpty) return _reportData.rows;
    final q = _search.toLowerCase();
    return _reportData.rows
        .where((r) => r.employeeName.toLowerCase().contains(q))
        .toList();
  }

  int get totalLeadsSum =>
      filteredRows.fold(0, (sum, r) => sum + r.totalLeads);

  int columnTotal(String statusCol) => filteredRows.fold(
      0, (sum, r) => sum + (r.statusCounts[statusCol] ?? 0));

  Future<void> selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fromDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setFromDate(picked);
    }
  }

  Future<void> selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _toDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setToDate(picked);
    }
  }

  Future<void> getLeadSummaryReport(BuildContext context) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.leadSummaryReport}?From_Date=$apiFromDate&To_Date=$apiToDate',
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        List<dynamic> data = [];

        if (rawData is List) {
          data = rawData;
        } else if (rawData is Map) {
          for (final key in ['Data', 'data', 'result']) {
            if (rawData[key] is List) {
              data = rawData[key] as List<dynamic>;
              break;
            }
          }
          if (data.isEmpty) {
            for (final value in rawData.values) {
              if (value is List) {
                data = value;
                break;
              }
            }
          }
        }

        _reportData = LeadSummaryReportData.fromJsonList(data);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Failed to fetch lead summary report')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching lead summary report: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('An error occurred while fetching lead summary report')),
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
