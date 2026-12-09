import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/expense_provider.dart';
import 'package:vidyanexis/presentation/widgets/common/responsive_button_wrapper.dart';
import 'package:vidyanexis/controller/models/item_list_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';

class AddItemWidget extends StatefulWidget {
  final bool isEdit;
  final ItemListModel? item;
  final int editId;

  const AddItemWidget({
    super.key,
    required this.isEdit,
    this.item,
    required this.editId,
  });

  @override
  State<AddItemWidget> createState() => _AddItemWidgetState();
}

class _AddItemWidgetState extends State<AddItemWidget> {
  String? validateInputs(
      BuildContext context, ExpenseProvider expenseProvider) {
    if (expenseProvider.isItemFieldVisible(1) &&
        expenseProvider.itemNameController.text.trim().isEmpty) {
      return 'Please enter ${expenseProvider.getItemFieldName(1, 'Item name')}';
    }
    if (expenseProvider.isItemFieldVisible(3) &&
        expenseProvider.itemCategoryController.text.trim().isEmpty) {
      return 'Please select ${expenseProvider.getItemFieldName(3, 'Category')}';
    }
    if (expenseProvider.isItemFieldVisible(4) &&
        expenseProvider.itemUnitController.text.trim().isEmpty) {
      return 'Please select ${expenseProvider.getItemFieldName(4, 'Unit')}';
    }
    // if (expenseProvider.itemUnitPriceController.text.trim().isEmpty) {
    //   return 'Please enter Unit Price';
    // }
    if (expenseProvider.isItemFieldVisible(10) &&
        expenseProvider.cgstController.text.trim().isEmpty) {
      return 'Please enter ${expenseProvider.getItemFieldName(10, 'CGST %')}';
    }
    if (expenseProvider.isItemFieldVisible(11) &&
        expenseProvider.sgstController.text.trim().isEmpty) {
      return 'Please enter ${expenseProvider.getItemFieldName(11, 'SGST %')}';
    }
    if (expenseProvider.isItemFieldVisible(12) &&
        expenseProvider.igstController.text.trim().isEmpty) {
      return 'Please enter ${expenseProvider.getItemFieldName(12, 'IGST %')}';
    }
    if (expenseProvider.isItemFieldVisible(13) &&
        expenseProvider.gstController.text.trim().isEmpty) {
      return 'Please enter ${expenseProvider.getItemFieldName(13, 'GST %')}';
    }
    return null;
  }

