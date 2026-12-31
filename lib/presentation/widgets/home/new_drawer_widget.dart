import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_field_section_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/constants/app_styles.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/models/department_model.dart';
import 'package:vidyanexis/controller/models/enquiry_source_model.dart';
import 'package:vidyanexis/controller/models/field_value_model.dart';
import 'package:vidyanexis/controller/models/search_lead_status_model.dart';
import 'package:vidyanexis/controller/models/enquiry_for_model.dart';
import 'package:vidyanexis/controller/models/search_user_details_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:vidyanexis/presentation/widgets/home/custom_text_field.dart';
import 'package:vidyanexis/presentation/widgets/settings/add_enquiry_for_widget.dart';
import 'package:vidyanexis/presentation/widgets/settings/add_new_enquiry_widget.dart';
import 'package:vidyanexis/presentation/widgets/settings/add_new_status_widget.dart';
import 'package:vidyanexis/presentation/widgets/settings/add_custom_field.dart';
import 'package:vidyanexis/utils/util_functions.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';

import '../../../constants/enums.dart';

class NewLeadDrawerWidget extends StatefulWidget {
  final bool isEdit;

  const NewLeadDrawerWidget({
    super.key,
    required this.isEdit,
  });

  @override
  State<NewLeadDrawerWidget> createState() => _NewLeadDrawerWidgetState();
}

class _NewLeadDrawerWidgetState extends State<NewLeadDrawerWidget> {
  bool _isFieldValid(String? value) => value != null && value.isNotEmpty;
  late FocusNode _leadNameFocusNode;

  bool _isProcessingClick = false;
  ScrollController scrollController = ScrollController();
  bool validatePhone = false;
  DateTime? originalFollowUpDate;
  final Map<String, String> _fieldErrors = {};

  void _clearFieldError(String key) {
    if (_fieldErrors.containsKey(key)) {
      setState(() {
        _fieldErrors.remove(key);
      });
    }
  }

