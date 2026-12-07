import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/expense_provider.dart';
import 'package:vidyanexis/controller/models/custom_field_by_status.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_button_widget.dart';

class AddNewBomItemDialog extends StatefulWidget {
  final int index;
  final bool isEdit;

  const AddNewBomItemDialog({
    super.key,
    required this.index,
    this.isEdit = true,
  });

  @override
  State<AddNewBomItemDialog> createState() => _AddNewBomItemDialogState();
}

class _AddNewBomItemDialogState extends State<AddNewBomItemDialog> {
  final TextEditingController _itemSearchController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _specController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();

  int? _selectedItemId;
  String _selectedItemName = '';
  int? _selectedBrandId;
  String _selectedBrandName = '';
  int? _selectedSpecId;
  String _selectedSpecName = '';
  int? _selectedRatingId;
  String _selectedRatingName = '';

  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    final provider =
        Provider.of<CustomerDetailsProvider>(context, listen: false);
    final expenseProvider =
        Provider.of<ExpenseProvider>(context, listen: false);

    if (widget.isEdit) {
      _selectedItemId = provider.selectedNewBomItemId;
      _selectedItemName = provider.selectedNewBomItemName;
      _itemSearchController.text = _selectedItemName;

      _selectedBrandId = provider.selectedNewBomBrandId;
      _selectedBrandName = provider.selectedNewBomBrandName;
      _brandController.text = _selectedBrandName;

      _selectedSpecId = provider.selectedNewBomSpecId;
      _selectedSpecName = provider.selectedNewBomSpecName;
      _specController.text = _selectedSpecName;

      _selectedRatingId = provider.selectedNewBomRatingId;
      _selectedRatingName = provider.selectedNewBomRatingName;
      _ratingController.text = _selectedRatingName;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        // Load items
        if (expenseProvider.itemList.isEmpty) {
          await expenseProvider.searchItemList(
              context: context, isFilter: false);
        }

        // Force load BOM custom fields every time (important)
        await provider.getBomCustomFields(context);
      } catch (e) {
        debugPrint('Error loading data in dialog: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isInitializing = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _itemSearchController.dispose();
    _brandController.dispose();
    _specController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  void _showDeleteConfirmation(
      BuildContext context, CustomerDetailsProvider provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            'Confirm Delete',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Are you sure you want to delete this bill of material item?',
            style: GoogleFonts.plusJakartaSans(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey[600]),
              ),
            ),
            TextButton(
              onPressed: () {
                provider.deleteNewBillOfMaterialItem(widget.index);
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(
                'Delete',
                style: GoogleFonts.plusJakartaSans(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomerDetailsProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);

    // ---------------- LOADING STATE ----------------
    if (_isInitializing || provider.isLoadingBomCustomFields) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: const Padding(
          padding: EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Loading...'),
            ],
          ),
        ),
      );
    }

    // ---------------- PREPARE DROPDOWNS ----------------
    final List<DropdownItem<int>> itemDropdownList = expenseProvider.itemList
        .map((item) => DropdownItem<int>(
              id: item.itemId,
              name: item.itemName,
            ))
        .toList();

    // Find Brand (335), Spec (336) and Rating (400)
    CustomFieldByStatusId? brandField;
    CustomFieldByStatusId? specField;
    CustomFieldByStatusId? ratingField;

    for (var field in provider.bomCustomFields) {
      if (field.customFieldId == 335) {
        brandField = field;
      } else if (field.customFieldId == 336) {
        specField = field;
      } else if (field.customFieldId == 400) {
        ratingField = field;
      }
    }

    final List<DropdownItem<int>> brandDropdownList =
        (brandField?.dropdownValues ?? [])
            .where((dv) => (dv.dropdownValue?.trim().isNotEmpty ?? false))
            .map((dv) => DropdownItem<int>(
                  id: dv.dropdownId ?? dv.slno ?? 0,
                  name: dv.dropdownValue ?? '',
                ))
            .toList();