  void showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cannot save',
            style: TextStyle(
              color: AppColors.appViolet,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppColors.appViolet,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expenseProvider =
          Provider.of<ExpenseProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      expenseProvider.getItemFieldsApi();
      expenseProvider.clearItemAdd();
      expenseProvider.togglePrimaryCheckbox(false);

      Future.wait([
        settingsProvider.searchCategoryApi('', context),
        settingsProvider.searchUnitApi('', context),
        expenseProvider.searchItemTypeDropdownList(context: context),
      ]);
      expenseProvider.cgstController.text = "9";
      expenseProvider.sgstController.text = "9";
      expenseProvider.igstController.text = "18";
      expenseProvider.gstController.text = "18";
      if (widget.isEdit) {
        expenseProvider.itemNameController.text = widget.item!.itemName;
        expenseProvider.itemDescriptionController.text =
            widget.item!.itemDescription;
        expenseProvider.itemCategoryController.text = widget.item!.categoryName;
        expenseProvider.itemUnitController.text = widget.item!.unitName;
        expenseProvider.itemUnitPriceController.text = widget.item!.unitPrice;
        expenseProvider.cgstController.text = widget.item!.cgst;
        expenseProvider.sgstController.text = widget.item!.sgst;
        expenseProvider.igstController.text = widget.item!.igst;
        expenseProvider.gstController.text = widget.item!.gst;
        expenseProvider.itemHSNController.text = widget.item!.hsnCode;
        expenseProvider.priceRangeFromController.text = widget.item!.priceFrom;
        expenseProvider.priceRangeToController.text = widget.item!.priceTo;
        expenseProvider.itemTotalController.text = widget.item!.total;
        expenseProvider.setItemCategory(widget.item!.categoryId);
        expenseProvider.setItemUnit(widget.item!.unitId);
        expenseProvider
            .toggleCheckbox(widget.item!.serviceCheckbox == 1 ? true : false);
        expenseProvider.selectedItemTypeId =
            widget.item!.primaryCheckBox; // for item type
        expenseProvider.searchItemDropdownList(
            context: context, itemTypeId: expenseProvider.selectedItemTypeId);
        expenseProvider.selectedIsActive = widget.item!.isActive;
        // expenseProvider.togglePrimaryCheckbox(
        //     widget.item!.primaryCheckBox == 1 ? true : false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final provider = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Text(
          widget.isEdit ? 'Edit Item' : 'Add Item',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textBlue800,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Container(
          width: AppStyles.isWebScreen(context) ? 800 : double.infinity,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Basic Information'),
                      const SizedBox(height: 16),
                      if (expenseProvider.isItemFieldVisible(1))
                        CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider.itemNameController,
                          hintText: expenseProvider.getItemFieldName(1, 'Item Name*'),
                          labelText: '',
                        ),
                      if (expenseProvider.isItemFieldVisible(1))
                        const SizedBox(height: 16),
                      if (expenseProvider.isItemFieldVisible(2))
                        CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider.itemDescriptionController,
                          hintText: expenseProvider.getItemFieldName(2, 'Description'),
                          labelText: '',
                        ),
                      if (expenseProvider.isItemFieldVisible(2))
                        const SizedBox(height: 16),
                      Row(
                        children: [
                          if (expenseProvider.isItemFieldVisible(3))
                            Expanded(
                              child: CommonDropdown<int>(
                                hintText: expenseProvider.getItemFieldName(3, 'Category*'),
                                selectedValue: widget.isEdit
                                    ? expenseProvider.selectedItemCategory
                                    : null,
                                items: provider.searchCategory
                                    .map((status) => DropdownItem<int>(
                                          id: status.categoryId,
                                          name: status.categoryName ?? '',
                                        ))
                                    .toList(),
                                controller:
                                    expenseProvider.itemCategoryController,
                                onItemSelected: (selectedId) {
                                  expenseProvider.setItemCategory(selectedId);
                                },
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(3) &&
                              (expenseProvider.isItemFieldVisible(4) ||
                                  expenseProvider.isItemFieldVisible(5)))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(4))
                            Expanded(
                              child: CommonDropdown<int>(
                                hintText: expenseProvider.getItemFieldName(4, 'Unit*'),
                                selectedValue: widget.isEdit
                                    ? expenseProvider.selectedItemUnit
                                    : null,
                                items: provider.searchUnit
                                    .map((status) => DropdownItem<int>(
                                          id: status.unitId,
                                          name: status.unitName ?? '',
                                        ))
                                    .toList(),
                                controller: expenseProvider.itemUnitController,
                                onItemSelected: (selectedId) {
                                  expenseProvider.setItemUnit(selectedId);
                                },
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(4) &&
                              expenseProvider.isItemFieldVisible(5))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(5))
                            Expanded(
                              child: CommonDropdown<int>(
                                hintText: expenseProvider.getItemFieldName(5, 'Is Active'),
                                selectedValue: expenseProvider.selectedIsActive,
                                items: expenseProvider.activeStatusList,
                                controller: expenseProvider.isActiveController,
                                onItemSelected: (selectedId) {
                                  expenseProvider.selectedIsActive = selectedId;
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (expenseProvider.isItemFieldVisible(6))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller:
                                    expenseProvider.itemUnitPriceController,
                                hintText: expenseProvider.getItemFieldName(6, 'Unit Price*'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(6) &&
                              (expenseProvider.isItemFieldVisible(7) ||
                                  expenseProvider.isItemFieldVisible(8)))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(7))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller: expenseProvider.itemHSNController,
                                hintText: expenseProvider.getItemFieldName(7, 'Make'),
                                labelText: '',
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(7) &&
                              expenseProvider.isItemFieldVisible(8))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(8))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller: expenseProvider.itemTotalController,
                                hintText: expenseProvider.getItemFieldName(8, 'Total Quantity'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      if (expenseProvider.isItemFieldVisible(9) ||
                          expenseProvider.isItemFieldVisible(10) ||
                          expenseProvider.isItemFieldVisible(11) ||
                          expenseProvider.isItemFieldVisible(12) ||
                          expenseProvider.isItemFieldVisible(13))
                        _buildSectionTitle(
                            expenseProvider.getItemFieldName(9, 'Tax Information')),
                      if (expenseProvider.isItemFieldVisible(9) ||
                          expenseProvider.isItemFieldVisible(10) ||
                          expenseProvider.isItemFieldVisible(11) ||
                          expenseProvider.isItemFieldVisible(12) ||
                          expenseProvider.isItemFieldVisible(13))
                        const SizedBox(height: 16),
                      Row(
                        children: [
                          if (expenseProvider.isItemFieldVisible(10))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller: expenseProvider.cgstController,
                                hintText: expenseProvider.getItemFieldName(10, 'CGST %*'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                                onChanged: (p0) {
                                  double gst = (double.tryParse(expenseProvider
                                              .cgstController.text) ??
                                          0.0) +
                                      (double.tryParse(expenseProvider
                                              .sgstController.text) ??
                                          0.0);
                                  expenseProvider.igstController.text =
                                      gst.toString();
                                  expenseProvider.gstController.text =
                                      gst.toString();
                                },
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(10) &&
                              expenseProvider.isItemFieldVisible(11))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(11))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller: expenseProvider.sgstController,
                                hintText: expenseProvider.getItemFieldName(11, 'SGST %*'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                                onChanged: (p0) {
                                  double gst = (double.tryParse(expenseProvider
                                              .cgstController.text) ??
                                          0.0) +
                                      (double.tryParse(expenseProvider
                                              .sgstController.text) ??
                                          0.0);
                                  expenseProvider.igstController.text =
                                      gst.toString();
                                  expenseProvider.gstController.text =
                                      gst.toString();
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (expenseProvider.isItemFieldVisible(12))
                            Expanded(
                              child: CustomTextField(
                                readOnly: true,
                                height: 56,
                                controller: expenseProvider.igstController,
                                hintText: expenseProvider.getItemFieldName(12, 'IGST %*'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(12) &&
                              expenseProvider.isItemFieldVisible(13))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(13))
                            Expanded(
                              child: CustomTextField(
                                readOnly: true,
                                height: 56,
                                controller: expenseProvider.gstController,
                                hintText: expenseProvider.getItemFieldName(13, 'GST %*'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      if (expenseProvider.isItemFieldVisible(14) ||
                          expenseProvider.isItemFieldVisible(15) ||
                          expenseProvider.isItemFieldVisible(16))
                        _buildSectionTitle(
                            expenseProvider.getItemFieldName(14, 'Price Range')),
                      if (expenseProvider.isItemFieldVisible(14) ||
                          expenseProvider.isItemFieldVisible(15) ||
                          expenseProvider.isItemFieldVisible(16))
                        const SizedBox(height: 16),
                      Row(
                        children: [
                          if (expenseProvider.isItemFieldVisible(15))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller:
                                    expenseProvider.priceRangeFromController,
                                hintText: expenseProvider.getItemFieldName(15, 'From Price'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                          if (expenseProvider.isItemFieldVisible(15) &&
                              expenseProvider.isItemFieldVisible(16))
                            const SizedBox(width: 12),
                          if (expenseProvider.isItemFieldVisible(16))
                            Expanded(
                              child: CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller:
                                    expenseProvider.priceRangeToController,
                                hintText: expenseProvider.getItemFieldName(16, 'To Price'),
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d*\.?\d{0,2}')),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // CheckboxListTile(
                      //   title: Text(
                      //     'Add Item Materials',
                      //     style: GoogleFonts.plusJakartaSans(
                      //       fontSize: 16,
                      //       fontWeight: FontWeight.w700,
                      //       color: const Color(0xFF1E293B),
                      //     ),
                      //   ),
                      //   value: expenseProvider.isPrimaryItem == 1,
                      //   checkColor: Colors.white,
                      //   contentPadding: EdgeInsets.zero,
                      //   onChanged: (p0) {
                      //     expenseProvider.togglePrimaryCheckbox(p0 ?? false);
                      //   },
                      // ),
                      if (expenseProvider.isItemFieldVisible(17))
                        CommonDropdown(
                          hintText: expenseProvider.getItemFieldName(17, "Select Item Type"),
                          items: expenseProvider.itemTypeDropdownList
                              .map((status) {
                                Color? textColor;
                                final lowerName = status.itemTypeName.toLowerCase();
                                if (lowerName.contains('primary')) {
                                  textColor = Colors.red;
                                } else if (lowerName.contains('secondary')) {
                                  textColor = Colors.green;
                                } else if (lowerName.contains('individual')) {
                                  textColor = Colors.blue;
                                }
                                return DropdownItem<int>(
                                  id: status.itemTypeId,
                                  name: status.itemTypeName,
                                  textColor: textColor,
                                );
                              })
                              .toList(),
                          controller: expenseProvider.itemTypeController,
                          onItemSelected: (selectedItem) {
                            final selectedData =
                                expenseProvider.itemTypeDropdownList.firstWhere(
                                    (item) => item.itemTypeId == selectedItem);
                            expenseProvider.selectedItemTypeId =
                                selectedData.itemTypeId;
                            expenseProvider.searchItemDropdownList(
                                context: context, itemTypeId: selectedItem);
                          },
                          selectedValue: expenseProvider.selectedItemTypeId,
                        ),
                      //show only for primary and secondary
                      if (expenseProvider.selectedItemTypeId != 0 &&
                          expenseProvider.selectedItemTypeId != 3) ...[
                        const SizedBox(height: 32),
                        _buildSectionTitle('Item Material'),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                                color: const Color(0xFFCBD5E1), width: 1.0),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Expanded(
                                  //   child: CustomTextField(
                                  //     readOnly: false,
                                  //     height: 56,
                                  //     controller: expenseProvider
                                  //         .itemMaterialController,
                                  //     hintText: 'Item Material',
                                  //     labelText: '',
                                  //   ),
                                  // ),
                                  Expanded(
                                    child: CommonDropdown(
                                      hintText: "Select Material",
                                      items: expenseProvider.itemDropdownList
                                          .map((status) => DropdownItem<int>(
                                                id: status.itemId,
                                                name: status.itemName,
                                              ))
                                          .toList(),
                                      controller: expenseProvider
                                          .itemMaterialController,
                                      onItemSelected: (selectedItem) {
                                        final selectedData = expenseProvider
                                            .itemDropdownList
                                            .firstWhere((item) =>
                                                item.itemId == selectedItem);
                                        expenseProvider
                                            .setSubId(selectedData.itemId);

                                        expenseProvider.setItemMaterialUnit(
                                            selectedData.unitId);
                                        expenseProvider
                                            .itemMaterialUnitController
                                            .text = selectedData.unitName;
                                        expenseProvider.itemPriceController
                                            .text = selectedData.unitPrice;
                                        expenseProvider
                                            .materialPriceToController
                                            .text = selectedData.priceTo;
                                        expenseProvider
                                            .materialPriceFromController
                                            .text = selectedData.priceFrom;
                                      },
                                      selectedValue: expenseProvider.subItemId,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller:
                                          expenseProvider.itemPriceController,
                                      hintText: 'Price',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}')),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller: expenseProvider
                                          .itemMaterialSpecificationController,
                                      hintText: 'Specification',
                                      labelText: '',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller: expenseProvider
                                          .itemMaterialManufactureController,
                                      hintText: 'Manufacturer',
                                      labelText: '',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Unit',
                                      selectedValue: expenseProvider
                                          .selectedItemMaterialUnit,
                                      items: provider.searchUnit
                                          .map((status) => DropdownItem<int>(
                                                id: status.unitId,
                                                name: status.unitName,
                                              ))
                                          .toList(),
                                      controller: expenseProvider
                                          .itemMaterialUnitController,
                                      onItemSelected: (selectedId) {
                                        expenseProvider
                                            .setItemMaterialUnit(selectedId);
                                        final selectedData = provider.searchUnit
                                            .firstWhere((item) =>
                                                item.unitId == selectedId);
                                        expenseProvider
                                            .itemMaterialUnitController
                                            .text = selectedData.unitName;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller: expenseProvider
                                          .itemQuantityController,
                                      hintText: 'Quantity',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}')),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              CustomTextField(
                                readOnly: false,
                                height: 56,
                                controller: expenseProvider
                                    .itemMaterialOrderByController,
                                hintText: 'Order By',
                                labelText: '',
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                              ),
                              CheckboxListTile(
                                title: const Text('Show Item in Print'),
                                value: expenseProvider.isQuantity,
                                onChanged: (value) {
                                  expenseProvider.isQuantity = value ?? false;
                                },
                              ),
                              const SizedBox(height: 12),
                              CheckboxListTile(
                                title: const Text('Quantity As Per Required'),
                                value: expenseProvider.asPerRequired,
                                onChanged: (value) {
                                  expenseProvider.asPerRequired =
                                      value ?? false;
                                },
                              ),
                              const SizedBox(height: 12),
                              _buildSectionTitle('Price Range'),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller: expenseProvider
                                          .materialPriceFromController,
                                      hintText: 'From Price',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}')),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 56,
                                      controller: expenseProvider
                                          .materialPriceToController,
                                      hintText: 'To Price',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}')),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      expenseProvider.addOrEditItem(context),
                                  icon: const Icon(Icons.add_rounded, size: 20),
                                  label: const Text('Add Material'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondaryBlue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                              ),
                              if (expenseProvider.items.isNotEmpty) ...[
                                const SizedBox(height: 20),
                                const Divider(
                                    height: 1, color: Color(0xFFE2E8F0)),
                                const SizedBox(height: 16),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: expenseProvider.items.length,
                                  itemBuilder: (context, index) {
                                    final item = expenseProvider.items[index];
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.itemMaterialName,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        const Color(0xFF1E293B),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Qty: ${item.quantity}',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 12,
                                                    color:
                                                        const Color(0xFF64748B),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Price Range: ₹${item.priceFrom.isEmpty ? "0" : item.priceFrom} - ₹${item.priceTo.isEmpty ? "0" : item.priceTo}',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 12,
                                                    color:
                                                        const Color(0xFF64748B),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 20,
                                                color: Color(0xFF3B82F6)),
                                            onPressed: () {
                                              expenseProvider
                                                  .populateItemFieldsForEditing(
                                                      index);
                                              _showEditMaterialDialog(context,
                                                  expenseProvider, provider);
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                size: 20,
                                                color: Color(0xFFEF4444)),
                                            onPressed: () => expenseProvider
                                                .deleteItem(index),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: AppStyles.isWebScreen(context)
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.center,
                  children: [
                    ResponsiveButtonWrapper(
                      child: OutlinedButton(
                        onPressed: () {
                          expenseProvider.clearItemAdd();
                          expenseProvider.togglePrimaryCheckbox(false);
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ResponsiveButtonWrapper(
                      child: ElevatedButton(
                        onPressed: () async {
                          final validationError =
                              validateInputs(context, expenseProvider);
                          if (validationError != null) {
                            showErrorDialog(context, validationError);
                            return;
                          }
                          expenseProvider.saveItem(widget.editId, context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                        ),
                        child: Text(
                          'Save',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1E293B),
      ),
    );
  }

  void _showEditMaterialDialog(
    BuildContext context,
    ExpenseProvider expenseProvider,
    SettingsProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer<ExpenseProvider>(
          builder: (context, expenseProviderState, child) {
            return AlertDialog(
              title: const Text("Edit Material"),
          contentPadding: const EdgeInsets.all(16),
          backgroundColor: Colors.white,
          content: SizedBox(
            width: double.maxFinite,
            // Constrain height to avoid overflow
            height: MediaQuery.of(context).size.height * 0.75,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        height: 10,
                      ),
                      Expanded(
                        child: CommonDropdown(
                          hintText: "Select Material",
                          items: expenseProvider.itemDropdownList
                              .map((status) => DropdownItem<int>(
                                    id: status.itemId,
                                    name: status.itemName,
                                  ))
                              .toList(),
                          controller: expenseProvider.itemMaterialController,
                          onItemSelected: (selectedItem) {
                            final selectedData =
                                expenseProvider.itemDropdownList.firstWhere(
                                    (item) => item.itemId == selectedItem);
                            expenseProvider.setSubId(selectedData.itemId);
                            expenseProvider
                                .setItemMaterialUnit(selectedData.unitId);
                            expenseProvider.itemMaterialUnitController.text =
                                selectedData.unitName;
                            expenseProvider.itemPriceController.text =
                                selectedData.unitPrice;
                            expenseProvider.materialPriceToController.text =
                                selectedData.priceTo;
                            expenseProvider.materialPriceFromController.text =
                                selectedData.priceFrom;
                          },
                          selectedValue: expenseProvider.subItemId,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider.itemPriceController,
                          hintText: 'Price',
                          labelText: '',
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider
                              .itemMaterialSpecificationController,
                          hintText: 'Specification',
                          labelText: '',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller:
                              expenseProvider.itemMaterialManufactureController,
                          hintText: 'Manufacturer',
                          labelText: '',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CommonDropdown<int>(
                          hintText: 'Unit',
                          selectedValue:
                              expenseProvider.selectedItemMaterialUnit,
                          items: provider.searchUnit
                              .map((status) => DropdownItem<int>(
                                    id: status.unitId,
                                    name: status.unitName,
                                  ))
                              .toList(),
                          controller:
                              expenseProvider.itemMaterialUnitController,
                          onItemSelected: (selectedId) {
                            expenseProvider.setItemMaterialUnit(selectedId);
                            final selectedData = provider.searchUnit.firstWhere(
                                (item) => item.unitId == selectedId);
                            expenseProvider.itemMaterialUnitController.text =
                                selectedData.unitName;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider.itemQuantityController,
                          hintText: 'Quantity',
                          labelText: '',
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    readOnly: false,
                    height: 56,
                    controller: expenseProvider.itemMaterialOrderByController,
                    hintText: 'Order By',
                    labelText: '',
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  CheckboxListTile(
                    title: const Text('Show Item in Print'),
                    value: expenseProvider.isQuantity,
                    onChanged: (value) {
                      expenseProvider.isQuantity = value ?? false;
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    title: const Text('Quantity As Per Required'),
                    value: expenseProvider.asPerRequired,
                    onChanged: (value) {
                      expenseProvider.asPerRequired = value ?? false;
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  _buildSectionTitle('Price Range'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller:
                              expenseProvider.materialPriceFromController,
                          hintText: 'From Price',
                          labelText: '',
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          readOnly: false,
                          height: 56,
                          controller: expenseProvider.materialPriceToController,
                          hintText: 'To Price',
                          labelText: '',
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: AppColors.secondaryBlue),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    expenseProvider.addOrEditItem(context);
                    Navigator.pop(context); // Close dialog after save
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        );
        },
        );
      },
    );
  }
}
