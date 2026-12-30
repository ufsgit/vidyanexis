import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/controller/models/ledger_report_model.dart';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';

class LedgerReportProvider extends BaseControllerCubit {
  List<LedgerReportModel> _ledgerList = [];
  List<LedgerReportModel> get ledgerList => _ledgerList;

  List<String> _customerSuggestions = [];
  List<String> get customerSuggestions => _customerSuggestions;

  DateTime _fromDate = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime get fromDate => _fromDate;

  DateTime _toDate = DateTime.now();
  DateTime get toDate => _toDate;

  String get apiFromDate => DateFormat('yyyy-MM-dd').format(_fromDate);
  String get apiToDate => DateFormat('yyyy-MM-dd').format(_toDate);

  String get formattedFromDate => DateFormat('dd-MM-yyyy').format(_fromDate);
  String get formattedToDate => DateFormat('dd-MM-yyyy').format(_toDate);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingCustomers = false;
  bool get isLoadingCustomers => _isLoadingCustomers;

  bool _isFilterExpanded = true;
  bool get isFilterExpanded => _isFilterExpanded;

  void toggleFilterExpanded() {
    _isFilterExpanded = !_isFilterExpanded;
    notifyListeners();
  }

  String _search = '';
  String get search => _search;

  String _apiMessage = 'Please select a customer to generate the ledger report';
  String get apiMessage => _apiMessage;

  void setSearch(String query) {
    _search = query.trim();
    notifyListeners();
  }

  void setFromDate(DateTime date) {
    _fromDate = date;
    if (_toDate.isBefore(_fromDate)) {
      _toDate = _fromDate;
    }
    notifyListeners();
  }

  void setToDate(DateTime date) {
    _toDate = date;
    if (_fromDate.isAfter(_toDate)) {
      _fromDate = _toDate;
    }
    notifyListeners();
  }

  List<LedgerReportModel> get transactionAndBalanceRows =>
      _ledgerList.where((e) => !e.isTotalRow).toList();

  List<LedgerReportModel> get transactionRows =>
      _ledgerList.where((e) => !e.isSummaryRow).toList();

  LedgerReportModel? get openingBalanceRow {
    for (final item in _ledgerList) {
      if (item.isOpeningBalance) return item;
    }
    return null;
  }

  LedgerReportModel? get totalRow {
    for (final item in _ledgerList) {
      if (item.isTotalRow) return item;
    }
    return null;
  }

  LedgerReportModel? get closingBalanceRow {
    for (final item in _ledgerList) {
      if (item.isClosingBalance) return item;
    }
    return null;
  }

  double get summaryTotalDr {
    if (totalRow != null) return totalRow!.dr;
    return _ledgerList
        .where((e) => !e.isSummaryRow)
        .fold(0.0, (sum, e) => sum + e.dr);
  }

  double get summaryTotalCr {
    if (totalRow != null) return totalRow!.cr;
    return _ledgerList
        .where((e) => !e.isSummaryRow)
        .fold(0.0, (sum, e) => sum + e.cr);
  }

  double get summaryBalance {
    if (closingBalanceRow != null) {
      final cb = closingBalanceRow!;
      if (cb.dr > 0) return cb.dr;
      if (cb.cr > 0) return cb.cr;
    }
    return (summaryTotalDr - summaryTotalCr).abs();
  }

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

  Future<List<String>> fetchCustomerSuggestions(String query) async {
    _isLoadingCustomers = true;
    notifyListeners();
    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.searchCustomersForReference}?Search_Text=${Uri.encodeQueryComponent(query.trim())}',
      );
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data;
        List<dynamic> data = [];
        if (raw is Map && raw['data'] is List) {
          data = raw['data'] as List<dynamic>;
        } else if (raw is Map && raw['Data'] is List) {
          data = raw['Data'] as List<dynamic>;
        } else if (raw is List) {
          data = raw;
        }
        final names = data
            .map((e) => (e['Customer_Name'] ??
                    e['customer_name'] ??
                    e['Name'] ??
                    '')
                .toString()
                .trim())
            .where((name) => name.isNotEmpty)
            .toSet()
            .toList();
        _customerSuggestions = names;
        return names;
      }
    } catch (e) {
      debugPrint('Error fetching customer suggestions: $e');
    } finally {
      _isLoadingCustomers = false;
      notifyListeners();
    }
    return _customerSuggestions;
  }

  Future<void> getLedgerReport(BuildContext context) async {
    try {
      _isLoading = true;
      Loader.showLoader(context);

      final encodedCustomer = Uri.encodeQueryComponent(_search);
      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.coopaLedgerReport}?From_Date=$apiFromDate&To_Date=$apiToDate&Customer_Name=$encodedCustomer',
      );

      if (response.statusCode == 200) {
        final rawData = response.data;
        List<dynamic> data = [];

        if (rawData is List) {
          data = rawData;
        } else if (rawData is Map) {
          for (final key in ['Data', 'data', 'result', 'ledger']) {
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

        final validRows = <LedgerReportModel>[];
        String? messageFromRow;
        for (final item in data) {
          if (item is Map<String, dynamic>) {
            final particular = item['Particular']?.toString().trim() ?? '';
            final msg = item['Message']?.toString().trim() ?? '';
            if (particular.isEmpty && msg.isNotEmpty) {
              messageFromRow = msg;
            } else if (particular.isNotEmpty) {
              validRows.add(LedgerReportModel.fromJson(item));
            }
          }
        }

        _ledgerList = validRows;
        _apiMessage = messageFromRow ??
            (validRows.isEmpty ? 'No ledger records found' : '');
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to fetch ledger report')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error fetching ledger report: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('An error occurred while fetching ledger report')),
        );
      }
    } finally {
      _isLoading = false;
      if (context.mounted) {
        Loader.stopLoader(context);
      }
      notifyListeners();
    }
  }
}
