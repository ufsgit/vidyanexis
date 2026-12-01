import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/models/custom_field_dropdown.dart';
import 'package:vidyanexis/controller/models/custom_field_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_button_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';

import 'package:vidyanexis/controller/models/category_model.dart';
import '../../../constants/app_styles.dart';

class AddCustomField extends StatefulWidget {
  final bool isEdit;
  final String status;
  final String editId;
  final CustomFieldModel? customFieldTypeModel;
  const AddCustomField({
    super.key,
    required this.isEdit,
    required this.status,
    required this.editId,
    this.customFieldTypeModel,
  });

  @override
  State<AddCustomField> createState() => _AddCustomFieldState();
}

class _AddCustomFieldState extends State<AddCustomField> {
  // String? validateInputs(
  //     BuildContext context, SettingsProvider settingsProvider) {
  //   if (settingsProvider.fieldNameController.text.trim().isEmpty) {
  //     return 'Please enter field Name';
  //   }
  //   if (settingsProvider.fieldTypeController.text.trim().isEmpty) {
  //     return 'Please enter Field Type';
  //   }
  //
  //
  //   return null;
  // }
  String? validateInputs(
      BuildContext context, SettingsProvider settingsProvider) {
    if (settingsProvider.fieldNameController.text.trim().isEmpty) {
      return 'Please enter field name';
    }
    if (settingsProvider.fieldTypeController.text.trim().isEmpty) {
      return 'Please select field type';
    }

    final bool requiresFieldList =
        settingsProvider.fieldNameid == 3 || settingsProvider.fieldNameid == 5;
    if (requiresFieldList && settingsProvider.fieldListItems.isEmpty) {
      return 'Please add at least one item in the Field List';
    }

    if (settingsProvider.isCustomerView &&
        settingsProvider.customerOrderController.text.trim().isEmpty) {
      return 'Please enter order';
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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);
      final customerDetailsProvider =
          Provider.of<CustomerDetailsProvider>(context, listen: false);
      await settingsProvider.getCustomFieldDropDown(context);
      await settingsProvider.getCustomFieldCategory(context);
      customerDetailsProvider.getQuotationTypes(context);
      if (widget.isEdit) {
        settingsProvider.fieldNameController.text =
            widget.customFieldTypeModel?.customFieldName ?? "";
        settingsProvider.setFieldId(
          settingsProvider.customFieldTypeModelList.firstWhere(
              orElse: () => CustomFieldTypeModel(customFieldId: 0),
              (e) =>
                  e.customFieldTypeId ==
                  widget.customFieldTypeModel?.customFieldTypeId),
        );

        if (widget.customFieldTypeModel?.customFieldTypeId == 3) {
          settingsProvider.fieldListItems =
              widget.customFieldTypeModel?.dropDownValues ?? [];
        }

        if (widget.customFieldTypeModel?.customFieldTypeId == 5) {
          settingsProvider.fieldListItems =
              widget.customFieldTypeModel?.checkBoxValues ?? [];
        }
        settingsProvider.toggleQuotationCustom(
            widget.customFieldTypeModel?.isQuotationCustom == 1);
        settingsProvider.toggleViewInQuotation(
            widget.customFieldTypeModel?.isViewInQuotation == 1);
        settingsProvider
            .toggleCommercial(widget.customFieldTypeModel?.isCommercial == 1);
        settingsProvider
            .toggleIsChecked(widget.customFieldTypeModel?.isChecked == 1);
        settingsProvider.toggleCustomerView(
            widget.customFieldTypeModel?.customerView == 1);
        settingsProvider.customerOrderController.text =
            widget.customFieldTypeModel?.order != null
                ? widget.customFieldTypeModel!.order.toString()
                : "";
        customerDetailsProvider.selectedQuotationTypeCustomField =
            widget.customFieldTypeModel?.quotationTypeId ?? 0;
            
        if (widget.customFieldTypeModel?.categoryId != null) {
          try {
            settingsProvider.setCategory(
              settingsProvider.customFieldCategoryList.firstWhere((e) =>
                  e.categoryId == widget.customFieldTypeModel?.categoryId),
            );
          } catch (e) {
            settingsProvider.setCategory(null);
          }
        } else {
          settingsProvider.setCategory(null);
        }
      } else {
        settingsProvider.fieldNameController.clear();
        settingsProvider.fieldTypeController.clear();
        settingsProvider.categoryController.clear();
        settingsProvider.fieldListItems.clear();
        settingsProvider.customerOrderController.clear();
        settingsProvider.setCategory(null);
        settingsProvider.toggleQuotationCustom(false);
        settingsProvider.toggleViewInQuotation(false);
        settingsProvider.toggleCommercial(false);
        settingsProvider.toggleIsChecked(false);
        settingsProvider.toggleCustomerView(false);
        customerDetailsProvider.selectedQuotationTypeCustomField = 0;
        customerDetailsProvider.quotationTypeController.clear();
        // settingsProvider.setFieldId(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final customerDetailsProvider =
        Provider.of<CustomerDetailsProvider>(context);

    Widget buildContent() {
      return Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: AppStyles.isWebScreen(context)
            ? MediaQuery.sizeOf(context).width / 2
            : MediaQuery.sizeOf(context).width,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              CustomTextField(
                readOnly: false,
                height: 54,
                controller: settingsProvider.fieldNameController,
                hintText: 'Field Name*',
                labelText: '',
              ),
              const SizedBox(height: 16),
              CommonDropdown<CategoryModel>(
                hintText: 'Category Name',
                selectedValue: widget.isEdit
                    ? settingsProvider.selectedCategory
                    : null,
                items: settingsProvider.customFieldCategoryList
                    .map(
                      (e) => DropdownItem<CategoryModel>(
                          id: e, name: e.categoryName),
                    )
                    .toList(),
                controller: settingsProvider.categoryController,
                onItemSelected: (selectedId) {
                  settingsProvider.setCategory(selectedId);
                },
              ),
              const SizedBox(height: 16),
              CommonDropdown<CustomFieldTypeModel>(
                hintText: 'Field type*',
                selectedValue: widget.isEdit
                    ? settingsProvider.selectedCustomFieldType
                    : null,
                items: settingsProvider.customFieldTypeModelList
                    .map(
                      (e) => DropdownItem<CustomFieldTypeModel>(
                          id: e, name: e.customFieldTypeName ?? ""),
                    )
                    .toList(),
                controller: settingsProvider.fieldTypeController,
                onItemSelected: (selectedId) {
                  settingsProvider.setFieldId(selectedId);
                },
              ),
              const SizedBox(height: 16),
              if (!AppStyles.isWebScreen(context)) ...[
                CheckboxListTile(
                  title: const Text("Quotation Custom"),
                  value: settingsProvider.isQuotationCustom,
                  onChanged: (value) {
                    settingsProvider.toggleQuotationCustom(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text("View In Quotation"),
                  value: settingsProvider.isViewInQuotation,
                  onChanged: (value) {
                    settingsProvider.toggleViewInQuotation(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                if (settingsProvider.commercialProposal == 1)
                  CheckboxListTile(
                    title: const Text("Commercial"),
                    value: settingsProvider.isCommercial,
                    onChanged: (value) {
                      settingsProvider.toggleCommercial(value!);
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                CheckboxListTile(
                  title: const Text("Events"),
                  value: settingsProvider.isChecked,
                  onChanged: (value) {
                    settingsProvider.toggleIsChecked(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                CheckboxListTile(
                  title: const Text("View Customer"),
                  value: settingsProvider.isCustomerView,
                  onChanged: (value) {
                    settingsProvider.toggleCustomerView(value!);
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ] else
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 175,
                      child: CheckboxListTile(
                        title: const Text("Quotation Custom"),
                        value: settingsProvider.isQuotationCustom,
                        onChanged: (value) {
                          settingsProvider.toggleQuotationCustom(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    SizedBox(
                      width: 175,
                      child: CheckboxListTile(
                        title: const Text("View In Quotation"),
                        value: settingsProvider.isViewInQuotation,
                        onChanged: (value) {
                          settingsProvider.toggleViewInQuotation(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    if (settingsProvider.commercialProposal == 1)
                      SizedBox(
                        width: 160,
                        child: CheckboxListTile(
                          title: const Text("Commercial"),
                          value: settingsProvider.isCommercial,
                          onChanged: (value) {
                            settingsProvider.toggleCommercial(value!);
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    SizedBox(
                      width: 140,
                      child: CheckboxListTile(
                        title: const Text("Events"),
                        value: settingsProvider.isChecked,
                        onChanged: (value) {
                          settingsProvider.toggleIsChecked(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    SizedBox(
                      width: 165,
                      child: CheckboxListTile(
                        title: const Text("View Customer"),
                        value: settingsProvider.isCustomerView,
                        onChanged: (value) {
                          settingsProvider.toggleCustomerView(value!);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              if (settingsProvider.isCustomerView) ...[
                const SizedBox(height: 16),
                CustomTextField(
                  readOnly: false,
                  height: 54,
                  controller: settingsProvider.customerOrderController,
                  hintText: 'Order*',
                  labelText: '',
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ],
              const SizedBox(height: 16),
              if (settingsProvider.isViewInQuotation)
                CommonDropdown(
                  hintText: 'Quotation Type*',
                  items: [
                    DropdownItem<int>(
                      id: 0,
                      name: 'All',
                    ),
                    ...customerDetailsProvider.quotationTypeData.map(
                      (status) => DropdownItem<int>(
                        id: status.quotationTypeId,
                        name: status.quotationTypeName,
                      ),
                    ),
                  ],
                  onItemSelected: (value) {
                    customerDetailsProvider.selectedQuotationTypeCustomField = value;
                    // final selectedItem =
                    //     customerDetailsProvider.quotationTypeData.firstWhere(
                    //   (status) => status.quotationTypeId == value,
                    // );
                    // customerDetailsProvider.quotationTypeController.text =
                    //     selectedItem.quotationTypeName;
                  },
                  selectedValue: customerDetailsProvider.selectedQuotationTypeCustomField,
                ),
              const SizedBox(height: 16),
              if ((settingsProvider.fieldNameid == 3 ||
                      settingsProvider.fieldNameid == 5) &&
                  settingsProvider.fieldTypeController.text.isNotEmpty)
                Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F7F9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Field List ',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textGrey1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '*',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                readOnly: false,
                                height: 54,
                                controller:
                                    settingsProvider.fieldListController,
                                hintText: '',
                                labelText: '',
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: () {
                                  final text = settingsProvider
                                      .fieldListController.text
                                      .trim();
                                  if (text.isEmpty) return;

                                  if (settingsProvider.editingIndex != null) {
                                    settingsProvider.saveEditedItem(text);
                                  } else {
                                    settingsProvider.addFieldItem(text);
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Add '),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors
                                      .primaryBlue, // Change foreground color
                                  backgroundColor:
                                      Colors.white, // Change background color
                                  side: BorderSide(
                                      color: AppColors
                                          .primaryBlue), // Change border color
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        8), // Add border radius
                                  ),
                                ),
                              ),
                            ]),
                      ),
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: settingsProvider.fieldListItems.length,
                        itemBuilder: (context, index) {
                          final item = settingsProvider.fieldListItems[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  onPressed: () {
                                    settingsProvider.startEditingItem(index);
                                  },
                                  icon: Icon(Icons.edit,
                                      size: 20, color: Colors.blue[400]),
                                  visualDensity: VisualDensity.compact,
                                ),
                                IconButton(
                                  onPressed: () {
                                    settingsProvider.removeFieldItem(index);
                                  },
                                  icon: Icon(Icons.delete,
                                      size: 20, color: Colors.red[400]),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ]),
              const SizedBox(height: 24.0),
              if (!AppStyles.isWebScreen(context)) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Cancel',
                        onPressed: () {
                          settingsProvider.fieldNameController.clear();
                          settingsProvider.fieldTypeController.clear();
                          settingsProvider.customerOrderController.clear();
                          Navigator.pop(context);
                        },
                        radius: 4,
                        backgroundColor: AppColors.whiteColor,
                        borderColor: const Color(0xFFE2E8F0),
                        textColor: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: CustomElevatedButton(
                        buttonText: 'Save',
                        onPressed: () async {
                          final error =
                              validateInputs(context, settingsProvider);
                          if (error != null) {
                            showErrorDialog(context, error);
                            return;
                          }

                          CustomFieldModel customFieldTypeModel =
                              CustomFieldModel();
                          customFieldTypeModel.customFieldId = widget.isEdit
                              ? widget.customFieldTypeModel!.customFieldId
                              : 0;
                          customFieldTypeModel.customFieldName =
                              settingsProvider.fieldNameController.text;
                          customFieldTypeModel.customFieldTypeId =
                              settingsProvider.fieldNameid;
                          customFieldTypeModel.isQuotationCustom =
                              settingsProvider.isQuotationCustom ? 1 : 0;
                          customFieldTypeModel.isViewInQuotation =
                              settingsProvider.isViewInQuotation ? 1 : 0;
                          customFieldTypeModel.isCommercial =
                              settingsProvider.isCommercial ? 1 : 0;
                          customFieldTypeModel.isChecked =
                              settingsProvider.isChecked ? 1 : 0;
                          customFieldTypeModel.customerView =
                              settingsProvider.isCustomerView ? 1 : 0;
                          customFieldTypeModel.order = settingsProvider.isCustomerView
                              ? int.tryParse(settingsProvider.customerOrderController.text.trim()) ?? 0
                              : 0;

                          final navigator = Navigator.of(context);
                          await settingsProvider.saveCustomField(
                              context, customFieldTypeModel);
                          navigator.pop(true);
                        },
                        radius: 4,
                        backgroundColor: AppColors.secondaryBlue,
                        borderColor: AppColors.secondaryBlue,
                        textColor: AppColors.whiteColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      );
    }

    if (!AppStyles.isWebScreen(context)) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            widget.isEdit ? 'Edit Custom Field' : 'Add Custom Field',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () {
              settingsProvider.fieldNameController.clear();
              settingsProvider.customerOrderController.clear();
              Navigator.pop(context);
            },
          ),
        ),
        body: buildContent(),
      );
    }

    return AlertDialog(
      backgroundColor: Colors.white,
      title: Row(
        children: [
          Text(
            widget.isEdit ? 'Edit Custom Field' : 'Add Custom Field',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              settingsProvider.fieldNameController.clear();
              settingsProvider.customerOrderController.clear();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.close),
          )
        ],
      ),
      content: buildContent(),
      actions: [
        CustomElevatedButton(
          buttonText: 'Cancel',
          onPressed: () {
            settingsProvider.fieldNameController.clear();
            settingsProvider.fieldTypeController.clear();
            settingsProvider.customerOrderController.clear();
            Navigator.pop(context);
          },
          radius: 4,
          backgroundColor: AppColors.whiteColor,
          borderColor: const Color(0xFFE2E8F0),
          textColor: const Color(0xFF64748B),
        ),
        CustomElevatedButton(
          buttonText: 'Save',
          onPressed: () async {
            final error = validateInputs(context, settingsProvider);
            if (error != null) {
              showErrorDialog(context, error);
              return;
            }

            CustomFieldModel customFieldTypeModel = CustomFieldModel();
            customFieldTypeModel.customFieldId =
                widget.isEdit ? widget.customFieldTypeModel!.customFieldId : 0;
            customFieldTypeModel.customFieldName =
                settingsProvider.fieldNameController.text;
            customFieldTypeModel.customFieldTypeId =
                settingsProvider.fieldNameid;
            customFieldTypeModel.isQuotationCustom =
                settingsProvider.isQuotationCustom ? 1 : 0;
            customFieldTypeModel.isViewInQuotation =
                settingsProvider.isViewInQuotation ? 1 : 0;
            customFieldTypeModel.isCommercial =
                settingsProvider.isCommercial ? 1 : 0;
            customFieldTypeModel.isChecked =
                settingsProvider.isChecked ? 1 : 0;
            customFieldTypeModel.customerView =
                settingsProvider.isCustomerView ? 1 : 0;
            customFieldTypeModel.order = settingsProvider.isCustomerView
                ? int.tryParse(settingsProvider.customerOrderController.text.trim()) ?? 0
                : 0;
            customFieldTypeModel.quotationTypeId =
                customerDetailsProvider.selectedQuotationTypeCustomField;

            final navigator = Navigator.of(context);
            await settingsProvider.saveCustomField(
                context, customFieldTypeModel);
            navigator.pop(true);
          },
          radius: 4,
          backgroundColor: AppColors.secondaryBlue,
          borderColor: AppColors.secondaryBlue,
          textColor: AppColors.whiteColor,
        ),
      ],
    );
  }
}
