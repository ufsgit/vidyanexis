import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/expense_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_button_widget.dart';

class AddItemDialog extends StatefulWidget {
  final int index;
  final bool isEdit;

  const AddItemDialog({
    super.key,
    required this.index,
    this.isEdit = true,
  });

  @override
  State<AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<AddItemDialog> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          context.read<CustomerDetailsProvider>();
      if (provider.isQuotationFieldVisible(103)) {
        final expenseProvider =
            context.read<ExpenseProvider>();
        if (expenseProvider.itemList.isEmpty) {
          expenseProvider.searchItemList(context: context, isFilter: false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerDetailsProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final bool isAmountEditable = settingsProvider.quotationItemAdhyaglobal == 1;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Scrollbar(
          controller: _scrollController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 20, 24, 20),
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
                        ? 'Edit Item' 
                        : (provider.isQuotationFieldVisible(192) && provider.isQuotationFieldCaptionLoad(192))
                            ? provider.getQuotationFieldName(192, 'Add Item')
                            : 'Add Item',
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

              // Item Name
              if (provider.isQuotationFieldVisible(1)) ...[
                CustomTextField(
                  controller: provider.itemNameController,
                  labelText: provider.getQuotationFieldName(1, 'Item Name'),
                  hintText: provider.getQuotationFieldName(1, 'Item Name'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                ),
                const SizedBox(height: 16),
              ],

              // Item Name Dropdown (Visible ID 103)
              if (provider.isQuotationFieldVisible(103)) ...[
                CommonDropdown<int>(
                  hintText: provider.getQuotationFieldName(103, 'Item Name'),
                  controller: provider.itemNameController,
                  items: expenseProvider.itemList
                      .map((item) => DropdownItem<int>(
                            id: item.itemId,
                            name: item.itemName,
                          ))
                      .toList(),
                  selectedValue: provider.selectedQuotationItemId,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  onItemSelected: (int selectedId) {
                    final selected = expenseProvider.itemList.firstWhere(
                      (item) => item.itemId == selectedId,
                      orElse: () => expenseProvider.itemList.first,
                    );
                    provider.selectedQuotationItemId = selected.itemId;
                    provider.itemNameController.text = selected.itemName;

                    if (selected.unitPrice.isNotEmpty) {
                      provider.itemPriceController.text = selected.unitPrice;
                    }
                    final parsedQty = double.tryParse(selected.quantity);
                    if (parsedQty != null && parsedQty > 0) {
                      provider.itemQuantityController.text =
                          parsedQty.toInt().toString();
                    } else if (selected.quantity.trim().isNotEmpty &&
                        int.tryParse(selected.quantity.trim()) != null) {
                      provider.itemQuantityController.text =
                          selected.quantity.trim();
                    } else if (provider.itemQuantityController.text.isEmpty) {
                      provider.itemQuantityController.text = '1';
                    }
                    if (selected.hsnCode.isNotEmpty) {
                      provider.itemHsnController.text = selected.hsnCode;
                    }
                    if (selected.unitName.isNotEmpty) {
                      provider.itemUnitController.text = selected.unitName;
                    }
                    if (selected.gst.isNotEmpty) {
                      final parsedGst = double.tryParse(selected.gst);
                      if (parsedGst != null) {
                        provider.itemGstPercentController.text =
                            parsedGst == parsedGst.toInt()
                                ? parsedGst.toInt().toString()
                                : parsedGst.toString();
                      }
                    }
                    if (!isAmountEditable) {
                      provider.calculateTotalAmount();
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],

              // HSN
              if (provider.isQuotationFieldVisible(104)) ...[
                CustomTextField(
                  controller: provider.itemHsnController,
                  labelText: provider.getQuotationFieldName(104, 'HSN'),
                  hintText: provider.getQuotationFieldName(104, 'HSN'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                ),
                const SizedBox(height: 16),
              ],

              // As Per Standard Warranty (MRP)
              if (provider.isQuotationFieldVisible(2)) ...[
                CustomTextField(
                  controller: provider.itemMrpController,
                  labelText: provider.getQuotationFieldName(
                      2, 'As Per Standard Warranty'),
                  hintText: provider.getQuotationFieldName(
                      2, 'As Per Standard Warranty'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                ),
                const SizedBox(height: 16),
              ],

              // As Per Standards (Unit Dropdown)
              if (provider.isQuotationFieldVisible(3)) ...[
                CustomTextField(
                  controller: provider.itemUnitController,
                  labelText:
                      provider.getQuotationFieldName(3, 'As Per Standards'),
                  hintText:
                      provider.getQuotationFieldName(3, 'As Per Standards'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                ),
                const SizedBox(height: 16),
              ],

              // Price
              if (provider.isQuotationFieldVisible(4)) ...[
                CustomTextField(
                  controller: provider.itemPriceController,
                  labelText: provider.getQuotationFieldName(4, 'Price'),
                  hintText: provider.getQuotationFieldName(4, 'Price'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: isAmountEditable
                      ? null
                      : (_) => provider.calculateTotalAmount(),
                ),
                const SizedBox(height: 16),
              ],

              // Quantity
              if (provider.isQuotationFieldVisible(5)) ...[
                CustomTextField(
                  controller: provider.itemQuantityController,
                  labelText: provider.getQuotationFieldName(5, 'Quantity'),
                  hintText: provider.getQuotationFieldName(5, 'Quantity'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: isAmountEditable
                      ? (_) {
                          if (provider.itemTotalController.text
                              .trim()
                              .isNotEmpty) {
                            _reverseCalculateFromAmount(
                                provider, provider.itemTotalController.text);
                          }
                        }
                      : (_) => provider.calculateTotalAmount(),
                ),
                const SizedBox(height: 16),
              ],

              // Additional GST Required Checkbox
              if (provider.isQuotationFieldVisible(111)) ...[
                Builder(
                  builder: (context) {
                    void toggleAdditionalGst(bool nextValue) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        provider.isAdditionalGstRequired = nextValue;
                      });
                      if (isAmountEditable) {
                        if (provider.itemTotalController.text
                            .trim()
                            .isNotEmpty) {
                          _reverseCalculateFromAmount(
                              provider, provider.itemTotalController.text);
                        }
                      } else {
                        provider.calculateTotalAmount();
                      }
                    }

                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => toggleAdditionalGst(
                            !provider.isAdditionalGstRequired),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Checkbox(
                                value: provider.isAdditionalGstRequired,
                                onChanged: (value) =>
                                    toggleAdditionalGst(value ?? false),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  provider.getQuotationFieldName(
                                      111, 'Additional GST Required'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textBlack,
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
                const SizedBox(height: 8),
              ],

              // GST %
              if (provider.isQuotationFieldVisible(6) || provider.isAdditionalGstRequired) ...[
                CustomTextField(
                  controller: provider.itemGstPercentController,
                  labelText: provider.getQuotationFieldName(6, 'GST %'),
                  hintText: provider.getQuotationFieldName(6, 'GST %'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: isAmountEditable
                      ? (_) {
                          if (provider.itemTotalController.text
                              .trim()
                              .isNotEmpty) {
                            _reverseCalculateFromAmount(
                                provider, provider.itemTotalController.text);
                          }
                        }
                      : (_) => provider.calculateTotalAmount(),
                ),
                const SizedBox(height: 16),
              ],

              // GST (read-only)
              if (provider.isQuotationFieldVisible(7) || provider.isAdditionalGstRequired) ...[
                CustomTextField(
                  controller: provider.itemGstController,
                  labelText: provider.getQuotationFieldName(7, 'GST'),
                  hintText: provider.getQuotationFieldName(7, 'GST'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  readOnly: true,
                ),
                const SizedBox(height: 16),
              ],

              // Other Tax (Ad CESS)//if (1 > 0) ...
              if (provider.isQuotationFieldVisible(8)) ...[
                CustomTextField(
                  controller: provider.itemAdCessController,
                  labelText: provider.getQuotationFieldName(8, 'Other Tax'),
                  hintText: provider.getQuotationFieldName(8, 'Other Tax'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: isAmountEditable
                      ? (_) {
                          if (provider.itemTotalController.text
                              .trim()
                              .isNotEmpty) {
                            _reverseCalculateFromAmount(
                                provider, provider.itemTotalController.text);
                          }
                        }
                      : (_) => provider.calculateTotalAmount(),
                ),
                const SizedBox(height: 16),
              ],

              // Amount (editable when permission 88 == 1, otherwise read-only)
              if (provider.isQuotationFieldVisible(9) || provider.isAdditionalGstRequired) ...[
                CustomTextField(
                  controller: provider.itemTotalController,
                  labelText: provider.getQuotationFieldName(9, 'Amount'),
                  hintText: provider.getQuotationFieldName(9, 'Amount'),
                  height: 54,
                  borderRadius: 12,
                  borderColor: const Color(0xFFD0D5DD),
                  focusedBorderColor: AppColors.bluebutton,
                  readOnly: !isAmountEditable,
                  keyboardType: isAmountEditable
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  inputFormatters: isAmountEditable
                      ? [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ]
                      : null,
                  onChanged: isAmountEditable
                      ? (value) => _reverseCalculateFromAmount(provider, value)
                      : null,
                ),
                const SizedBox(height: 24),
              ],

              // Action Buttons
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
                        final isSaved = provider.addOrEditItem(context);
                        if (isSaved) {
                          Navigator.pop(context);
                        }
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
      ),
    );
  }

  void _reverseCalculateFromAmount(
      CustomerDetailsProvider provider, String rawAmount) {
    final trimmed = rawAmount.trim();
    if (trimmed.isEmpty) {
      provider.itemPriceController.clear();
      provider.itemGstController.clear();
      return;
    }

    final double totalAmount = double.tryParse(trimmed) ?? 0.0;
    double quantity =
        double.tryParse(provider.itemQuantityController.text.trim()) ?? 0.0;
    if (quantity <= 0) {
      quantity = 1.0;
      if (provider.itemQuantityController.text.trim().isEmpty) {
        provider.itemQuantityController.text = '1';
      }
    }

    final double gstPercent =
        double.tryParse(provider.itemGstPercentController.text.trim()) ?? 0.0;
    final double otherTax =
        double.tryParse(provider.itemAdCessController.text.trim()) ?? 0.0;

    final double inclusiveAfterOtherTax =
        (totalAmount - otherTax) < 0 ? 0.0 : (totalAmount - otherTax);
    final double divisor = 1.0 + (gstPercent / 100.0);
    final double baseTotal =
        divisor > 0 ? (inclusiveAfterOtherTax / divisor) : inclusiveAfterOtherTax;
    final double unitPrice =
        double.parse((baseTotal / quantity).toStringAsFixed(2));
    final double gstAmount = inclusiveAfterOtherTax - (unitPrice * quantity);

    provider.itemPriceController.text = unitPrice.toStringAsFixed(2);
    provider.itemGstController.text = gstAmount.toStringAsFixed(2);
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
            'Are you sure you want to delete this item?',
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
                provider.deleteItem(widget.index);
                Navigator.pop(context); // Close confirm dialog
                Navigator.pop(context); // Close item dialog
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
}