    final List<DropdownItem<int>> specDropdownList =
        (specField?.dropdownValues ?? [])
            .where((dv) => (dv.dropdownValue?.trim().isNotEmpty ?? false))
            .map((dv) => DropdownItem<int>(
                  id: dv.dropdownId ?? dv.slno ?? 0,
                  name: dv.dropdownValue ?? '',
                ))
            .toList();

    final List<DropdownItem<int>> ratingDropdownList =
        (ratingField?.dropdownValues ?? [])
            .where((dv) => (dv.dropdownValue?.trim().isNotEmpty ?? false))
            .map((dv) => DropdownItem<int>(
                  id: dv.dropdownId ?? dv.slno ?? 0,
                  name: dv.dropdownValue ?? '',
                ))
            .toList();

    // ---------------- DEBUG ----------------
    debugPrint('===== BOM Dialog Debug =====');
    debugPrint('bomCustomFields length → ${provider.bomCustomFields.length}');
    debugPrint('Brand field found → ${brandField != null}');
    debugPrint('Brand options → ${brandDropdownList.length}');
    debugPrint('Spec field found → ${specField != null}');
    debugPrint('Spec options → ${specDropdownList.length}');

    if (provider.bomCustomFields.isNotEmpty) {
      for (var f in provider.bomCustomFields) {
        debugPrint(
            'Field → id:${f.customFieldId} name:${f.customFieldName} dropdowns:${f.dropdownValues?.length}');
      }
    }
    debugPrint('============================');

    // ---------------- UI ----------------
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isEdit
                        ? 'Edit Bill of Material'
                        : 'Add Bill of Material',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textBlack,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const Divider(height: 24),