  Widget _buildFieldError(String key) {
    final error = _fieldErrors[key];
    if (error == null || error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 4),
      child: Text(
        error,
        style: const TextStyle(
          color: Colors.red,
          fontSize: 9.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEnquiryCustomFields(
      LeadsProvider leadProvider, DropDownProvider dropDownProvider) {
    if (dropDownProvider.selectedEnquiryForId != null &&
        dropDownProvider.selectedEnquiryForId != 0) {
      if (leadProvider.isLoadingEnquiryCustomFields) {
        return const Center(child: CircularProgressIndicator());
      } else {
        return Builder(
          builder: (context) {
            final displayedEnquiryCustomFields = widget.isEdit
                ? leadProvider.customFieldEnquiryFor
                : leadProvider.customFieldEnquiryFor
                    .where((f) => f.isCreateNew == 1)
                    .toList();

            if (displayedEnquiryCustomFields.isEmpty) {
              return const SizedBox();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<LeadsProvider, int>(
                  builder: (context, _) {
final provider = context.read<LeadsProvider>();
                    return CustomFieldSectionWidget(
                      crossAxisCount: 3,
                      spacing: 10,
                      showCategories: false,
                      showEditButton: true,
                      controllerKey:
                          CustomFieldControllerkey.enquirySource.value,
                      key: customFieldEnquirySourceKey,
                      showMore: false,
                      initialFieldValues: widget.isEdit
                          ? displayedEnquiryCustomFields
                              .map((e) => FieldValueModel(
                                  customFieldId: e.customFieldId,
                                  value: e.datavalue))
                              .toList()
                          : displayedEnquiryCustomFields
                              .map((e) => FieldValueModel(
                                  customFieldId: e.customFieldId,
                                  value: provider.getCustomFieldValue(
                                      e.customFieldId ?? 0)))
                              .toList(),
                      onFieldValuesChanged: (fieldValues) {
                        if (!widget.isEdit) {
                          for (var fieldValue in fieldValues) {
                            provider.updateCustomFieldValue(
                                fieldValue.customFieldId ?? 0,
                                fieldValue.value ?? '');
                          }
                        }
                      },
                      customFields: displayedEnquiryCustomFields,
                      initialValues: const {},
                    );
                  },
                ),
              ],
            );
          },
        );
      }
    }
    return const SizedBox();
  }

  List<SearchLeadStatusModel> _filteredFollowUpStatuses = [];
  List<SearchLeadStatusModel> _filteredTransferStatuses = [];
  bool showTransferStatus = false;
  bool showTime = false;
  bool showDate = false;
  bool showTransfer = false;
  bool showAmountForMain = false;
  bool showAmountForSecondary = false;
  bool get showAmount => showAmountForMain || showAmountForSecondary;

  void _saveLead() async {
    if (_isProcessingClick) return;
    setState(() => _isProcessingClick = true);
    try {
      final fieldValues =
          customFieldLeadStatusKey.currentState?.getFieldValues() ?? [];
      final jsonData =
          customFieldLeadStatusKey.currentState?.getFieldValuesAsJson() ?? [];
      final filledOnly =
          customFieldLeadStatusKey.currentState?.getFilledFieldValues() ?? [];
      final de =
          customFieldEnquirySourceKey.currentState?.getFieldValuesAsJson() ??
              [];
      print('gknefroi f $fieldValues');
      print('gknefroi j $jsonData');
      print('gknefroi f $filledOnly');
      print('gknefroi 3 $de');
      final dropDownProvider =
          context.read<DropDownProvider>();
      final leadProvider = context.read<LeadsProvider>();
      final settingsProvider =
          context.read<SettingsProvider>();

      // Format customer name to Title Case while saving
      if (leadProvider.leadNameController.text.trim().isNotEmpty) {
        leadProvider.leadNameController.text =
            toTitleCase(leadProvider.leadNameController.text);
      }

      // Validation checks
      if (!_validateForm(leadProvider, dropDownProvider)) {
        setState(() => _isProcessingClick = false);
        return;
      }

      final selectedEnquirySource = dropDownProvider.enquiryData.firstWhere(
        (source) =>
            source.enquirySourceId == dropDownProvider.selectedEnquirySourceId,
        orElse: () => Enquirysourcemodel(
            enquirySourceId: 0,
            enquirySourceName: '',
            deleteStatus: 0,
            sourceCategoryId: 0,
            sourceCategoryName: ''),
      );

      final selectedStatus = dropDownProvider.leadStatuses.firstWhere(
        (status) => status.statusId == dropDownProvider.selectedFollowUpId,
        orElse: () => SearchLeadStatusModel(
          followup: 0,
          statusId: 0,
          statusName: '',
          statusOrder: 0,
        ),
      );

      final selectedUser = dropDownProvider.searchUserDetails.firstWhere(
        (user) => user.userDetailsId == dropDownProvider.selectedUserId,
        orElse: () => SearchUserDetails(userDetailsId: 0, userDetailsName: ''),
      );

      final int assignedToUserId = showTransfer
          ? (dropDownProvider.selectedUserId ?? 0)
          : leadProvider.loginUserId;
      final String assignedToUserName = showTransfer
          ? (selectedUser.userDetailsName ?? '')
          : leadProvider.loginUserName;

      final isSaved = await leadProvider.saveLead(
        custId: widget.isEdit ? leadProvider.customerId : 0,
        context: context,
        address1: leadProvider.addressController.text,
        address2: leadProvider.cityController.text,
        address3: leadProvider.districtController.text,
        address4: leadProvider.stateController.text,
        byUserId: 0,
        byUserName: '',
        circle: leadProvider.circleController.text,
        connectedLoad: leadProvider.connectedLoadController.text,
        consumerNo: leadProvider.consumerNoController.text,
        contactNumber: leadProvider.contactNoController.text,
        contactPerson: '',
        createdBy: 0,
        createdByName: '',
        customerName: leadProvider.leadNameController.text,
        division: leadProvider.divisionController.text,
        email: leadProvider.emailIdController.text,
        entryDate: DateTime.now().toString(),
        followUp: leadProvider.followUpDateController.text.isNotEmpty ? 1 : 0,
        mapLink: leadProvider.mapLinkController.text,
        nextFollowUpDate: leadProvider.followUpDateController.text,
        landmark: leadProvider.landmarkController.text,
        pincode: leadProvider.pincodeController.text,
        proposedKW: leadProvider.proposedKWController.text,
        remark: leadProvider.remarksController.text,
        roofType: leadProvider.roofTypeController.text,
        section: '',
        enquirySourceId: dropDownProvider.selectedEnquirySourceId ?? 0,
        enquirySourceName: selectedEnquirySource.enquirySourceName,
        statusId: dropDownProvider.selectedFollowUpId ?? 0,
        statusName: selectedStatus.statusName!,
        toUserId: assignedToUserId,
        toUserName: assignedToUserName,
        subDistrict: '',
        subDivision: leadProvider.subDivisionController.text,
        village: '',
        enquiryForId: dropDownProvider.selectedEnquiryForId ?? 0,
        enquiryForName: dropDownProvider.selectedEnquiryForName,
        branchId: settingsProvider.selectedBranchId ?? leadProvider.loginBranchId,
        branchName: leadProvider.branchController.text.isNotEmpty
            ? leadProvider.branchController.text
            : leadProvider.loginBranchName,
        departmentId: settingsProvider.selectedDepartmentId != 0
            ? settingsProvider.selectedDepartmentId
            : (selectedStatus.departmentId ?? leadProvider.loginDepartmentId),
        departmentName: leadProvider.departmentController.text.isNotEmpty
            ? leadProvider.departmentController.text
            : (selectedStatus.departmentName ?? leadProvider.loginDepartmentName),
        sourceId: dropDownProvider.selectedSourceId ?? 0,
        sourceName: leadProvider.sourceCategoryController.text,
        districtId: dropDownProvider.selectedDistrictId ?? 0,
        districtName: dropDownProvider.selectedDistrictName,
        age: int.tryParse(leadProvider.leadAgeController.text) ?? 0,
        peId: dropDownProvider.selectedpeUserId ?? 0,
        peName: leadProvider.peController.text,
        creId: dropDownProvider.selectedcreUserId ?? 0,
        creName: leadProvider.creController.text,
        leadtypeId: dropDownProvider.selectedleadtypeUserId ?? 0,
        leadtypeName: leadProvider.leadtypeController.text,
        locationId: dropDownProvider.selectedLocationId,
        amount: leadProvider.followupAmountController.text,
        workCompletionDate: leadProvider.workCompletionDateController.text,
      );

      if (isSaved == true && mounted) {
        Navigator.of(context).pop();
        _onDrawerClosed(context);
      }
    } finally {
      if (mounted) setState(() => _isProcessingClick = false);
    }
  }

  bool _validateForm(
      LeadsProvider leadProvider, DropDownProvider dropDownProvider) {
    final settingsProvider =
        context.read<SettingsProvider>();
    final Map<String, String> errors = {};
    final validation = customFieldLeadStatusKey.currentState?.validateForm();
    final validation2 =
        customFieldEnquirySourceKey.currentState?.validateForm();

    if (leadProvider.contactNoController.text.isEmpty) {
      errors['mobile'] = 'Please fill this field';
    } else if (validatePhone &&
        leadProvider.contactNoController.text.length != 10) {
      errors['mobile'] = 'Mobile number must be 10 digits';
    }

    if (leadProvider.followUpStatusController.text.isEmpty &&
        widget.isEdit == false) {
      errors['followUpStatus'] = 'Please fill this field';
    }
    if (showTransfer) {
      if (leadProvider.branchController.text.isEmpty && widget.isEdit == false) {
        errors['branch'] = 'Please fill this field';
      }
      if (leadProvider.departmentController.text.isEmpty &&
          widget.isEdit == false) {
        errors['department'] = 'Please fill this field';
      }
      if (leadProvider.searchUserController.text.isEmpty &&
          widget.isEdit == false) {
        errors['staff'] = 'Please fill this field';
      }
    }
    if (settingsProvider.companyDetails.isNotEmpty &&
        settingsProvider.companyDetails[0].districtCityMandatory == 1 &&
        (dropDownProvider.selectedDistrictId == null ||
            dropDownProvider.selectedDistrictId == 0)) {
      errors['district'] = 'Please fill this field';
    }
    if (settingsProvider.companyDetails.isNotEmpty &&
        settingsProvider.companyDetails[0].districtCityMandatory == 1 &&
        (settingsProvider.menuIsViewMap[146] ?? 0) == 1 &&
        leadProvider.cityController.text.isEmpty) {
      errors['place'] = 'Please fill this field';
    }
    if (settingsProvider.enquiryForMandatory == 1 &&
        (dropDownProvider.selectedEnquiryForId == null ||
            dropDownProvider.selectedEnquiryForId == 0) &&
        widget.isEdit == false) {
      errors['enquiryFor'] = 'Please fill this field';
    }
    if (settingsProvider.enquirySourceMandatory == 1 &&
        (dropDownProvider.selectedEnquirySourceId == null ||
            dropDownProvider.selectedEnquirySourceId == 0) &&
        widget.isEdit == false) {
      errors['enquirySource'] = 'Please fill this field';
    }
    if (dropDownProvider.isFollowupRequired() &&
        leadProvider.followUpDateController.text.isEmpty &&
        widget.isEdit == false) {
      errors['followUpDate'] = 'Please fill this field';
    }

    setState(() {
      _fieldErrors
        ..clear()
        ..addAll(errors);
    });

    if (errors.isNotEmpty) {
      final firstKey = errors.keys.first;
      final friendlyName = {
        'mobile': 'Mobile Number',
        'followUpStatus': 'Follow-up Status',
        'branch': 'Branch',
        'department': 'Department',
        'staff': 'Assigned Staff',
        'district': 'District (under Address)',
        'place': 'Place (under Address)',
        'enquiryFor': 'Enquiry For',
        'enquirySource': 'Enquiry Source',
        'followUpDate': 'Follow-up Date',
      }[firstKey] ?? firstKey;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill $friendlyName')),
      );
      return false;
    }

    if (validation?.isValid == false || validation2?.isValid == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all mandatory custom fields')),
      );
      return false;
    }

    if (leadProvider.emailIdController.text.isNotEmpty &&
        !(leadProvider.emailIdController.text.contains('@') &&
            leadProvider.emailIdController.text.contains('.'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter Valid Email')),
      );
      return false;
    }

    return true;
  }

  void _onDrawerClosed(BuildContext context) {
    final leadProvider = context.read<LeadsProvider>();
    final dropDownProvider =
        context.read<DropDownProvider>();
    leadProvider.clearAllLeadControllers(context);
    dropDownProvider.resetFields();
    dropDownProvider.resetLeadFormState();
    dropDownProvider.setSourceCategoryId(null);
    dropDownProvider.setSelectedEnquirySourceId(null);
    dropDownProvider.setSelectedFollowUPId(0);
    dropDownProvider.setSelectedUserId(0);
    dropDownProvider.updateEnquiryForName(null, '');
    leadProvider.customFieldList.clear();
    leadProvider.clearCustomFieldEnquiryFor();

    // Restore unfiltered master lists so that list page lookup remains fully populated
    dropDownProvider.getEnquirySource(context, fetchUserSpecific: false);
    dropDownProvider.getEnquiryFor(context, fetchUserSpecific: false);
  }

  // late CustomFieldWidgetBuilder widgetBuilder;
  final _formKey = GlobalKey<FormState>();
  final GlobalKey _basicDetailsKey = GlobalKey();
  final GlobalKey _addressKey = GlobalKey();
  final GlobalKey _projectDetailsKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _leadNameFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _leadNameFocusNode.requestFocus();
      final leadProvider = context.read<LeadsProvider>();
      if (widget.isEdit) {
        if (leadProvider.followUpDateController.text.isNotEmpty) {
          try {
            originalFollowUpDate = DateFormat('dd MMM yyyy')
                .parse(leadProvider.followUpDateController.text);
          } catch (_) {
            try {
              originalFollowUpDate =
                  DateTime.parse(leadProvider.followUpDateController.text);
            } catch (_) {}
          }
        }
      } else {
        originalFollowUpDate = DateTime.now();
      }

      final dropDownProvider =
          context.read<DropDownProvider>();
      final settingsProvider =
          context.read<SettingsProvider>();

      // Reset selection state for new lead (moved from button onPressed)
      if (!widget.isEdit) {
        dropDownProvider.updateEnquiryForName(null, '');
        dropDownProvider.updateDistrict(null, '');
      }

      // ---------- Static APIs: load in parallel for maximum speed ----------
      final initialFutures = <Future>[
        leadProvider.loadLoginDetails(),
        if (settingsProvider.companyDetails.isEmpty)
          settingsProvider.getCompanyDetails(),
        if (leadProvider.leadDropdownData == null)
          leadProvider.getLeadDropdowns(context),
        if (dropDownProvider.leadStatuses.isEmpty)
          dropDownProvider.getFollowUpStatus(context, "1"),
        if (dropDownProvider.enquiryData.isEmpty)
          dropDownProvider.getEnquirySource(context),
        if (dropDownProvider.enquiryForList.isEmpty)
          dropDownProvider.getEnquiryFor(context),
        if (settingsProvider.searchSourceCategory.isEmpty)
          settingsProvider.searchsourceCategoryData('', context),
        if (settingsProvider.branchModel.isEmpty)
          settingsProvider.searchBranch(context),
        if (settingsProvider.departmentModel.isEmpty)
          settingsProvider.searchDepartment('', context),
        if (dropDownProvider.searchUserDetails.isEmpty)
          dropDownProvider.getUserDetails(context),
      ];

      if (dropDownProvider.districtList.isEmpty) {
        dropDownProvider.getDistricts(context);
      }
      if (dropDownProvider.stateList.isEmpty) {
        dropDownProvider.getStatesDropdown(context);
      }

      try {
        await Future.wait(initialFutures);
      } catch (e) {
        debugPrint('Error loading initial lead data in parallel: $e');
      }

      if (widget.isEdit) {
        leadProvider.getCustomFieldsByEnquiryForId(
          context,
          enquiryForId: dropDownProvider.selectedEnquiryForId ?? 0,
          leadId: leadProvider.customerId,
          departmentId: settingsProvider.selectedDepartmentId,
        );
      } else {
        leadProvider.clearAllLeadControllers(context);

        // After priorities are loaded
        if (settingsProvider.priorities.isNotEmpty) {
          final first = settingsProvider.priorities.first;
          leadProvider.priorityId = first.priorityId;
          leadProvider.priorityNameController.text = first.priorityName;
        }

        // Set default follow-up status to first available status with isCreateNew == 1 in dropdown
        final createNewStatuses = dropDownProvider.leadStatuses
            .where((s) => s.isCreateNew == 1)
            .toList();
        final availableStatuses = widget.isEdit
            ? dropDownProvider.leadStatuses
            : (createNewStatuses.isNotEmpty
                ? createNewStatuses
                : dropDownProvider.leadStatuses);

        int defaultDeptId = leadProvider.loginDepartmentId;
        String defaultDeptName = leadProvider.loginDepartmentName;

        if (availableStatuses.isNotEmpty) {
          final firstStatus = availableStatuses.first;
          if (firstStatus.statusId != null) {
            dropDownProvider.setSelectedFollowUPId(firstStatus.statusId);
            leadProvider.followUpStatusController.text =
                firstStatus.statusName ?? '';

            // Also trigger custom fields for this status if needed
            leadProvider.getCustomFieldsByStatusId(
              context,
              leadId: 0,
              statusId: firstStatus.statusId!,
            );

            final transferStatusesData =
                await settingsProvider.getTransferStatusById(
                    context, firstStatus.statusId.toString());
            final statusData = await settingsProvider.getStatusById(
                context, firstStatus.statusId.toString());

            bool mainHasAmount =
                (statusData.isNotEmpty && statusData.first.isAmount == 1) ||
                    (transferStatusesData.isNotEmpty &&
                        transferStatusesData.first.isAmount == 1);

            if (mounted) {
              setState(() {
                showAmountForMain = mainHasAmount;
                showAmountForSecondary = false;
                showTransferStatus = transferStatusesData.isNotEmpty &&
                    transferStatusesData.first.isTransferStatus == 1;
                showTime = transferStatusesData.isNotEmpty &&
                    transferStatusesData.first.isTime == 1;
                showDate = transferStatusesData.isNotEmpty &&
                    transferStatusesData.first.isShowFollowupDate == 1;
                showTransfer = transferStatusesData.isNotEmpty &&
                    transferStatusesData.first.isTransfer == 1;
                _filteredTransferStatuses = transferStatusesData.isNotEmpty
                    ? transferStatusesData.first.transferStatuses
                            ?.map((s) => SearchLeadStatusModel(
                                  statusId: s.subStatusId,
                                  statusName: s.subStatusName,
                                ))
                            .toList() ??
                        []
                    : [];
              });
            }

            if (transferStatusesData.isNotEmpty &&
                transferStatusesData.first.departmentId != null &&
                transferStatusesData.first.departmentId != 0) {
              defaultDeptId = transferStatusesData.first.departmentId!;
              defaultDeptName = transferStatusesData.first.departmentName ?? '';
            } else if (firstStatus.departmentId != null &&
                firstStatus.departmentId != 0) {
              defaultDeptId = firstStatus.departmentId!;
              defaultDeptName = firstStatus.departmentName ?? '';
            }
          }
        } else {
          dropDownProvider.setSelectedFollowUPId(0);
          leadProvider.followUpStatusController.clear();
        }

        // Populate defaults
        leadProvider.branchController.text = leadProvider.loginBranchName;
        leadProvider.departmentController.text = defaultDeptName;
        leadProvider.followUpDateController.text =
            DateFormat('dd MMM yyyy').format(DateTime.now());

        settingsProvider.selectedBranchId = leadProvider.loginBranchId;
        settingsProvider.setSelectedDepartmentId(defaultDeptId);

        // Filter staff by department and branch
        await dropDownProvider.fetchStaffByDepartment(
          context: context,
          branchId: leadProvider.loginBranchId,
          departmentId: defaultDeptId,
        );

        // Set inside value in assigned staff dropdown
        if (dropDownProvider.filteredStaffData
            .any((s) => s.userDetailsId == leadProvider.loginUserId)) {
          dropDownProvider.setSelectedUserId(leadProvider.loginUserId);
          leadProvider.searchUserController.text = leadProvider.loginUserName;
        } else if (dropDownProvider.filteredStaffData.isNotEmpty) {
          final firstStaff = dropDownProvider.filteredStaffData.first;
          dropDownProvider.setSelectedUserId(firstStaff.userDetailsId);
          leadProvider.searchUserController.text = firstStaff.userDetailsName;
        } else {
          dropDownProvider.setSelectedUserId(0);
          leadProvider.searchUserController.clear();
        }

        //default source category
        int? selectedSourceId;
        if (settingsProvider.searchSourceCategory.isNotEmpty) {
          selectedSourceId =
              settingsProvider.searchSourceCategory.first.sourceId;
        }

        if (selectedSourceId != null) {
          dropDownProvider.setSourceCategoryId(selectedSourceId);
          final selectedItem = settingsProvider.searchSourceCategory
              .firstWhere((source) => source.sourceId == selectedSourceId);
          leadProvider.sourceCategoryController.text = selectedItem.sourceName;

          dropDownProvider.updateEnquiryForName(0, '');
          leadProvider.enquiryForController.clear();

          dropDownProvider.filterEnquiryForByCategory(selectedSourceId);
        }

        //default enquiry for
        int? defaultEnquiryForId;
        if (dropDownProvider.filteredEnquiryForData.isNotEmpty) {
          defaultEnquiryForId =
              dropDownProvider.filteredEnquiryForData.first.enquiryForId;
        }

        if (defaultEnquiryForId != null) {
          final selectedEnquiryFor = dropDownProvider.filteredEnquiryForData
              .firstWhere((task) => task.enquiryForId == defaultEnquiryForId);
          dropDownProvider.updateEnquiryForName(
              defaultEnquiryForId, selectedEnquiryFor.enquiryForName);
          leadProvider.clearCustomFieldEnquiryFor();
          leadProvider.getCustomFieldsByEnquiryForId(
            context,
            leadId: widget.isEdit ? (leadProvider.customerId ?? 0) : 0,
            enquiryForId: defaultEnquiryForId,
            departmentId: settingsProvider.selectedDepartmentId,
          );
        }
      }
      // dropDownProvider.getLocations(context);

      if (widget.isEdit &&
          settingsProvider.selectedDepartmentId != null &&
          settingsProvider.selectedDepartmentId != 0 &&
          leadProvider.customerId != null &&
          leadProvider.customerId != 0) {
        dropDownProvider.fetchAndSetAssignedUser(
          context: context,
          leadId: leadProvider.customerId.toString(),
          branchId: settingsProvider.selectedBranchId,
          departmentId: settingsProvider.selectedDepartmentId,
          leadProvider: leadProvider,
        );
      }
      // widgetBuilder = CustomFieldWidgetBuilder(context);
    });
  }

  @override
  void dispose() {
    _leadNameFocusNode.dispose();
    _onDrawerClosed(context);
    super.dispose();
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leadProvider = context.watch<LeadsProvider>();

    final settingsProvider = context.watch<SettingsProvider>();
    print(leadProvider.enquirySourceController.text);

    return BlocBuilder<DropDownProvider, int>(
      builder: (context, _) {
final dropDownProvider = context.read<DropDownProvider>();
        return Actions(
          actions: <Type, Action<Intent>>{
            DismissIntent: DoNothingAction(),
          },
          child: Dialog(
            insetPadding: EdgeInsets.zero,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              color: const Color(0xFFF8FAFC),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 12.0),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                _onDrawerClosed(context);
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              widget.isEdit
                                  ? 'Edit Lead details'
                                  : 'Add New Lead',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF0F172A),
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (!widget.isEdit ||
                            (settingsProvider.menuIsEditMap[3] == 1))
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 11),
                            ),
                            onPressed: _isProcessingClick
                                ? null
                                : () {
                                    print('Lead save');
                                    _saveLead();
                                  },
                            child: Text(
                              'Save',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 18.0),
                      children: [
                        //basic
                        _buildSectionCard(
                          child: ExpansionTile(
                            key: _basicDetailsKey,
                            shape: const RoundedRectangleBorder(
                              side: BorderSide.none,
                            ),
                            collapsedShape: const RoundedRectangleBorder(
                              side: BorderSide.none,
                            ),
                            title: Text(
                              'Basic details',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF1E293B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            iconColor: AppColors.primaryBlue,
                            collapsedIconColor: const Color(0xFF64748B),
                            tilePadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 4),
                            childrenPadding:
                                const EdgeInsets.fromLTRB(20, 4, 20, 20),
                            initiallyExpanded: true,
                            children: [
                              const SizedBox(height: 8),
                            ...(() {
                              List<Widget> fields = [
                                // 1. Lead Name
                                Expanded(
                                  child: CustomTextField(
                                    height: 54,
                                    borderRadius: 8,
                                    borderColor: const Color(0xFFE2E8F0),
                                    focusedBorderColor: AppColors.primaryBlue,
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 14, horizontal: 14),
                                    controller:
                                        leadProvider.leadNameController,
                                    hintText:
                                        settingsProvider.leadNameLabel,
                                    labelText: '',
                                    focusNode: _leadNameFocusNode,
                                    showError: dropDownProvider
                                            .showValidation &&
                                        !_isFieldValid(leadProvider
                                            .leadNameController.text),
                                  ),
                                ),
                                // 2. Mobile No
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: ValueListenableBuilder<
                                            TextEditingValue>(
                                          valueListenable: leadProvider
                                              .contactNoController,
                                          builder: (context, value, child) {
                                            final isValid =
                                                value.text.length == 10;
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                CustomTextField(
                                                  controller: leadProvider
                                                      .contactNoController,
                                                  keyboardType:
                                                      TextInputType.phone,
                                                  inputFormatters: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly,
                                                    if (validatePhone)
                                                      LengthLimitingTextInputFormatter(
                                                          10),
                                                  ],
                                                  hintText: 'Mobile No*',
                                                  labelText: '',
                                                  height: 54,
                                                  borderRadius: 8,
                                                  borderColor:
                                                      const Color(0xFFE2E8F0),
                                                  focusedBorderColor:
                                                      AppColors.primaryBlue,
                                                  contentPadding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          vertical: 14,
                                                          horizontal: 14),
                                                  showError: _fieldErrors
                                                      .containsKey('mobile'),
                                                  onChanged: (_) =>
                                                      _clearFieldError(
                                                          'mobile'),
                                                  suffixIcon: validatePhone
                                                      ? Icon(
                                                          isValid
                                                              ? Icons
                                                                  .check_circle
                                                              : Icons.cancel,
                                                          color: isValid
                                                              ? Colors.green
                                                              : Colors.red,
                                                        )
                                                      : null,
                                                ),
                                                _buildFieldError('mobile'),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      SizedBox(
                                        width: 36,
                                        child: Center(
                                          child: Tooltip(
                                            message:
                                                "Enable to validate phone number",
                                            child: Checkbox(
                                              value: validatePhone,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              side: const BorderSide(
                                                color: Color(0xFFCBD5E1),
                                                width: 1.4,
                                              ),
                                              onChanged: (checked) {
                                                setState(() {
                                                  validatePhone =
                                                      checked ?? false;
                                                });
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (settingsProvider.estaNewLeadPosition == 1)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider.cityController,
                                      hintText: 'Place',
                                      labelText: '',
                                    ),
                                  ),
                                // 11. Enquiry Source
                                Expanded(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CommonDropdown<int>(
                                              hintText:
                                                  'Enquiry Source${settingsProvider.enquirySourceMandatory == 1 ? '*' : ''}',
                                              borderRadius: 8,
                                              borderColor:
                                                  const Color(0xFFE2E8F0),
                                              focusedBorderColor:
                                                  AppColors.primaryBlue,
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                      horizontal: 14),
                                              items: dropDownProvider
                                                  .enquiryData
                                                  .map((source) =>
                                                      DropdownItem<int>(
                                                        id: source
                                                            .enquirySourceId,
                                                        name: source
                                                                .enquirySourceName ??
                                                            '',
                                                      ))
                                                  .toList(),
                                              controller: leadProvider
                                                  .enquirySourceController,
                                              showError:
                                                  _fieldErrors.containsKey(
                                                      'enquirySource'),
                                              onItemSelected: (selectedId) {
                                                _clearFieldError(
                                                    'enquirySource');
                                                dropDownProvider
                                                    .setSelectedEnquirySourceId(
                                                        selectedId);
                                                final selectedItem =
                                                    dropDownProvider
                                                        .enquiryData
                                                        .firstWhere((source) =>
                                                            source
                                                                .enquirySourceId ==
                                                            selectedId);
                                                leadProvider
                                                    .enquirySourceController
                                                    .text = selectedItem
                                                        .enquirySourceName ??
                                                    '';
                                              },
                                              selectedValue: dropDownProvider
                                                  .selectedEnquirySourceId,
                                            ),
                                            _buildFieldError('enquirySource'),
                                          ],
                                        ),
                                      ),
                                      if (settingsProvider
                                              .enquirySourceAddAtNewLead ==
                                          1)
                                        SizedBox(
                                          width: 40,
                                          child: IconButton(
                                            tooltip: "Add Enquiry Source",
                                            icon: Icon(Icons.add_circle,
                                                color: AppColors.primaryViolet),
                                            onPressed: () {
                                              showDialog(
                                                barrierDismissible: false,
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return const AddEnquirySource(
                                                    editId: '0',
                                                    isEdit: false,
                                                    status: '',
                                                  );
                                                },
                                              ).then((value) {
                                                if (context.mounted) {
                                                  dropDownProvider
                                                      .getEnquirySource(
                                                          context);
                                                }
                                              });
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                // 7. Reference Name
                                if (settingsProvider.leadCreationChanges != 1 &&
                                    settingsProvider.menuIsViewMap[201] == 1 &&
                                    settingsProvider
                                            .referenceNameAfterEnquiryFor !=
                                        1)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider
                                          .referenceNameController,
                                      hintText: 'Reference Name',
                                      labelText: '',
                                      showError: dropDownProvider
                                              .showValidation &&
                                          !_isFieldValid(leadProvider
                                              .referenceNameController
                                              .text),
                                    ),
                                  ),
                                // 3. Consumer Name
                                if (settingsProvider.consumerNameMandatory ==
                                        1 &&
                                    settingsProvider.menuIsViewMap[149] == 1)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider
                                          .consumerNameController,
                                      hintText: leadProvider
                                          .getConsumerNameCaption(),
                                      labelText: '',
                                    ),
                                  ),
                                // Consumer No
                                if (settingsProvider.consumerNoInLeadPage == 1)
                                  Expanded(
                                    child: CustomTextField(
                                      readOnly: false,
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider
                                          .consumerNoController,
                                      hintText: 'Consumer no',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter
                                            .digitsOnly
                                      ],
                                    ),
                                  ),
                                // 4. Consumer Contact No
                                if (settingsProvider
                                            .consumerContactNoMandatory ==
                                        1 &&
                                    settingsProvider.menuIsViewMap[204] == 1)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider
                                          .consumerContactNoController,
                                      hintText: leadProvider
                                          .getConsumerNoCaption(),
                                      labelText: '',
                                      keyboardType: TextInputType.phone,
                                      inputFormatters: [
                                        FilteringTextInputFormatter
                                            .digitsOnly,
                                      ],
                                    ),
                                  ),
                                // 5. District
                                if (settingsProvider
                                        .companyDetails.isNotEmpty &&
                                    settingsProvider.companyDetails[0]
                                            .districtCityMandatory ==
                                        1)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CommonDropdown<int>(
                                          hintText: 'District*',
                                          borderRadius: 8,
                                          borderColor:
                                              const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          items: dropDownProvider
                                              .districtList
                                              .map((status) =>
                                                  DropdownItem<int>(
                                                    id: status
                                                            .districtId ??
                                                        0,
                                                    name: status
                                                            .districtName ??
                                                        '',
                                                  ))
                                              .toList(),
                                          controller: leadProvider
                                              .districtController,
                                          onItemSelected:
                                              (int? newValue) {
                                            _clearFieldError(
                                                'district');
                                            if (newValue != null) {
                                              final selectedEnquiryFor =
                                                  dropDownProvider
                                                      .districtList
                                                      .firstWhere((task) =>
                                                          task.districtId ==
                                                          newValue);
                                              dropDownProvider
                                                  .updateDistrict(
                                                      newValue,
                                                      selectedEnquiryFor
                                                              .districtName ??
                                                          '');
                                            }
                                          },
                                          selectedValue: dropDownProvider
                                                          .selectedDistrictId !=
                                                      null &&
                                                  dropDownProvider
                                                      .districtList
                                                      .any((item) =>
                                                          item.districtId ==
                                                          dropDownProvider
                                                              .selectedDistrictId)
                                              ? dropDownProvider
                                                  .selectedDistrictId
                                              : null,
                                          showError: _fieldErrors
                                                  .containsKey(
                                                      'district') ||
                                              (dropDownProvider
                                                      .showValidation &&
                                                  dropDownProvider
                                                          .selectedDistrictId ==
                                                      null),
                                        ),
                                        _buildFieldError('district'),
                                      ],
                                    ),
                                  ),
                                // 6. City
                                if (settingsProvider
                                        .companyDetails.isNotEmpty &&
                                    settingsProvider.companyDetails[0]
                                            .districtCityMandatory ==
                                        1 &&
                                    settingsProvider.menuIsViewMap[146] == 1)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CustomTextField(
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor:
                                              const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .cityController,
                                          hintText: 'Place*',
                                          labelText: '',
                                          onChanged: (_) =>
                                              _clearFieldError('place'),
                                          showError: _fieldErrors
                                                  .containsKey(
                                                      'place') ||
                                              (dropDownProvider
                                                      .showValidation &&
                                                  !_isFieldValid(
                                                      leadProvider
                                                          .cityController
                                                          .text)),
                                        ),
                                        _buildFieldError('place'),
                                      ],
                                    ),
                                  ),
                                // 8. Priority
                                if (settingsProvider.leadCreationChanges != 1 &&
                                    settingsProvider.menuIsViewMap[197] == 1)
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Priority',
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      items: settingsProvider.priorities
                                          .map((source) =>
                                              DropdownItem<int>(
                                                id: source.priorityId,
                                                name:
                                                    source.priorityName,
                                              ))
                                          .toList(),
                                      controller: leadProvider
                                          .priorityNameController,
                                      onItemSelected: (selectedId) {
                                        leadProvider.priorityId =
                                            selectedId;
                                        final selectedItem =
                                            settingsProvider.priorities
                                                .firstWhere((source) =>
                                                    source.priorityId ==
                                                    selectedId);
                                        leadProvider
                                                .priorityNameController
                                                .text =
                                            selectedItem.priorityName;
                                      },
                                      selectedValue:
                                          leadProvider.priorityId,
                                    ),
                                  ),
                                // 9. Location
                                if (settingsProvider.menuIsViewMap[207] == 1)
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Location',
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      items: dropDownProvider
                                          .locationList
                                          .map((loc) =>
                                              DropdownItem<int>(
                                                id: loc.locationId,
                                                name: loc.locationName,
                                              ))
                                          .toList(),
                                      onItemSelected: (selectedId) {
                                        dropDownProvider
                                                .selectedLocationId =
                                            selectedId;
                                      },
                                      selectedValue: dropDownProvider
                                          .selectedLocationId,
                                    ),
                                  ),
                                // 10. Source
                                if (settingsProvider.menuIsViewMap[202] == 1 &&
                                    settingsProvider.leadCreationChanges != 1)
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Source',
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      items: settingsProvider
                                          .searchSourceCategory
                                          .map((source) =>
                                              DropdownItem<int>(
                                                id: source.sourceId,
                                                name:
                                                    source.sourceName ??
                                                        '',
                                              ))
                                          .toList(),
                                      controller: leadProvider
                                          .sourceCategoryController,
                                      onItemSelected: (selectedId) {
                                        dropDownProvider
                                            .setSourceCategoryId(
                                                selectedId);
                                        final selectedItem =
                                            settingsProvider
                                                .searchSourceCategory
                                                .firstWhere((source) =>
                                                    source.sourceId ==
                                                    selectedId);
                                        leadProvider
                                            .sourceCategoryController
                                            .text = selectedItem
                                                .sourceName ??
                                            '';
                                        dropDownProvider
                                            .updateEnquiryForName(
                                                0, '');
                                        leadProvider
                                            .enquiryForController
                                            .clear();
                                        dropDownProvider
                                            .filterEnquiryForByCategory(
                                                selectedId);
                                      },
                                      selectedValue: dropDownProvider
                                          .selectedSourceId,
                                    ),
                                  ),
                                // 12. Enquiry For
                                if (settingsProvider.menuIsViewMap[203] == 1)
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CommonDropdown<int>(
                                                isMultiLine: true,
                                                hintText:
                                                    'Enquiry For${settingsProvider.enquiryForMandatory == 1 ? '*' : ''}',
                                                borderRadius: 8,
                                                borderColor:
                                                    const Color(0xFFE2E8F0),
                                                focusedBorderColor:
                                                    AppColors.primaryBlue,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 14),
                                                enabled: dropDownProvider
                                                        .selectedSourceId !=
                                                    null,
                                                items: (() {
                                                  return dropDownProvider
                                                      .filteredEnquiryForData
                                                      .map((status) =>
                                                          DropdownItem<int>(
                                                            id: status
                                                                .enquiryForId,
                                                            name: status
                                                                .enquiryForName,
                                                          ))
                                                      .toList();
                                                })(),
                                                controller: leadProvider
                                                    .enquiryForController,
                                                showError:
                                                    _fieldErrors.containsKey(
                                                        'enquiryFor'),
                                                onItemSelected:
                                                    (int? newValue) {
                                                  _clearFieldError(
                                                      'enquiryFor');
                                                  if (newValue != null) {
                                                    final selectedEnquiryFor =
                                                        dropDownProvider
                                                            .filteredEnquiryForData
                                                            .firstWhere((task) =>
                                                                task.enquiryForId ==
                                                                newValue);
                                                    dropDownProvider
                                                        .updateEnquiryForName(
                                                            newValue,
                                                            selectedEnquiryFor
                                                                .enquiryForName);
                                                    leadProvider
                                                        .clearCustomFieldEnquiryFor();
                                                    leadProvider
                                                        .getCustomFieldsByEnquiryForId(
                                                      context,
                                                      leadId: widget.isEdit
                                                          ? (leadProvider
                                                                  .customerId ??
                                                              0)
                                                          : 0,
                                                      enquiryForId: newValue,
                                                      departmentId:
                                                          settingsProvider
                                                              .selectedDepartmentId,
                                                    );
                                                  }
                                                },
                                                selectedValue:
                                                    dropDownProvider
                                                        .selectedEnquiryForId,
                                              ),
                                              _buildFieldError('enquiryFor'),
                                            ],
                                          ),
                                        ),
                                        if (settingsProvider
                                                .enquirySourceAddAtNewLead ==
                                            1)
                                          SizedBox(
                                            width: 40,
                                            child: IconButton(
                                              tooltip: "Add Enquiry For",
                                              icon: Icon(Icons.add_circle,
                                                  color: AppColors.primaryViolet),
                                              onPressed: () {
                                                showDialog(
                                                  barrierDismissible: false,
                                                  context: context,
                                                  builder:
                                                      (BuildContext context) {
                                                    return const AddEnquiryFor(
                                                      editId: '0',
                                                      isEdit: false,
                                                      sourceId: '0',
                                                      sourceName: '',
                                                      status: '',
                                                      data: null,
                                                    );
                                                  },
                                                ).then((value) async {
                                                  if (context.mounted) {
                                                    await dropDownProvider
                                                        .getEnquiryFor(context);
                                                    dropDownProvider
                                                        .filterEnquiryForByCategory(
                                                            dropDownProvider
                                                                    .selectedSourceId ??
                                                                0);
                                                  }
                                                });
                                              },
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                // 13. Reference Name 2
                                if ((settingsProvider.leadCreationChanges ==
                                            1 ||
                                        settingsProvider
                                                .referenceNameAfterEnquiryFor ==
                                            1) &&
                                    settingsProvider.menuIsViewMap[201] == 1)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider
                                          .referenceNameController,
                                      hintText: 'Reference Name',
                                      labelText: '',
                                      showError: dropDownProvider
                                              .showValidation &&
                                          !_isFieldValid(leadProvider
                                              .referenceNameController
                                              .text),
                                    ),
                                  ),
                                // 13. Customer Reference
                                if (settingsProvider.menuIsViewMap[247] == 1)
                                  Expanded(
                                    child: _CustomerReferenceField(
                                      controller: leadProvider.customerReferenceController,
                                      onSelected: (id, name) {
                                        leadProvider.selectedCustomerReferenceId = id;
                                        leadProvider.customerReferenceController.text = name;
                                      },
                                    ),
                                  ),
                              ];

                              List<Widget> rows = [];
                              for (int i = 0; i < fields.length; i += 3) {
                                rows.add(
                                  ResponsiveRow(
                                    children: [
                                      fields[i],
                                      if (i + 1 < fields.length)
                                        fields[i + 1]
                                      else
                                        const Expanded(child: SizedBox()),
                                      if (i + 2 < fields.length)
                                        fields[i + 2]
                                      else
                                        const Expanded(child: SizedBox()),
                                    ],
                                  ),
                                );
                                rows.add(const SizedBox(height: 12));
                              }
                              return rows;
                            })(),
                            if (!settingsProvider.isJbMoreInfoEnabled)
                              _buildEnquiryCustomFields(
                                  leadProvider, dropDownProvider),                          ],
                        ),
                        ),
                        //address
                        if (settingsProvider.menuIsViewMap[205] == 1)
                          _buildSectionCard(
                            child: ExpansionTile(
                              key: _addressKey,
                              shape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              collapsedShape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              title: Text(
                                'Address',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              iconColor: AppColors.primaryBlue,
                              collapsedIconColor: const Color(0xFF64748B),
                              tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 4),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              initiallyExpanded:
                                  settingsProvider.expandAddressSection,
                              children: [
                                const SizedBox(height: 8),
                              ...(() {
                                List<Widget> fields = [
                                  // 1. Address
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller:
                                          leadProvider.addressController,
                                      hintText: 'Address',
                                      labelText: '',
                                      showError:
                                          dropDownProvider.showValidation &&
                                              !_isFieldValid(leadProvider
                                                  .addressController.text),
                                    ),
                                  ),
                                  // 2. Post Office
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller:
                                          leadProvider.postOfficeController,
                                      hintText: 'Post Office',
                                      labelText: '',
                                    ),
                                  ),
                                  // 3. Place (fetch from Customer Basic)
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller: leadProvider.cityController,
                                      hintText: 'Place',
                                      labelText: '',
                                    ),
                                  ),
                                  // 4. Landmark
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller:
                                          leadProvider.landmarkController,
                                      hintText: 'Landmark',
                                      labelText: '',
                                    ),
                                  ),
                                  // 5. Pin Code
                                  Expanded(
                                    child: CustomTextField(
                                      height: 54,
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      controller:
                                          leadProvider.pincodeController,
                                      hintText: 'Pincode',
                                      labelText: '',
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      showError:
                                          dropDownProvider.showValidation &&
                                              !_isFieldValid(leadProvider
                                                  .pincodeController.text),
                                    ),
                                  ),
                                  // 6. District
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'District',
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      items: dropDownProvider.districtList
                                          .map((status) => DropdownItem<int>(
                                                id: status.districtId ?? 0,
                                                name:
                                                    status.districtName ?? '',
                                              ))
                                          .toList(),
                                      controller:
                                          leadProvider.districtController,
                                      onItemSelected: (int? newValue) {
                                        if (newValue != null) {
                                          final selectedEnquiryFor =
                                              dropDownProvider.districtList
                                                  .firstWhere((task) =>
                                                      task.districtId ==
                                                      newValue);
                                          dropDownProvider.updateDistrict(
                                              newValue,
                                              selectedEnquiryFor
                                                      .districtName ??
                                                  '');
                                        }
                                      },
                                      selectedValue: dropDownProvider
                                                      .selectedDistrictId !=
                                                  null &&
                                              dropDownProvider.districtList
                                                  .any((item) =>
                                                      item.districtId ==
                                                      dropDownProvider
                                                          .selectedDistrictId)
                                          ? dropDownProvider
                                              .selectedDistrictId
                                          : null,
                                    ),
                                  ),
                                  // 7. State
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'State',
                                      borderRadius: 8,
                                      borderColor: const Color(0xFFE2E8F0),
                                      focusedBorderColor: AppColors.primaryBlue,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 14),
                                      items: dropDownProvider.stateList
                                          .map((status) => DropdownItem<int>(
                                                id: status.stateId ?? 0,
                                                name: status.stateName ?? '',
                                              ))
                                          .toList(),
                                      controller:
                                          leadProvider.stateController,
                                      onItemSelected: (int? newValue) {
                                        if (newValue != null) {
                                          final selectedState =
                                              dropDownProvider.stateList
                                                  .firstWhere((task) =>
                                                      task.stateId == newValue);
                                          dropDownProvider.updateState(
                                              newValue,
                                              selectedState.stateName ?? '');
                                          leadProvider.stateController.text =
                                              selectedState.stateName ?? '';
                                        }
                                      },
                                      selectedValue: dropDownProvider
                                                      .selectedStateId !=
                                                  null &&
                                              dropDownProvider.stateList
                                                  .any((item) =>
                                                      item.stateId ==
                                                      dropDownProvider
                                                          .selectedStateId)
                                          ? dropDownProvider
                                              .selectedStateId
                                          : null,
                                      showError:
                                          dropDownProvider.showValidation &&
                                              !_isFieldValid(leadProvider
                                                  .stateController.text),
                                    ),
                                  ),
                                  // 8. Map Link
                                  if (settingsProvider.menuIsViewMap[160] == 1)
                                    Expanded(
                                      child: Stack(
                                        alignment: Alignment.centerRight,
                                        children: [
                                          CustomTextField(
                                            height: 54,
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            controller: leadProvider
                                                .mapLinkController,
                                            hintText: 'Map link',
                                            labelText: 'Select map link',
                                            onChanged: (value) {
                                              leadProvider
                                                  .extractCoordinates();
                                            },
                                            showError: dropDownProvider
                                                    .showValidation &&
                                                !_isFieldValid(leadProvider
                                                    .mapLinkController.text),
                                          ),
                                          Positioned(
                                            right: 8,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                PopupMenuButton<String>(
                                                  icon: const Icon(
                                                      Icons
                                                          .keyboard_arrow_down_rounded,
                                                      size: 18,
                                                      color: Color(0xFF475569)),
                                                  onSelected: (String value) {
                                                    if (value == 'current') {
                                                      leadProvider
                                                          .useCurrentLocation();
                                                    } else if (value ==
                                                        'custom') {
                                                      leadProvider
                                                          .mapLinkController
                                                          .text = '';
                                                      leadProvider
                                                          .latitudeController
                                                          .text = '';
                                                      leadProvider
                                                          .longitudeController
                                                          .text = '';
                                                      leadProvider
                                                          .extractCoordinates();
                                                    }
                                                  },
                                                  itemBuilder: (BuildContext
                                                          context) =>
                                                      <PopupMenuEntry<String>>[
                                                    const PopupMenuItem<String>(
                                                      value: 'current',
                                                      child: Text(
                                                          'Use current location'),
                                                    ),
                                                    const PopupMenuItem<String>(
                                                      value: 'custom',
                                                      child: Text(
                                                          'Custom entry'),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  // 9. Latitude
                                  if (settingsProvider.menuIsViewMap[158] == 1)
                                    Expanded(
                                      child: CustomTextField(
                                        height: 54,
                                        borderRadius: 8,
                                        borderColor: const Color(0xFFE2E8F0),
                                        focusedBorderColor:
                                            AppColors.primaryBlue,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 14, horizontal: 14),
                                        controller:
                                            leadProvider.latitudeController,
                                        hintText: 'Latitude',
                                        labelText: '',
                                      ),
                                    ),
                                  // 10. Longitude
                                  if (settingsProvider.menuIsViewMap[159] == 1)
                                    Expanded(
                                      child: CustomTextField(
                                        height: 54,
                                        borderRadius: 8,
                                        borderColor: const Color(0xFFE2E8F0),
                                        focusedBorderColor:
                                            AppColors.primaryBlue,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                vertical: 14, horizontal: 14),
                                        controller:
                                            leadProvider.longitudeController,
                                        hintText: 'Longitude',
                                        labelText: '',
                                      ),
                                    ),
                                ];

                                List<Widget> rows = [];
                                for (int i = 0; i < fields.length; i += 3) {
                                  rows.add(
                                    ResponsiveRow(
                                      children: [
                                        fields[i],
                                        if (i + 1 < fields.length)
                                          fields[i + 1]
                                        else
                                          const Expanded(child: SizedBox()),
                                        if (i + 2 < fields.length)
                                          fields[i + 2]
                                        else
                                          const Expanded(child: SizedBox()),
                                      ],
                                    ),
                                  );
                                  rows.add(const SizedBox(height: 12));
                                }
                                return rows;
                              })(),
                            ],
                          ),
                        ),

                        // Project Details
                        if (settingsProvider.menuIsViewMap[248] == 1)
                          _buildSectionCard(
                            child: ExpansionTile(
                              key: _projectDetailsKey,
                              shape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              collapsedShape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              title: Text(
                                'Project Details',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              iconColor: AppColors.primaryBlue,
                              collapsedIconColor: const Color(0xFF64748B),
                              tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 4),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              initiallyExpanded: false,
                              children: [
                                const SizedBox(height: 8),
                                ...(() {
                                  List<Widget> fields = [
                                    // 1. Commission
                                    if (settingsProvider.menuIsViewMap[199] == 1)
                                      Expanded(
                                        child: CustomTextField(
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .commissionController,
                                          hintText: 'Commission',
                                          labelText: '',
                                          keyboardType:
                                              TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                        ),
                                      ),
                                    // 2. Total Project Cost
                                    if (settingsProvider.menuIsViewMap[198] == 1)
                                      Expanded(
                                        child: CustomTextField(
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .projectCostController,
                                          hintText: 'Total Project Cost',
                                          labelText: '',
                                          keyboardType:
                                              TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                        ),
                                      ),
                                    // 3. Subsidy Amount
                                    if (settingsProvider.menuIsViewMap[200] == 1)
                                      Expanded(
                                        child: CustomTextField(
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .leadSubsidyController,
                                          hintText: 'Subsidy Amount',
                                          labelText: '',
                                          showError: dropDownProvider
                                                  .showValidation &&
                                              !_isFieldValid(leadProvider
                                                  .leadSubsidyController
                                                  .text),
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .allow(RegExp(
                                                    r'^\d+\.?\d{0,2}')),
                                          ],
                                        ),
                                      ),
                                  ];

                                  List<Widget> rows = [];
                                  for (int i = 0; i < fields.length; i += 3) {
                                    rows.add(
                                      ResponsiveRow(
                                        children: [
                                          fields[i],
                                          if (i + 1 < fields.length)
                                            fields[i + 1]
                                          else
                                            const Expanded(child: SizedBox()),
                                          if (i + 2 < fields.length)
                                            fields[i + 2]
                                          else
                                            const Expanded(child: SizedBox()),
                                        ],
                                      ),
                                    );
                                    rows.add(const SizedBox(height: 12));
                                  }
                                  return rows;
                                })(),
                              ],
                            ),
                          ),

                        //invertor and panel
                        if (false) // settingsProvider.menuIsViewMap[33] == 1
                          // ignore: dead_code
                          ExpansionTile(
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                            title: Text(
                              'Inverter and Panel Details',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.textGrey3,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            tilePadding: EdgeInsets.zero,
                            initiallyExpanded: false,
                            children: [
                              // const Text('Invertor Details'),
                              // const SizedBox(
                              //   height: 10,
                              // ),
                              ResponsiveRow(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Inverter Type',
                                      items: leadProvider
                                          .leadDropdownData!.inverterType
                                          .map((status) => DropdownItem<int>(
                                                id: status.inverterTypeId,
                                                name: status.inverterTypeName,
                                              ))
                                          .toList(),
                                      controller:
                                          leadProvider.inverterTypeController,
                                      onItemSelected: (selectedId) {
                                        leadProvider.setInverterId(selectedId);
                                        final selectedItem = leadProvider
                                            .leadDropdownData!.inverterType
                                            .firstWhere(
                                          (status) =>
                                              status.inverterTypeId ==
                                              selectedId,
                                        );
                                        leadProvider
                                                .inverterTypeController.text =
                                            selectedItem.inverterTypeName;
                                      },
                                      selectedValue:
                                          leadProvider.selectedInverterId,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CustomTextField(
                                      height: 90,
                                      controller: leadProvider
                                          .invertorCapacityController,
                                      hintText: 'Inverter Capacity',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Panel Brand',
                                      items: (leadProvider.leadDropdownData
                                                  ?.panelType ??
                                              [])
                                          .map((status) => DropdownItem<int>(
                                                id: status.panelTypeId,
                                                name: status.panelTypeName,
                                              ))
                                          .toList(),
                                      controller:
                                          leadProvider.panelBrandController,
                                      onItemSelected: (selectedId) {
                                        leadProvider.setPanelId(selectedId);
                                        final selectedItem = leadProvider
                                            .leadDropdownData!.panelType
                                            .firstWhere(
                                          (status) =>
                                              status.panelTypeId == selectedId,
                                        );
                                        leadProvider.panelBrandController.text =
                                            selectedItem.panelTypeName ?? '';
                                      },
                                      selectedValue:
                                          leadProvider.selectedPanelId,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),
                              ResponsiveRow(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      height: 90,
                                      controller:
                                          leadProvider.panelCapacityController,
                                      hintText: 'Panel Capacity (in kW)',
                                      labelText: '',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: CommonDropdown<int>(
                                      hintText: 'Panel Phase',
                                      items: (leadProvider
                                                  .leadDropdownData?.phase ??
                                              [])
                                          .map((status) => DropdownItem<int>(
                                                id: status.phaseId,
                                                name: status.phaseName,
                                              ))
                                          .toList(),
                                      controller:
                                          leadProvider.panelPhaseController,
                                      onItemSelected: (selectedId) {
                                        leadProvider.setPhaseId(selectedId);
                                        final selectedItem = leadProvider
                                            .leadDropdownData!.phase
                                            .firstWhere(
                                          (status) =>
                                              status.phaseId == selectedId,
                                        );
                                        leadProvider.panelPhaseController.text =
                                            selectedItem.phaseName;
                                      },
                                      selectedValue:
                                          leadProvider.selectedPhaseId,
                                    ),
                                  ),
                                  const Spacer()
                                ],
                              ),
                            ],
                          ),

                        // consumer details
                        if (settingsProvider.menuIsViewMap[206] == 1)
                          _buildSectionCard(
                            child: ExpansionTile(
                              shape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              collapsedShape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              title: Text(
                                'Additional details',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              iconColor: AppColors.primaryBlue,
                              collapsedIconColor: const Color(0xFF64748B),
                              tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 4),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              initiallyExpanded: false,
                              // leadProvider.consumerNoController.text.isEmpty
                              //     ? false
                              //     : true,
                              children: [
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8.0),
                                        child: CustomTextField(
                                          readOnly: false,
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .electricalSectionController,
                                          hintText: 'Electrical Section',
                                          labelText: '',
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0),
                                        child: CustomTextField(
                                          readOnly: false,
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .connectedLoadController,
                                          hintText: 'Connected load',
                                          labelText: '',
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Row 2: REP, Lead By, Work Type
                                Row(
                                  children: [
                                    if (settingsProvider.menuIsViewMap[271] ==
                                        1)
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8.0),
                                          child: CustomTextField(
                                            readOnly: false,
                                            height: 54,
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            controller:
                                                leadProvider.repController,
                                            hintText: 'REP',
                                            labelText: '',
                                          ),
                                        ),
                                      ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0),
                                        child: CustomTextField(
                                          readOnly: false,
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller:
                                              leadProvider.leadByController,
                                          hintText: 'Lead By',
                                          labelText: '',
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: CommonDropdown<int>(
                                          hintText: 'Work Type',
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          items: (leadProvider.leadDropdownData
                                                      ?.workType ??
                                                  [])
                                              .map((status) =>
                                                  DropdownItem<int>(
                                                    id: status.workTypeId,
                                                    name: status.workTypeName,
                                                  ))
                                              .toList(),
                                          controller:
                                              leadProvider.workTypeController,
                                          onItemSelected: (selectedId) {
                                            leadProvider
                                                .setWorkTypeId(selectedId);
                                            final selectedItem = leadProvider
                                                .leadDropdownData!.workType
                                                .firstWhere((status) =>
                                                    status.workTypeId ==
                                                    selectedId);
                                            leadProvider.workTypeController
                                                    .text =
                                                selectedItem.workTypeName ?? '';
                                          },
                                          selectedValue:
                                              leadProvider.selectedWorkTypeId,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Row 3: Additional Comments, Roof Type, Empty space
                                Row(
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8.0),
                                        child: CustomTextField(
                                          readOnly: false,
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller: leadProvider
                                              .additionalCommentscONTROLLER,
                                          hintText: 'Any Additional Comments',
                                          labelText: '',
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4.0),
                                        child: CommonDropdown<int>(
                                          hintText: 'Roof Type',
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          items: (leadProvider.leadDropdownData
                                                      ?.roofType ??
                                                  [])
                                              .map((status) =>
                                                  DropdownItem<int>(
                                                    id: status.roofTypeId,
                                                    name: status.roofTypeName,
                                                  ))
                                              .toList(),
                                          controller:
                                              leadProvider.roofTypeController,
                                          onItemSelected: (selectedId) {
                                            leadProvider
                                                .setRoofTypeId(selectedId);
                                            final selectedItem = leadProvider
                                                .leadDropdownData!.roofType
                                                .firstWhere((status) =>
                                                    status.roofTypeId ==
                                                    selectedId);
                                            leadProvider.roofTypeController
                                                    .text =
                                                selectedItem.roofTypeName ?? '';
                                          },
                                          selectedValue:
                                              leadProvider.selectedRoofId,
                                        ),
                                      ),
                                    ),
                                    if (settingsProvider.menuIsViewMap[272] ==
                                        1)
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 8.0),
                                          child: CustomTextField(
                                            readOnly: true,
                                            height: 54,
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            controller: leadProvider
                                                .workCompletionDateController,
                                            hintText: 'Work Completion Date',
                                            labelText: '',
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.calendar_today,
                                              size: 18),
                                          onPressed: () async {
                                            DateTime initialDate =
                                                DateTime.now();
                                            if (leadProvider
                                                .workCompletionDateController
                                                .text
                                                .isNotEmpty) {
                                              try {
                                                initialDate = DateFormat(
                                                        'dd MMM yyyy')
                                                    .parse(leadProvider
                                                        .workCompletionDateController
                                                        .text);
                                              } catch (_) {
                                                try {
                                                  initialDate = DateTime.parse(
                                                      leadProvider
                                                          .workCompletionDateController
                                                          .text);
                                                } catch (_) {}
                                              }
                                            }
                                            final DateTime? picked =
                                                await showDatePicker(
                                              context: context,
                                              initialDate: initialDate,
                                              firstDate: DateTime(2000),
                                              lastDate: DateTime(2101),
                                            );
                                            if (picked != null) {
                                              leadProvider
                                                  .workCompletionDateController
                                                  .text = DateFormat(
                                                      'dd MMM yyyy')
                                                  .format(picked);
                                              leadProvider
                                                  .installationDateController
                                                  .text = DateFormat(
                                                      'dd MMM yyyy')
                                                  .format(picked);
                                            }
                                          },
                                        ),
                                        onTap: () async {
                                          DateTime initialDate = DateTime.now();
                                          if (leadProvider
                                              .workCompletionDateController
                                              .text
                                              .isNotEmpty) {
                                            try {
                                              initialDate = DateFormat(
                                                      'dd MMM yyyy')
                                                  .parse(leadProvider
                                                      .workCompletionDateController
                                                      .text);
                                            } catch (_) {
                                              try {
                                                initialDate = DateTime.parse(
                                                    leadProvider
                                                        .workCompletionDateController
                                                        .text);
                                              } catch (_) {}
                                            }
                                          }
                                          final DateTime? picked =
                                              await showDatePicker(
                                            context: context,
                                            initialDate: initialDate,
                                            firstDate: DateTime(2000),
                                            lastDate: DateTime(2101),
                                          );
                                          if (picked != null) {
                                            leadProvider
                                                .workCompletionDateController
                                                .text = DateFormat(
                                                    'dd MMM yyyy')
                                                .format(picked);
                                            leadProvider
                                                    .installationDateController
                                                    .text =
                                                DateFormat('dd MMM yyyy')
                                                    .format(picked);
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          ),

                        // More Info
                        if (settingsProvider.isJbMoreInfoEnabled)
                          _buildSectionCard(
                            child: ExpansionTile(
                              shape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              collapsedShape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              title: Text(
                                'More Info',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              iconColor: AppColors.primaryBlue,
                              collapsedIconColor: const Color(0xFF64748B),
                              tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 4),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              initiallyExpanded: false,
                              children: [
                                const SizedBox(height: 8),
                                _buildEnquiryCustomFields(
                                    leadProvider, dropDownProvider),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),

                        //follow up
                        if (widget.isEdit == false)
                          _buildSectionCard(
                            child: ExpansionTile(
                              shape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              collapsedShape: const RoundedRectangleBorder(
                                side: BorderSide.none,
                              ),
                              title: Text(
                                'Follow-up Details',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF1E293B),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              iconColor: AppColors.primaryBlue,
                              collapsedIconColor: const Color(0xFF64748B),
                              tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 4),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              initiallyExpanded: true,
                              children: [
                                const SizedBox(height: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row 1: Follow-up Status, Secondary Status, Amount
                                    ResponsiveRow(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    CommonDropdown<int>(
                                                      hintText:
                                                          'Follow-up Status*',
                                                      borderRadius: 8,
                                                      borderColor:
                                                          const Color(0xFFE2E8F0),
                                                      focusedBorderColor:
                                                          AppColors.primaryBlue,
                                                      floatingLabelBehavior:
                                                          FloatingLabelBehavior
                                                              .always,
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              vertical: 14,
                                                              horizontal: 14),
                                                    showError: _fieldErrors
                                                        .containsKey(
                                                            'followUpStatus'),
                                                    items: dropDownProvider
                                                        .leadStatuses
                                                        .where((status) => widget
                                                                .isEdit
                                                            ? true
                                                            : status.isCreateNew ==
                                                                1)
                                                        .map((status) =>
                                                            DropdownItem<int>(
                                                              id: status
                                                                      .statusId ??
                                                                  0,
                                                              name: status
                                                                      .statusName ??
                                                                  '',
                                                            ))
                                                        .toList(),
                                                    controller: leadProvider
                                                        .followUpStatusController,
                                                    onItemSelected:
                                                        (selectedId) async {
                                                      _clearFieldError(
                                                          'followUpStatus');
                                                      dropDownProvider
                                                          .setSelectedFollowUPId(
                                                              selectedId);
                                                      leadProvider
                                                          .customFieldList
                                                          .clear();
                                                      leadProvider
                                                          .getCustomFieldsByStatusId(
                                                        context,
                                                        leadId: widget.isEdit
                                                            ? leadProvider
                                                                .customerId
                                                            : 0,
                                                        statusId: selectedId,
                                                      );

                                                      final selectedStatus = dropDownProvider
                                                          .leadStatuses
                                                          .firstWhere(
                                                              (status) =>
                                                                  status
                                                                      .statusId ==
                                                                  selectedId,
                                                              orElse: () =>
                                                                  SearchLeadStatusModel(
                                                                      statusId:
                                                                          selectedId,
                                                                      statusName:
                                                                          ''));
                                                      leadProvider
                                                          .followUpStatusController
                                                          .text = selectedStatus
                                                              .statusName ??
                                                          '';
                                                      if (selectedStatus
                                                                  .departmentId !=
                                                              null &&
                                                          selectedStatus
                                                                  .departmentId !=
                                                              0) {
                                                        settingsProvider
                                                            .setSelectedDepartmentId(
                                                                selectedStatus
                                                                        .departmentId ??
                                                                    0);
                                                        leadProvider
                                                            .departmentController
                                                            .text = selectedStatus
                                                                .departmentName ??
                                                            '';
                                                      }
                                                      if (selectedStatus
                                                                  .userId !=
                                                              null &&
                                                          selectedStatus
                                                                  .userId !=
                                                              0) {
                                                        dropDownProvider
                                                            .setSelectedUserId(
                                                                selectedStatus
                                                                        .userId ??
                                                                    0);
                                                        leadProvider
                                                            .searchUserController
                                                            .text = selectedStatus
                                                                .userName ??
                                                            '';
                                                      }
                                                      if (selectedStatus
                                                              .isShowFollowupDate ==
                                                          1) {
                                                        int durationVal =
                                                            int.tryParse(
                                                                    selectedStatus
                                                                            .statusDuration ??
                                                                        '') ??
                                                                0;
                                                        DateTime baseDate =
                                                            originalFollowUpDate ??
                                                                DateTime.now();
                                                        DateTime targetDate =
                                                            baseDate.add(Duration(
                                                                days:
                                                                    durationVal));
                                                        leadProvider
                                                            .followUpDateController
                                                            .text = DateFormat(
                                                                'dd MMM yyyy')
                                                            .format(targetDate);
                                                      } else {
                                                        leadProvider
                                                            .followUpDateController
                                                            .clear();
                                                      }

                                                      final statusData =
                                                          await settingsProvider
                                                              .getStatusById(
                                                                  context,
                                                                  selectedId
                                                                      .toString());
                                                      final transferStatusesData =
                                                          await settingsProvider
                                                              .getTransferStatusById(
                                                                  context,
                                                                  selectedId
                                                                      .toString());

                                                      bool mainHasAmount = (statusData
                                                                  .isNotEmpty &&
                                                              statusData.first
                                                                      .isAmount ==
                                                                  1) ||
                                                          (transferStatusesData
                                                                  .isNotEmpty &&
                                                              transferStatusesData
                                                                      .first
                                                                      .isAmount ==
                                                                  1);

                                                      int? statusDeptId;
                                                      String? statusDeptName;
                                                      if (transferStatusesData
                                                              .isNotEmpty &&
                                                          transferStatusesData
                                                                  .first
                                                                  .departmentId !=
                                                              null &&
                                                          transferStatusesData
                                                                  .first
                                                                  .departmentId !=
                                                              0) {
                                                        statusDeptId =
                                                            transferStatusesData
                                                                .first
                                                                .departmentId;
                                                        statusDeptName =
                                                            transferStatusesData
                                                                .first
                                                                .departmentName;
                                                      } else if (selectedStatus
                                                                  .departmentId !=
                                                              null &&
                                                          selectedStatus
                                                                  .departmentId !=
                                                              0) {
                                                        statusDeptId =
                                                            selectedStatus
                                                                .departmentId;
                                                        statusDeptName =
                                                            selectedStatus
                                                                .departmentName;
                                                      }

                                                      if (statusDeptId !=
                                                              null &&
                                                          statusDeptId != 0) {
                                                        settingsProvider
                                                                .selectedDepartmentId =
                                                            statusDeptId;
                                                        leadProvider
                                                                .departmentController
                                                                .text =
                                                            statusDeptName ??
                                                                '';

                                                        await dropDownProvider
                                                            .fetchStaffByDepartment(
                                                          context: context,
                                                          branchId: settingsProvider
                                                              .selectedBranchId,
                                                          departmentId:
                                                              statusDeptId,
                                                        );

                                                        if (dropDownProvider
                                                            .filteredStaffData
                                                            .any((s) =>
                                                                s.userDetailsId ==
                                                                leadProvider
                                                                    .loginUserId)) {
                                                          dropDownProvider
                                                              .setSelectedUserId(
                                                                  leadProvider
                                                                      .loginUserId);
                                                          leadProvider
                                                                  .searchUserController
                                                                  .text =
                                                              leadProvider
                                                                  .loginUserName;
                                                        } else if (dropDownProvider
                                                            .filteredStaffData
                                                            .isNotEmpty) {
                                                          final firstStaff =
                                                              dropDownProvider
                                                                  .filteredStaffData
                                                                  .first;
                                                          dropDownProvider
                                                              .setSelectedUserId(
                                                                  firstStaff
                                                                      .userDetailsId);
                                                          leadProvider
                                                                  .searchUserController
                                                                  .text =
                                                              firstStaff
                                                                  .userDetailsName;
                                                        } else {
                                                          dropDownProvider
                                                              .setSelectedUserId(
                                                                  0);
                                                          leadProvider
                                                              .searchUserController
                                                              .clear();
                                                        }
                                                      }

                                                      if (mounted) {
                                                        setState(() {
                                                          showAmountForMain =
                                                              mainHasAmount;
                                                          showAmountForSecondary =
                                                              false;
                                                          showTransferStatus =
                                                              transferStatusesData
                                                                      .isNotEmpty &&
                                                                  transferStatusesData
                                                                          .first
                                                                          .isTransferStatus ==
                                                                      1;
                                                          showTime = transferStatusesData
                                                                  .isNotEmpty &&
                                                              transferStatusesData
                                                                      .first
                                                                      .isTime ==
                                                                  1;
                                                          showDate = transferStatusesData
                                                                  .isNotEmpty &&
                                                              transferStatusesData
                                                                      .first
                                                                      .isShowFollowupDate ==
                                                                  1;
                                                          showTransfer = transferStatusesData
                                                                  .isNotEmpty &&
                                                              transferStatusesData
                                                                      .first
                                                                      .isTransfer ==
                                                                  1;
                                                          _filteredTransferStatuses = transferStatusesData
                                                                  .isNotEmpty
                                                              ? transferStatusesData
                                                                      .first
                                                                      .transferStatuses
                                                                      ?.map((s) =>
                                                                          SearchLeadStatusModel(
                                                                            statusId:
                                                                                s.subStatusId,
                                                                            statusName:
                                                                                s.subStatusName,
                                                                          ))
                                                                      .toList() ??
                                                                  []
                                                              : [];
                                                        });
                                                      }
                                                    },
                                                    selectedValue:
                                                        dropDownProvider
                                                            .selectedFollowUpId,
                                                  ),
                                                  _buildFieldError(
                                                      'followUpStatus'),
                                                ],
                                              ),
                                            ),
                                            if (settingsProvider
                                                    .statusAddAtNewLead ==
                                                1)
                                              SizedBox(
                                                width: 10,
                                              ),
                                            if (settingsProvider
                                                    .statusAddAtNewLead ==
                                                1)
                                              IconButton(
                                                alignment: Alignment.center,
                                                tooltip: "Add Followup Status",
                                                icon: Icon(Icons.add_circle,
                                                    color: AppColors
                                                        .primaryViolet),
                                                onPressed: () {
                                                  showDialog(
                                                    barrierDismissible: false,
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return AddNewStatusWidget(
                                                        editId: '0',
                                                        followUp: '',
                                                        isEdit: false,
                                                        status: '',
                                                        isRegister: '',
                                                        colorCode: '',
                                                      );
                                                    },
                                                  ).then((value) {
                                                    if (context.mounted) {
                                                      dropDownProvider
                                                          .getFollowUpStatus(
                                                              context, "1");
                                                    }
                                                  });
                                                },
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (showTransferStatus)
                                        Expanded(
                                          child: CommonDropdown<int>(
                                            hintText: 'Secondary Status',
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            items: _filteredTransferStatuses
                                                .where((status) =>
                                                    status.statusId != null)
                                                .map((status) =>
                                                    DropdownItem<int>(
                                                      id: status.statusId!,
                                                      name: status.statusName ??
                                                          '',
                                                    ))
                                                .toList(),
                                            controller: leadProvider
                                                .transferStatusController,
                                            onItemSelected: (selectedId) async {
                                              dropDownProvider
                                                  .setSelectedTransferStatusId(
                                                      selectedId);
                                              if (selectedId != null) {
                                                final selectedItem =
                                                    _filteredTransferStatuses
                                                        .firstWhere(
                                                  (status) =>
                                                      status.statusId ==
                                                      selectedId,
                                                  orElse: () =>
                                                      SearchLeadStatusModel(
                                                          statusId: selectedId,
                                                          statusName: ''),
                                                );
                                                leadProvider
                                                    .transferStatusController
                                                    .text = selectedItem
                                                        .statusName ??
                                                    '';
                                                final statusData =
                                                    await settingsProvider
                                                        .getStatusById(
                                                            context,
                                                            selectedId
                                                                .toString());
                                                final transferStatusesData =
                                                    await settingsProvider
                                                        .getTransferStatusById(
                                                            context,
                                                            selectedId
                                                                .toString());

                                                bool secondaryHasAmount =
                                                    (statusData.isNotEmpty &&
                                                            statusData.first
                                                                    .isAmount ==
                                                                1) ||
                                                        (transferStatusesData
                                                                .isNotEmpty &&
                                                            transferStatusesData
                                                                    .first
                                                                    .isAmount ==
                                                                1);

                                                if (mounted) {
                                                  setState(() {
                                                    showAmountForSecondary =
                                                        secondaryHasAmount;
                                                  });
                                                }
                                              }
                                            },
                                            selectedValue: dropDownProvider
                                                    .selectedTransferStatusId ??
                                                0,
                                          ),
                                        )
                                      else
                                        const Expanded(child: SizedBox()),
                                      if (showAmount)
                                        Expanded(
                                          child: CustomTextField(
                                            readOnly: false,
                                            height: 54,
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            controller: leadProvider
                                                .followupAmountController,
                                            hintText: 'Amount',
                                            labelText: '',
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.allow(
                                                  RegExp(r'^\d+\.?\d*')),
                                            ],
                                          ),
                                        )
                                      else
                                        const Expanded(child: SizedBox()),
                                    ],
                                  ),
                                  // Row 2 Branch, Department, Staff
                                  if (showTransfer) ...[
                                    const SizedBox(height: 12),
                                    ResponsiveRow(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CommonDropdown<int>(
                                                hintText: 'Branch*',
                                                borderRadius: 8,
                                                borderColor:
                                                    const Color(0xFFE2E8F0),
                                                focusedBorderColor:
                                                    AppColors.primaryBlue,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 14),
                                                showError: _fieldErrors
                                                    .containsKey('branch'),
                                                selectedValue: settingsProvider
                                                    .selectedBranchId,
                                                items: settingsProvider
                                                    .branchModel
                                                    .map((source) =>
                                                        DropdownItem<int>(
                                                          id: source.branchId ??
                                                              0,
                                                          name: source
                                                                  .branchName ??
                                                              '',
                                                        ))
                                                    .toList(),
                                                controller: leadProvider
                                                    .branchController,
                                                onItemSelected: (selectedId) {
                                                  _clearFieldError('branch');
                                                  setState(() {
                                                    settingsProvider
                                                            .selectedBranchId =
                                                        selectedId;
                                                    final selectedBranch =
                                                        settingsProvider
                                                            .branchModel
                                                            .firstWhere((branch) =>
                                                                branch
                                                                    .branchId ==
                                                                selectedId);
                                                    leadProvider
                                                        .branchController
                                                        .text = selectedBranch
                                                            .branchName ??
                                                        '';
                                                    settingsProvider
                                                        .setSelectedDepartmentId(
                                                            0);
                                                    leadProvider
                                                        .departmentController
                                                        .clear();
                                                    dropDownProvider
                                                        .setSelectedUserId(0);
                                                    leadProvider
                                                        .searchUserController
                                                        .clear();
                                                    dropDownProvider
                                                        .fetchStaffByDepartment(
                                                      context: context,
                                                      branchId: selectedId,
                                                      departmentId: null,
                                                    );
                                                  });
                                                },
                                              ),
                                              _buildFieldError('branch'),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CommonDropdown<int>(
                                                key: ValueKey(settingsProvider
                                                    .selectedBranchId),
                                                hintText: 'Department*',
                                                borderRadius: 8,
                                                borderColor:
                                                    const Color(0xFFE2E8F0),
                                                focusedBorderColor:
                                                    AppColors.primaryBlue,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 14),
                                                showError: _fieldErrors
                                                    .containsKey('department'),
                                                selectedValue: settingsProvider
                                                    .selectedDepartmentId,
                                                items: settingsProvider
                                                    .departmentModel
                                                    .map((source) =>
                                                        DropdownItem<int>(
                                                          id: source
                                                              .departmentId,
                                                          name: source
                                                                  .departmentName ??
                                                              '',
                                                        ))
                                                    .toList(),
                                                controller: leadProvider
                                                    .departmentController,
                                                onItemSelected:
                                                    (selectedId) async {
                                                  _clearFieldError(
                                                      'department');
                                                  settingsProvider
                                                          .selectedDepartmentId =
                                                      selectedId;
                                                  final selectedDepartment = settingsProvider
                                                      .departmentModel
                                                      .firstWhere(
                                                          (dept) =>
                                                              dept.departmentId ==
                                                              selectedId,
                                                          orElse: () =>
                                                              DepartmentModel(
                                                                  departmentId:
                                                                      selectedId,
                                                                  departmentName:
                                                                      ''));
                                                  leadProvider
                                                      .departmentController
                                                      .text = selectedDepartment
                                                          .departmentName ??
                                                      '';
                                                  await dropDownProvider
                                                      .fetchStaffByDepartment(
                                                    context: context,
                                                    branchId: settingsProvider
                                                        .selectedBranchId,
                                                    departmentId: selectedId,
                                                  );

                                                  if (dropDownProvider
                                                      .filteredStaffData
                                                      .any((s) =>
                                                          s.userDetailsId ==
                                                          leadProvider
                                                              .loginUserId)) {
                                                    dropDownProvider
                                                        .setSelectedUserId(
                                                            leadProvider
                                                                .loginUserId);
                                                    leadProvider
                                                            .searchUserController
                                                            .text =
                                                        leadProvider
                                                            .loginUserName;
                                                  } else if (dropDownProvider
                                                      .filteredStaffData
                                                      .isNotEmpty) {
                                                    final firstStaff =
                                                        dropDownProvider
                                                            .filteredStaffData
                                                            .first;
                                                    dropDownProvider
                                                        .setSelectedUserId(
                                                            firstStaff
                                                                .userDetailsId);
                                                    leadProvider
                                                            .searchUserController
                                                            .text =
                                                        firstStaff
                                                            .userDetailsName;
                                                  } else {
                                                    dropDownProvider
                                                        .setSelectedUserId(0);
                                                    leadProvider
                                                        .searchUserController
                                                        .clear();
                                                  }
                                                  if (dropDownProvider
                                                              .selectedEnquiryForId !=
                                                          null &&
                                                      dropDownProvider
                                                              .selectedEnquiryForId !=
                                                          0) {
                                                    leadProvider
                                                        .getCustomFieldsByEnquiryForId(
                                                      context,
                                                      leadId: widget.isEdit
                                                          ? (leadProvider
                                                                  .customerId ??
                                                              0)
                                                          : 0,
                                                      enquiryForId: dropDownProvider
                                                          .selectedEnquiryForId!,
                                                      departmentId: selectedId,
                                                    );
                                                  }
                                                  if (leadProvider
                                                      .searchUserController
                                                      .text
                                                      .isNotEmpty) {
                                                    _fieldErrors
                                                        .remove('staff');
                                                  }
                                                  if (mounted) setState(() {});
                                                },
                                              ),
                                              _buildFieldError('department'),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CommonDropdown<int>(
                                                hintText: 'Assigned Staff*',
                                                borderRadius: 8,
                                                borderColor:
                                                    const Color(0xFFE2E8F0),
                                                focusedBorderColor:
                                                    AppColors.primaryBlue,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 14),
                                                showError: _fieldErrors
                                                    .containsKey('staff'),
                                                items: dropDownProvider
                                                    .filteredStaffData
                                                    .map((staff) =>
                                                        DropdownItem<int>(
                                                          id: staff
                                                              .userDetailsId,
                                                          name: staff
                                                              .userDetailsName,
                                                        ))
                                                    .toList(),
                                                controller: leadProvider
                                                    .searchUserController,
                                                onItemSelected: (selectedId) {
                                                  _clearFieldError('staff');
                                                  setState(() {
                                                    dropDownProvider
                                                        .setSelectedUserId(
                                                            selectedId);
                                                    final selectedStaff =
                                                        dropDownProvider
                                                            .filteredStaffData
                                                            .firstWhere((staff) =>
                                                                staff
                                                                    .userDetailsId ==
                                                                selectedId);
                                                    leadProvider
                                                            .searchUserController
                                                            .text =
                                                        selectedStaff
                                                            .userDetailsName;
                                                  });
                                                },
                                                selectedValue: dropDownProvider
                                                    .selectedUserId,
                                                enabled: settingsProvider
                                                        .selectedBranchId !=
                                                    null,
                                              ),
                                              _buildFieldError('staff'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  // Row 3 Remarks,Next Follow-up Time
                                  const SizedBox(height: 12),
                                  ResponsiveRow(
                                    children: [
                                      Expanded(
                                        child: CustomTextField(
                                          height: 54,
                                          borderRadius: 8,
                                          borderColor: const Color(0xFFE2E8F0),
                                          focusedBorderColor:
                                              AppColors.primaryBlue,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 14, horizontal: 14),
                                          controller:
                                              leadProvider.remarksController,
                                          hintText: 'Remarks',
                                          labelText: '',
                                          keyboardType: TextInputType.text,
                                          showError:
                                              dropDownProvider.showValidation &&
                                                  !_isFieldValid(leadProvider
                                                      .remarksController.text),
                                        ),
                                      ),
                                      if (showDate)
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CustomTextField(
                                                onTap: () async {
                                                  final DateTime? picked =
                                                      await showDatePicker(
                                                    context: context,
                                                    initialDate: DateTime.now(),
                                                    firstDate: DateTime.now(),
                                                    lastDate: DateTime.now()
                                                        .add(const Duration(
                                                            days: 365)),
                                                  );
                                                  if (picked != null) {
                                                    leadProvider
                                                        .followUpDateController
                                                        .text = DateFormat(
                                                            'dd MMM yyyy')
                                                        .format(picked);
                                                    _clearFieldError(
                                                        'followUpDate');
                                                  }
                                                },
                                                readOnly: true,
                                                height: 54,
                                                borderRadius: 8,
                                                borderColor:
                                                    const Color(0xFFE2E8F0),
                                                focusedBorderColor:
                                                    AppColors.primaryBlue,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 14),
                                                showError:
                                                    _fieldErrors.containsKey(
                                                        'followUpDate'),
                                                controller: leadProvider
                                                    .followUpDateController,
                                                hintText: settingsProvider
                                                            .leadCreationChanges ==
                                                        1
                                                    ? 'Assigned Date*'
                                                    : 'Next Follow-up Date*',
                                                labelText: '',
                                              ),
                                              _buildFieldError('followUpDate'),
                                            ],
                                          ),
                                        )
                                      else
                                        const Expanded(child: SizedBox()),
                                      if (showTime)
                                        Expanded(
                                          child: CustomTextField(
                                            onTap: () async {
                                              final TimeOfDay? picked =
                                                  await showTimePicker(
                                                context: context,
                                                initialTime: TimeOfDay.now(),
                                              );
                                              if (picked != null) {
                                                leadProvider
                                                        .followUpTimeController
                                                        .text =
                                                    picked.format(context);
                                              }
                                            },
                                            readOnly: true,
                                            height: 54,
                                            borderRadius: 8,
                                            borderColor:
                                                const Color(0xFFE2E8F0),
                                            focusedBorderColor:
                                                AppColors.primaryBlue,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 14),
                                            controller: leadProvider
                                                .followUpTimeController,
                                            hintText: 'Time',
                                            labelText: '',
                                          ),
                                        )
                                      else
                                        const Expanded(child: SizedBox()),
                                    ],
                                  ),
                                  // Custom Fields
                                  const SizedBox(height: 8),
                                  if (dropDownProvider.selectedFollowUpId !=
                                          null &&
                                      dropDownProvider.selectedFollowUpId != 0)
                                    if (leadProvider.isLoadingCustomFields)
                                      const Center(
                                          child: CircularProgressIndicator())
                                    else if (leadProvider
                                        .customFieldList.isNotEmpty)
                                      CustomFieldSectionWidget(
                                        crossAxisCount: 3,
                                        spacing: 10,
                                        showEditButton: true,
                                        controllerKey: CustomFieldControllerkey
                                            .leadStatus.value,
                                        key: customFieldLeadStatusKey,
                                        showMore: false,
                                        onFieldValuesChanged: (p0) {},
                                        customFields:
                                            leadProvider.customFieldList,
                                        initialValues: const {},
                                      ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ],
                          ),
                          ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Added responsive row logic
class ResponsiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;

  const ResponsiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.sizeOf(context).width <= 800;
    if (!isMobile) {
      return Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: children,
      );
    }

    List<Widget> mobileChildren = [];
    for (var child in children) {
      if (child is Expanded) {
        if (child.child is SizedBox) {
          final s = child.child as SizedBox;
          if ((s.width == null || s.width == 0) &&
              (s.height == null || s.height == 0)) {
            continue;
          }
        }
        mobileChildren.add(Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: child.child,
        ));
      } else if (child is Flexible) {
        if (child.child is SizedBox) {
          final s = child.child as SizedBox;
          if ((s.width == null || s.width == 0) &&
              (s.height == null || s.height == 0)) {
            continue;
          }
        }
        mobileChildren.add(Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: child.child,
        ));
      } else if (child is Spacer) {
        // skip
      } else if (child is SizedBox) {
        if (child.width != null && child.height == null) {
          // skip width-only sizedboxes
        } else {
          mobileChildren.add(child);
        }
      } else {
        mobileChildren.add(Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: child,
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: mobileChildren,
    );
  }
}


// ---------------------------------------------------------------------------
// Customer Reference auto-complete field
// ---------------------------------------------------------------------------
class _CustomerReferenceField extends StatefulWidget {
  final TextEditingController controller;
  final void Function(int id, String name) onSelected;

