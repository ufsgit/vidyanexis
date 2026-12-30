import 'dart:async';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/controller/models/advance_model.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';

class AdvanceProvider extends BaseControllerCubit {
  // â”€â”€ List state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  List<AdvanceModel> _advanceList = [];
  List<AdvanceModel> get advanceList => _advanceList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  // â”€â”€ Backend filter state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final TextEditingController searchController = TextEditingController();
  int? _filterUserId;
  int? get filterUserId => _filterUserId;

  /// Applied client-side only for the search text (instant feedback).
  /// All user-filter requests go to the backend.
  List<AdvanceModel> get filteredList {
    final query = searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _advanceList;
    return _advanceList.where((item) {
      return item.userName.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();
  }

  Timer? _searchDebounce;

  /// Called when the user types in the search box.
  /// Debounces 400 ms then hits the backend.
  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      _reloadList();
    });
    notifyListeners(); // immediate visual refresh for client-side text filter
  }

  /// Called when the user dropdown changes.
  /// Fires a backend request immediately.
  void setFilterUser(int? userId) {
    _filterUserId = userId;
    notifyListeners();
    _reloadList();
  }

  // â”€â”€ Form state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  int? selectedUserId;
  String? selectedUserName;

  AdvanceProvider();

  void resetForm() {
    dateController.text = DateFormat('dd MMM yyyy').format(DateTime.now());
    descriptionController.clear();
    amountController.clear();
    selectedUserId = null;
    selectedUserName = null;
    notifyListeners();
  }

  void populateForEdit(AdvanceModel model) {
    selectedUserId = model.userId;
    selectedUserName = model.userName;
    // Display the date in human-readable form
    dateController.text = _toDisplayDate(model.date);
    descriptionController.text = model.description;
    amountController.text = model.amount == model.amount.truncateToDouble()
        ? model.amount.toInt().toString()
        : model.amount.toString();
    notifyListeners();
  }

  // â”€â”€ API â€” Get (backend-filtered) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<void> getAdvances(BuildContext context) async {
    await _reloadList();
  }

  Future<void> _reloadList() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Send User_Id = 0 to get all users; non-zero filters to that user
      final Map<String, dynamic> body = {
        'User_Id': _filterUserId ?? 0,
        'Search': searchController.text.trim(),
      };

      final response = await HttpRequest.httpGetRequest(
        endPoint: HttpUrls.getAdvance,
        bodyData: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        List<dynamic> raw = [];
        if (data is List) {
          raw = data;
        } else if (data is Map) {
          raw =
              (data['Data'] ?? data['data'] ?? data['response'] ?? []) as List;
        }
        _advanceList = raw
            .map((e) => AdvanceModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _advanceList = [];
      }
    } catch (e) {
      debugPrint('Error fetching advances: $e');
      _advanceList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // â”€â”€ API â€” Save (create / update) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<bool> saveAdvance(BuildContext context, {int editId = 0}) async {
    if (selectedUserId == null) {
      _snack(context, 'Please select a user.');
      return false;
    }
    if (dateController.text.trim().isEmpty) {
      _snack(context, 'Please select a date.');
      return false;
    }
    if (descriptionController.text.trim().isEmpty) {
      _snack(context, 'Please enter a description.');
      return false;
    }
    final amt = double.tryParse(amountController.text.trim());
    if (amt == null || amt <= 0) {
      _snack(context, 'Please enter a valid amount.');
      return false;
    }

    try {
      _isSaving = true;
      notifyListeners();
      Loader.showLoader(context);

      final body = {
        'Advance_Id': editId,
        'User_Id': selectedUserId,
        'User_Name': selectedUserName ?? '',
        'Date': _toIsoDate(dateController.text.trim()),
        'Description': descriptionController.text.trim(),
        'Amount': amt,
      };

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.saveAdvance,
        bodyData: body,
      );

      if (context.mounted) Loader.stopLoader(context);

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        await _reloadList();
        if (context.mounted) {
          _snack(
              context,
              editId == 0
                  ? 'Advance saved successfully.'
                  : 'Advance updated successfully.');
        }
        resetForm();
        _isSaving = false;
        notifyListeners();
        return true;
      } else {
        if (context.mounted)
          _snack(context, 'Failed to save advance. Please try again.');
        _isSaving = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint('Error saving advance: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        _snack(context, 'An error occurred. Please try again.');
      }
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  // â”€â”€ API â€” Delete â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Future<void> deleteAdvance(BuildContext context, int advanceId) async {
    try {
      Loader.showLoader(context);

      final response = await HttpRequest.httpPostRequest(
        endPoint: HttpUrls.deleteAdvance,
        bodyData: {'Advance_Id': advanceId},
      );

      if (context.mounted) Loader.stopLoader(context);

      if (response != null &&
          (response.statusCode == 200 || response.statusCode == 201)) {
        await _reloadList();
        if (context.mounted) _snack(context, 'Advance deleted successfully.');
      } else {
        if (context.mounted) _snack(context, 'Failed to delete advance.');
      }
    } catch (e) {
      debugPrint('Error deleting advance: $e');
      if (context.mounted) {
        Loader.stopLoader(context);
        _snack(context, 'An error occurred.');
      }
    }
  }

  // â”€â”€ Helpers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  /// "23 Dec 2026"  â†’  "2026-12-23"
  String _toIsoDate(String display) {
    try {
      final parsed = DateFormat('dd MMM yyyy').parse(display);
      return DateFormat('yyyy-MM-dd').format(parsed);
    } catch (_) {
      return display;
    }
  }

  /// "2026-12-23T00:00:00"  â†’  "23 Dec 2026"
  String _toDisplayDate(String raw) {
    if (raw.isEmpty) return DateFormat('dd MMM yyyy').format(DateTime.now());
    try {
      final date = DateTime.parse(raw.split('T').first);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return raw;
    }
  }

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    searchController.dispose();
    dateController.dispose();
    descriptionController.dispose();
    amountController.dispose();
    return super.close();
  }
}