              // 1. Item
              if (!provider.isQuotationFieldVisible(106))
              Text(
                _selectedItemName,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 8),
              // 1. Item
              if (provider.isQuotationFieldVisible(106)) ...[
                Text(
                  'Item',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBlack,
                  ),
                ),
                const SizedBox(height: 8),
                CommonDropdown<int>(
                  hintText: 'Select Item',
                  items: itemDropdownList,
                  selectedValue: _selectedItemId,
                  controller: _itemSearchController,
                  onItemSelected: (itemId) {
                    setState(() {
                      _selectedItemId = itemId;
                      final matched = expenseProvider.itemList.firstWhere(
                        (i) => i.itemId == itemId,
                        orElse: () => expenseProvider.itemList.first,
                      );
                      _selectedItemName = matched.itemName;
                      _itemSearchController.text = matched.itemName;
                    });
                  },
                ),
                const SizedBox(height: 16),
              ],

              // 2. Brand
              if (provider.isQuotationFieldVisible(107)) ...[
              Text(provider.getQuotationFieldName(107, "Brand"),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 8),
              CommonDropdown<int>(
                hintText: brandDropdownList.isEmpty
                    ? 'No ${provider.getQuotationFieldName(107, "Brand")} available'
                    : 'Select ${provider.getQuotationFieldName(107, "Brand")}',
                items: brandDropdownList,
                selectedValue: _selectedBrandId,
                controller: _brandController,
                onItemSelected: (bId) {
                  setState(() {
                    _selectedBrandId = bId;
                    try {
                      final matched =
                          brandDropdownList.firstWhere((b) => b.id == bId);
                      _selectedBrandName = matched.name;
                      _brandController.text = matched.name;
                    } catch (_) {}
                  });
                },
              ),
              if (brandDropdownList.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'No ${provider.getQuotationFieldName(107, "Brand")} options found',
                    style: TextStyle(color: Colors.red[400], fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
              ],

              // 3. Specification
              if (provider.isQuotationFieldVisible(108)) ...[
              Text(provider.getQuotationFieldName(108, "Specification"),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 8),
              CommonDropdown<int>(
                hintText: specDropdownList.isEmpty
                    ? 'No ${provider.getQuotationFieldName(108, "Specification")} available'
                    : 'Select ${provider.getQuotationFieldName(108, "Specification")}',
                items: specDropdownList,
                selectedValue: _selectedSpecId,
                controller: _specController,
                onItemSelected: (sId) {
                  setState(() {
                    _selectedSpecId = sId;
                    try {
                      final matched =
                          specDropdownList.firstWhere((s) => s.id == sId);
                      _selectedSpecName = matched.name;
                      _specController.text = matched.name;
                    } catch (_) {}
                  });
                },
              ),
              if (specDropdownList.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'No ${provider.getQuotationFieldName(108, "Specification")} options found',
                    style: TextStyle(color: Colors.red[400], fontSize: 12),
                  ),
                ),
              const SizedBox(height: 16),
              ],

              // 4. Rating
              if (provider.isQuotationFieldVisible(109)) ...[
                Text(provider.getQuotationFieldName(109, "Rating"),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBlack,
                  ),
                ),
                const SizedBox(height: 8),
                CommonDropdown<int>(
                  hintText: ratingDropdownList.isEmpty
                      ? 'No ${provider.getQuotationFieldName(109, "Rating")} available'
                      : 'Select ${provider.getQuotationFieldName(109, "Rating")}',
                  items: ratingDropdownList,
                  selectedValue: _selectedRatingId,
                  controller: _ratingController,
                  onItemSelected: (rId) {
                    setState(() {
                      _selectedRatingId = rId;
                      try {
                        final matched =
                            ratingDropdownList.firstWhere((r) => r.id == rId);
                        _selectedRatingName = matched.name;
                        _ratingController.text = matched.name;
                      } catch (_) {}
                    });
                  },
                ),
                if (ratingDropdownList.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'No ${provider.getQuotationFieldName(109, "Rating")} options found',
                      style: TextStyle(color: Colors.red[400], fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),
              ],

              // 5. Quantity
              if (provider.isQuotationFieldVisible(110)) ...[
              Text(
                provider.getQuotationFieldName(110, "Quantity"),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack,
                ),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                controller: provider.newBomQuantityController,
                labelText: provider.getQuotationFieldName(110, "Quantity"),
                hintText: 'Enter ${provider.getQuotationFieldName(110, "Quantity")}',
                height: 54,
                borderRadius: 12,
                borderColor: const Color(0xFFD0D5DD),
                focusedBorderColor: AppColors.bluebutton,
              ),
              const SizedBox(height: 24),
              ],

              // Buttons
              Row(
                children: [
                  if (widget.isEdit) ...[
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Delete',
                        onPressed: () =>
                            _showDeleteConfirmation(context, provider),
                        backgroundColor: Colors.white,
                        borderColor: Colors.red[400]!,
                        textColor: Colors.red[400]!,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: CustomElevatedButton(
                      buttonText: 'Save',
                      onPressed: () {
                        if (_selectedItemName.isEmpty &&
                            _selectedItemId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select an item'),
                            ),
                          );
                          return;
                        }

                        provider.selectedNewBomItemId = _selectedItemId ?? 0;
                        provider.selectedNewBomItemName = _selectedItemName;
                        provider.selectedNewBomBrandId = _selectedBrandId ?? 0;
                        provider.selectedNewBomBrandName = _selectedBrandName;
                        provider.selectedNewBomSpecId = _selectedSpecId ?? 0;
                        provider.selectedNewBomSpecName = _selectedSpecName;
                        provider.selectedNewBomRatingId = _selectedRatingId ?? 0;
                        provider.selectedNewBomRatingName = _selectedRatingName;

                        provider.addOrEditNewBillOfMaterialItem();
                        Navigator.pop(context);
                      },
                      backgroundColor: AppColors.appViolet,
                      borderColor: AppColors.appViolet,
                      textColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}