  const _CustomerReferenceField({
    required this.controller,
    required this.onSelected,
  });

  @override
  State<_CustomerReferenceField> createState() =>
      _CustomerReferenceFieldState();
}

class _CustomerReferenceFieldState extends State<_CustomerReferenceField> {
  List<Map<String, dynamic>> _suggestions = [];
  bool _loading = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 150), _hideOverlay);
      }
    });
  }

  @override
  void dispose() {
    _hideOverlay();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchSuggestions(String query) async {
    if (query.trim().isEmpty) {
      _hideOverlay();
      if (mounted) setState(() => _suggestions = []);
      return;
    }
    if (mounted) setState(() => _loading = true);
    try {
      final response = await HttpRequest.httpGetRequest(
        endPoint:
            '${HttpUrls.searchCustomersForReference}?Search_Text=$query',
      );
      if (!mounted) return;
      if (response.statusCode == 200 && response.data != null) {
        final raw = response.data;
        // Response format: { "success": true, "data": [...] }
        List<dynamic> data = [];
        if (raw is Map && raw['data'] is List) {
          data = raw['data'] as List<dynamic>;
        } else if (raw is List) {
          data = raw;
        }
        final suggestions = data
            .map((e) => <String, dynamic>{
                  'id': e['Customer_Id'] ?? e['customer_id'] ?? 0,
                  'name': (e['Customer_Name'] ??
                          e['customer_name'] ??
                          e['Name'] ??
                          '')
                      .toString(),
                })
            .where((e) => (e['name'] as String).isNotEmpty)
            .toList();
        setState(() => _suggestions = suggestions);
        if (suggestions.isNotEmpty) {
          _showOverlay();
        } else {
          _hideOverlay();
        }
      } else {
        setState(() => _suggestions = []);
        _hideOverlay();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _suggestions = []);
        _hideOverlay();
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showOverlay() {
    _hideOverlay();
    if (_suggestions.isEmpty || !mounted) return;

    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 2),
          child: Material(
            elevation: 6,
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                shrinkWrap: true,
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, thickness: 0.5),
                itemBuilder: (ctx, index) {
                  final item = _suggestions[index];
                  final name = item['name'] as String;
                  return InkWell(
                    onTap: () {
                      widget.onSelected(
                        (item['id'] is int)
                            ? item['id'] as int
                            : int.tryParse(item['id'].toString()) ?? 0,
                        name,
                      );
                      _hideOverlay();
                      _focusNode.unfocus();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline,
                              size: 16, color: Color(0xFF6B7280)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF111827),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _rebuildOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.markNeedsBuild();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: CustomTextField(
        height: 54,
        borderRadius: 8,
        borderColor: const Color(0xFFE2E8F0),
        focusedBorderColor: AppColors.primaryBlue,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        controller: widget.controller,
        hintText: 'Customer Reference',
        labelText: '',
        focusNode: _focusNode,
        suffixIcon: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : (widget.controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onSelected(0, '');
                      _hideOverlay();
                      if (mounted) setState(() => _suggestions = []);
                    },
                  )
                : null),
        onChanged: (val) {
          _fetchSuggestions(val);
        },
      ),
    );
  }
}