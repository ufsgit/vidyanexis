import 'package:vidyanexis/main.dart';

class HttpUrls {
//baseurls
//live

  // static String baseUrl = 'https://bay_mentapi.trackbox.net.in/';
  // static String baseUrl = 'https://suryaprabhaapi.trackbox.net.in/';
  // static String baseUrl = 'https://oxysolarapi.trackbox.net.in/';
  // static String baseUrl = 'https://vidyanexisapi.trackbox.net.in/';
  // static String baseUrl = 'https://jibinsolarapi.ufstech.net.in/';
  // static String baseUrl = 'https://a3secosaveapi.trackbox.net.in/';
  // static String baseUrl = 'https://risingsunsolarapi.trackbox.net.in/';
  // static String baseUrl = 'https://ecoamicaapi.trackbox.net.in/';
  // static String baseUrl = 'https://solarisadmin.trackbox.net.in/';
  // static String baseUrl = 'https://papscoapi.trackbox.net.in/';
  // static String baseUrl = 'https://demo3api.trackbox.net.in/';
  // static String baseUrl = 'https://uniquesolarapi.trackbox.net.in/';
  // static String baseUrl = 'https://ckredencesoesyapi.trackbox.net.in/';
  // static String baseUrl = 'https://glpowerapi.trackbox.net.in/';
  // static String baseUrl = 'https://lumiosapi.trackbox.net.in/';
  // static String baseUrl = 'https://rythmstoreapi.trackbox.net.in/';
  // static String baseUrl = 'https://framesolarapi.trackbox.net.in/';
  // static String baseUrl = 'https://thirdeyeapi.trackbox.net.in/';
  // static String baseUrl = 'https://techtifycrmapi.trackbox.net.in/';
  // static String baseUrl = 'https://sunxpertapi.trackbox.net.in/';
  // static String baseUrl = 'https://ramcoelectronicsapi.trackbox.net.in/';
  // static String baseUrl = 'https://compassenergyapi.trackbox.net.in/';
  // static String baseUrl = 'https://leotechapi.ufstech.net.in/';
  // static String baseUrl = 'https://exactsystem.trackbox.net.in/';
  // static String baseUrl = 'https://jbsolarapi.ufstech.net.in/';
  // static String baseUrl = 'https://disunenergyapi.ufstech.net.in/';
  //static String baseUrl = 'https://techtifycrmapi.trackbox.net.in/';
  // static String baseUrl = 'https://lucidpowerapi.ufstech.net.in/';
  // static String baseUrl = 'https://linoraapi.ufstech.net.in/';
  // static String baseUrl = 'https://izzapower.trackbox.net.in/';
//   static String baseUrl = 'https://demo2api.ufstech.net.in/';
  // static String baseUrl = 'https://coopaenergyapi.ufstech.net.in/';
  // static String baseUrl = 'https://bodhieapi.ufstech.net.in/';
  static String baseUrl = 'https://28tzz0hf-3512.inc1.devtunnels.ms/';
  //anusree -
  //static String baseUrl = 'https://28tzz0hf-3512.inc1.devtunnels.ms/';
//dev

  // Local Backend Server
//   static String baseUrl = 'https://3pm19pm4-3512.inc1.devtunnels.ms/';
  // static String baseUrl =
  //     'https://ramcoelectronicsapi.trackbox.net.in/'; // Android Emulator
  // static String baseUrl = 'https://cn1hct1v-3512.inc1.devtunnels.ms/';

  static String imgBaseUrl =
      'https://pub-b2e3330da2344ea490c08dd119392728.r2.dev/';

//company code
  static String getCompanyUrl =
      'https://solarisapi.ufstech.net.in/settings/Get_Company_Url';

  static void updateBaseUrl(String url) {
    if (isCompanyCode) {
      if (!url.endsWith('/')) {
        baseUrl = '$url/';
      } else {
        baseUrl = url;
      }
      print('Base URL updated to: $baseUrl');
    }
  }

  //endpoints
  // Location Tracking Endpoints
  static String trackingStart = "api/location/tracking/start";
  static String trackingStop = "api/location/tracking/stop";
  static String trackBatch = "api/location/track/batch";

  static String savePayment = "service/Save_payment";

  static String saveTravelAllowance = "travel_allowance/Save_travel_allowance";
  static String getTravelAllowance = "travel_allowance/Get_travel_allowance";
  static String deleteTravelAllowance =
      "travel_allowance/Delete_travel_allowance";
  static String updateTAStatus = "travel_allowance/Update_ta_status";

  static String getPaymentByCustomer = "service/Get_Payment_By_Customer";
  static String deletePayment = "service/Delete_payment";
  static String loginCheck = "Login/Login_Check";

  static String searchLead = "lead/Search_lead";
  static String saveLead = "lead/Save_lead";
  static String saveCustomer = "lead/Update_Customer";
  static String saveFollowUp = "followup/Save_followup";
  static String timeTrack = "followup/Time_track_reports";
  static String followupByuser = "followup/Get_followup";
  static String deleteLead = "lead/Delete_lead";
  static String deletedLeadReport = "lead/Deleted_Lead_Report";
  static String deleteCustomer = "lead/Delete_Customer";
  static String convertLead = "followup/Convert_lead";
  static String enquirySource = "lead/Search_Enquiry_Source";
  // static String getAllFollowUpStatus = "status/Search_status";
  static String getItemListStock = "item/Get_All_Items_from_stock";
  static String saveStockUse = "item/Save_stock_use_master";
  static String searchSupplier = "item/get_all_suppliers";
  static String getItemListPurchase = "item/get_all_items_purchase";
  static String getPurchaseDetails = "item/Get_Purchase_Details";

  static String enquiryFor = "lead/Search_Enquiry_For";
  static String searchUserDetails = "user_details/Search_user_details";
  // static String searchFollowUpStatus = "status/Search_status";
  static String leadDetails = "lead/Get_lead";
  static String followUpHistory = "lead/Get_FollowUp_History";
  static String searchCustomer = "lead/Search_Customer";
  static String getTaskByCustomer = "task/Get_task_By_Customer";
  static String getTaskDetails = "task/Get_task";
  static String getTaskOverview = "task/Task_Overview";
  static String searchLeadReports = "lead/Search_lead_Report";
  static String searchLeadHistoryReport = "lead/Search_Lead_History_Report";
  static String searchLeadCreatedReport = "lead/Search_Lead_Created_Report";
  static String searchLeadCreatedDetails = "lead/Search_Lead_Created_Details";
  static String saveTask = "task/Save_task";
  static String saveJobSheet = "task/Save_job_sheet";
  static String getJobSheet = "task/Get_job_sheet";
  static String saveService = "service/Save_service";
  static String getServiceByCustomer = "service/Get_Service_By_Customer";
  static String getServiceDetails = "service/Get_service";
  static String saveAmcDetails = "amc/Save_amc";
  static String searchTaskType = "task_status/Search_task_type";
  static String getTaskHistory = "task_data/Get_Task_History";
  static String getAmc = "amc/Get_Amc_By_Customer";
  static String getQuatationByCustomer =
      "quotation_master/Get_Quotation_By_Customer";
  static String saveQuotationMaster = "quotation_master/Save_quotation_master";
  static String getQuotationByMasterId =
      "quotation_master/Get_quotation_master";
  static String searchAMCStatus = 'amc_status/Search_amc_status';
  static String amcDuration = "amc_status/Search_amc_duration";
  static String amcInterval = "amc_status/Search_amc_intervals";
  static String searchTaskReport = "task/Search_task_Report";
  static String exportTaskByCustomer = "task/Export_Task_By_Customer";
  static String searchFollowupReports = "lead/Search_Pending_Followup_Report";
  static String searchQuotationReports =
      "quotation_master/Search_Quotaion_Report";
  static String updateQuotationApproval =
      "quotation_master/Update_Quotation_Approval";
  static String updateQuotationRejection =
      "quotation_master/Update_Quotation_Rejection";
  static String checkQuotationConvert =
      "quotation_master/Check_Quotation_Convert";

  static String searchTaskByCustomer = "task/Search_task_by_customer";
  static String changeTaskStatus = "task/Change_Task_Status";
  static String getStatusByTaskTypeId = "status/Get_status_by_task_type_id";
  static String searchServiceReport = "service/Search_Service_Report";
  static String searchConversionReport = "lead/Conversion_Report";
  static String searchInvoiceReport = "lead/Search_Invoice_Report";
  static String searchAmcReport = "amc/Search_AMC_Report";
  static String searchUser = 'user_details/Search_user_details';
  static String addUser = "user_details/Save_user_details";
  static String searchWorkingStatus =
      "working_status/Search_working_status?working_status_Name";
  static String addUnit = "item/Save_Unit";
  static String deleteUnit = "item/Delete_Unit";
  static String searchUnit = "item/Get_All_unit";

  static String searchUserType = "user_type/Search_user_type?user_type_Name";
  static String getMenuPermission = "user_details/Get_Menu_Permission";
  static String saveMenuPermission =
      "user_menu_selection/Save_user_menu_selection";
  // static String searchLeadStatus = "status/Search_status";
  static String addLeadStatus = "status/Save_status";
  static String addEnquirySource = "lead/Save_Enquiry_Source";
  static String searchEnquiryStatus = "lead/Search_Enquiry_Source";
  static String deleteEnquiry = "lead/Delete_Enquiry_Source";

  static String saveStage = "lead/Save_Stage";
  static String searchStage = "lead/Get_All_Stage";
  static String deleteStage = "lead/Delete_Stage";

  static String saveSourceCategory = "lead/Save_Source_Category";
  static String searchSourceCategoty = "lead/Get_All_Source_Category";
  static String deleteSourceCategory = "lead/Delete_Source_Category";
  static String sourceCategorySummary = "Source_Category_Summary";
  static String enquirySourceConversionReport =
      "lead/Enquiry_Source_Conversion_Report";
  static String leadProgressReport = "lead/Lead_Progress_Report";
  static String followUpSummary = "followup/Dashboard_FollowUp_Summary";
  static String taskAllocationSummary = "lead/Task_Allocation_Summary";
  static String dashboardCount = "lead/Get_Dashboard_Count";
  static String getLeadDashboard = "lead/Get_Lead_Dashboard";
  static String getLeadDashboardRenvolt = "lead/Get_Lead_Dashboard_Renvolt";
  static String searchLeadDashboard = "lead/Search_lead_Dashboard";
  static String searchLeadDashboardRenvolt =
      "lead/Search_lead_dashboard_renvolt";
  static String workSummary = "lead/Customer_Work_Summary";
  static String getLeadStageReport = "lead/Get_Lead_Stage_Report";
  static String getLeadCountDayWise = "lead/Get_Lead_Count_Day_Wise";
  static String getConversionCountDayWise =
      "lead/Get_Conversion_Count_Day_Wise";
  static String searchDocumentType = "settings/Search_document_type";
  static String saveImage = "lead/Save_Image";
  static String getDocumentList = "lead/Get_Images_By_Customer";
  static String getRecieptList = "service/Get_Receipt_By_Customer";
  static String saveRecieptUrl = "service/Save_Receipt";
  static String deleteImage = "lead/Delete_image";
  static String bulkImport = 'lead/Lead_Import';
  static String unregisterCustomer = 'lead/Remove_Registration';
  static String deleteUser = 'user_details/Delete_user_details';
  static String addEnquiryFor = "lead/Save_Enquiry_For";
  static String searchEnquiryFor = "lead/Search_Enquiry_For";
  static String deleteEnquiryFor = "lead/Delete_Enquiry_For";
  static String getCompany = "settings/Get_Company_Details";
  static String saveCompany = "settings/Save_Company";
  static String searchmenu = "menu/Search_menu";
  static String deleteTask = "task/Delete_task";
  static String deleteService = "service/Delete_service";
  static String deleteAMC = "amc/Delete_amc";
  static String deleteQuotation = "quotation_master/Delete_quotation_master";
  static String deleteReciept = "service/Delete_Receipt";
  static String updateReceiptApproval = "service/Update_Receipt_Approval";
  static String updateReceiptRejection = "service/Update_Receipt_Rejection";
  static String addDocumentType = "settings/Save_document_type";
  static String deleteDocumentType = "settings/Delete_document_type";
  static String searchWorkSummary = "user_details/Search_Work_Summary";
  static String searchWorkReport = "user_details/Search_Work_report";
  static String addCheckListType = "lead/Save_Checklist";
  static String deleteCheckListType = "lead/Delete_Checklist";
  static String searchCheckListType = "lead/Search_Checklist";
  static String getTaskDocumetsByCustomer =
      "task/Get_task_By_Customer_With_Documents";
  static String getStockUse = "item/Get_stock_use_master";
  static String deleteCategory = "item/Delete_Category";

  static String saveVersion = "task/Save_Version";
  static String getVersion = "task/Get_Version";
  static String saveAttendance = "attendance/mark_attendance";
  static String getAttendance = "attendance/attendance_report";
  static String getAttendanceDashboard = "attendance/Get_Attendance_Dashboard";
  static String searchAdminDashboard = "attendance/Search_Admin_Dashboard";
  static String saveItem = "item/create_Item";
  static String getItemList = "item/get_all_items";
  static String getItemFields = "item/Get_Item_Fields";
  static String getItemsDropdown = "item/get_Items_Dropdown";
  static String getItemMaterials = "item/get_item_details";
  static String deleteItem = "item/delete_item_details";
  static String getFormPrint = 'item/get_solar_panel_details';
  static String addCategory = "item/save_category";

  static String getStockList = "item/get_all_stocks";
  static String getTaskUsers = "task/Get_Task_Users";
  static String saveStock = "item/Save_Stock";
  static String getExpenseTypes = "item/get_expense_types";
  static String addExpenseType = "item/save_expense_type";
  static String deleteExpenseType = "item/Delete_Expense_Type";
  static String getExpenseManagement = "item/get_expense_management";
  static String saveExpenseManagement = "item/save_expense_management";
  static String deleteExpenseManagement = "item/Delete_Expense_Management";
  static String saveProjectType = "project/Save_Project_Type";
  static String searchProjectType = "project/Get_Project_Type";
  static String saveProjects = "project/Save_Project";
  static String deleteProjects = "project/Delete_Project";
  static String searchProjects = "project/Get_Project";
  static String deleteProjectType = "project/Delete_Project_Type";

  // Expense Tab Endpoints
  static String getExpenseReport = "service/Get_Expense_Report";
  static String saveExpense = "service/Save_expense";
  static String getExpenseByCustomer = "service/Get_Expense_By_Customer";
  static String deleteExpense = "service/Delete_Expense";
  static String getExpenseById = "service/Get_Expense_By_Id";
  static String getPurchaseData = "item/get_purchase_details";
  static String savePurchase = "item/save_purchase_master";
  static String getInvoiceList = "service/Get_Customer_Invoice";
  static String saveInvoiceUrl = "service/Save_Customer_Invoice";
  static String invoiceRecieptTotal = "service/Invoice_Reciept_Total";

  static String searchOutofwarrentyReport =
      "service/Search_Outofwarrenty_Report";
  static String searchUpcomingWarrantyReport =
      "service/Search_Upcoming_Warranty_Report";
  static String billPayementReport = "service/Billing_Payment_Report";
  static String addTaskType = "task_status/Save_task_type";
  static String deleteTaskType = "task_status/Delete_task_type";
  static String warrentyReport = "lead/Search_Warranty_Report";
  static String feedbackReport = "task/Get_feedback_reports";
  static String searchDepartment = "department/Search_department";
  static String saveStatus = "status/Save_status";
  static String searchStatus = "status/Search_status";
  static String deleteStatus = "status/Delete_status";
  static String getLeadDropdowns = "lead/Get_Lead_Dropdown";
  static String getCaptionMaster = "lead/Get_Caption_Master";
  static String getProcessFlowData =
      "process_flow/get_all_dropDown_processFlow";
  static String getStatusAndSubStatusByTaskType =
      "process_flow/Get_Status_And_SubStatus_By_TaskType";
  static String getTaskTypeByDepartment =
      "process_flow/Get_Task_Type_Of_Department";
  static String saveProcessFlow = "process_flow/Save_Process_Flow";
  static String getAllProcessFlow = "process_flow/Get_All_Process_Flow";
  static String getProcessFlowById = "process_flow/Get_Process_Flow_By_Id";
  static String deleteProcessFlowById =
      "process_flow/Delete_Process_Flow_By_Id";
  static String saveSubUsers = "user_details/Save_Sub_Users";
  static String getUsersSub = "user_details/Get_Sub_Users";
  static String getUserEnquiryFor = "user_details/get_user_enquiry_for";
  static String getUserEnquirySource = "user_details/get_user_enquiry_source";
  static String saveUserEnquiryFor = "user_details/save_user_enquiry_for";
  static String saveUserEnquirySource = "user_details/save_user_enquiry_source";
  static String getUserTaskType = "user_details/get_user_task_type";
  static String saveUserTaskType = "user_details/save_user_task_type";
  static String getTaskTypesOfProcessFlow =
      "process_flow/Get_Task_Types_Of_Process_Flow";
  static String getFlowByCustomFieldCombination =
      "process_flow/Get_Flow_By_Custom_Field_Combination";

  static String saveDepartment = "department/Save_department";
  static String deleteDepartment = "department/Delete_department";
  static String fetchDashBoardTaskData = "dashboard/Fetch_dashboard";
  static String getTaskCountSummary = "dashboard/Get_Task_Count_Summary";
  static String getTaskDetailsByStatus = "dashboard/Get_Task_Details_By_Status";

  static String getLeadReportByEnquirySource =
      "lead/Get_Lead_Report_By_Enquiry_Source";

  static String employeeLeadSummary = "lead/Get_Employee_Lead_Summary";
  static String employeeSummaryReport = "lead/Employee_Summary_Report";
  static String employeeSalesReport = "lead/Employee_Sales_Report";
  static String enquiryForSummaryReport = "lead/Enquiry_For_Summary_Report";

  static String searchCategory = "item/Get_All_category";
  static String saveCheckListCategory = "category/Save_Check_List_Category";
  static String searchCheckListCategory = "category/Search_Check_List_Category";
  static String deleteCheckListCategory = "category/Delete_Check_List_Category";
  static String searchCheckListItem = "category/Search_Check_List_Item";
  static String saveCheckListItem = "category/Save_Check_List_Item";
  static String deleteCheckListItem = "category/Delete_Check_List_Item";
  static String getDocumentChecklistDetails =
      "category/Get_Document_Check_List_Details";
  static String getDocumentCheckList = "category/Get_Document_Check_List";
  static String saveDocumentCheckList =
      "category/Save_Complete_Document_Check_List";
  static String deleteDocumentCheckList = "category/Delete_Document_Check_List";
  static String getAttendanceDetails = "attendance/Get_User_Attendance_Details";
  static String getAttendanceByDate = "attendance/Get_Attendance_By_DateRange";
  static String saveAttendanceMultiple =
      "attendance/Save_Multiple_Attendance_Details";
  static String getUserLocationDetails = "lead/get_user_loaction_details";
  static String checkin = "lead/Save_Lead_Checkin";
  static String getCheckin = "lead/get_lead_checkin";
  static String getCheckinReport = "lead/get_checkin_report";
  static String getLocation = "lead/get_location";
  static String saveLocation = "lead/save_location";
  static String deleteLocation = "lead/delete_location";
  static String getTaskInfoDashBoard = "task/Get_Task_Info_Dashboard";
  static String saveBranch = "branch/save_branch";
  static String deleteBranch = "branch/delete_branch";
  static String getAllBranch = "branch/get_all_branch";
  static String getDistricts = "lead/Get_Districts";
  static String getStatesDropdown = "lead/Get_State_Dropdown";
  static String getLandmarks = "lead/Landmark";
  static String getCustomFieldType = "settings/Get_custom_field_type";
  static String getAllCustomField = "settings/Get_All_custom_field";
  static String saveCustomField = "settings/Save_custom_field";
  static String getCustomField = "settings/Get_All_custom_field";
  static String deleteCustomField = "settings/Delete_custom_field";
  static String getCustomFieldByStatusId =
      "status/Get_CustomFields_On_StatusChange";
  static String getCustomFieldByEnquiryForId =
      "lead/Get_CustomFields_On_EnquiryFor";
  static String saveRefund = "service/Save_Refund_Details";
  static String getRefundDetails = "service/Get_Refund_Details";
  static String deleteRefund = "service/Delete_Refund";
  static String getAllLeadDropDown = "lead/Get_All_Lead_Dropdown";
  static String getAllTax = "tax/Get_Tax";
  static String saveTaskData = "task_data/Save_Task_Data";
  static String getTaskData = "task_data/Get_Task_Data";
  static String updateTaskData = "task_data/Update_Task_Status";
  static String getFollowUpStatusCustomer =
      "status/get_followupstatus_customer";
  static String getCustomerFields = "lead/Get_Customer_Fields";
  static String getTaskFields = "task/Get_Task_Fields";
  static String leadEnquiryReport = "lead/Lead_Enquiry_Report";
  static String leadReport = "lead/Lead_Report";
  static String getQuotationTypes = "quotation_master/get_quotation_types";
  static String getCustomFieldQuotation =
      "quotation_details/get_custom_field_for_quotation";
  static String loadQuotationFromCustomFields =
      "quotation_master/load_quotation_from_custom_fields";

  static String getQuotationFields = "quotation_master/Get_Quotation_Fields";
  static String getPaymentReport = "service/Get_Payment_Report";
  static String getPaymentSchedule = "service/Get_Payment_Schedule_By_Customer";
  static String savePaymentSchedule = "service/save_schedule";
  static String deletePaymentSchedule = "service/Delete_Payment_Schedule";
  static String getQuotationMasterPdf =
      "quotation_master/Get_quotation_master_pdf";
  static String getCommercialCustomFields =
      "quotation_master/get_commercial_custom_fields";
  static String balanceReport = "service/Payment_Balance_Report";
  static String upcomingPaymentReport = "service/Get_Upcoming_Payment_Report";
  static String totalOutstandingReport = "service/Get_Total_Outstanding_Report";
  static String outstandingReport = "service/Get_Outstanding_Report";
  static String amcNotification = "task/Get_AMC_Notification";
  static String getPaymentReminders = "task/Get_Payment_Reminders";
  static String searchReceiptReport = "service/Receipt_Report/";
  static String saveInvoiceTab = "service/Save_Invoice";
  static String getInvoiceByCustomer = "service/Get_All_Invoices";
  static String getInvoiceDetails = "service/Get_Invoice";
  static String deleteInvoiceTab = "service/Delete_Invoice";
  static String getHSNDetails = "service/Get_HSN_Details";
  static String getAllItemsInvoice = "item/get_all_items_invoice";
  static String getInvoicePrintItems = "service/Get_Invoice_Items_Print";
  static String getQuotationDropDown =
      "quotation_master/Get_Quotation_Dropdown";
  static String getQuotationItems =
      "quotation_master/Get_Quotation_Dropdown_Details";
  static String saveStockReturn = "item/Save_stock_return_master";
  static String getStockReturn = "item/Get_stock_return_master";
  static String deleteStockUse = "item/Delete_Stock_Use_Master";
  static String deleteStockReturn = "item/Delete_Stock_Return_Master";
  static String getStockUseDetails = "item/Get_stock_use_details";
  static String getStockreturnDetails = "item/Get_stock_return_details";
  static String saveSupplier = "item/save_supplier";
  static String deleteSupplier = "item/delete_supplier";
  static String getPurchaseDataMaster = "item/get_purchase_master";
  static String deletePurchase = "item/Delete_Purchase_Master";
  static String saveFormData = "settings/Save_Form_Data";
  static String searchFormData = "settings/Search_Form_Data";
  static String getFormDataDetails = "settings/Get_Form_Data_Details";
  static String saveTaskFormData = "settings/Save_Form_Data_Details";
  static String getFormPrintPdf = "settings/get_form_print_pdf";
  static String saveSales = "item/Save_sales_master";
  static String getAllItemsSales = "item/get_all_items_sales";
  static String getSalesCustomers = "item/get_all_customers";
  static String getSalesDataMaster = "item/get_sales_master";
  static String getSalesDataDetails = "item/Get_Sales_Details";
  static String deleteSales = "item/Delete_Sales_Master";
  static String saveInventoryCustomer = "item/save_customer";
  static String getInventoryCustomer = "item/get_all_customers";
  static String deleteInventoryCustomer = "item/Delete_Customer";
  static String taskSummary = "task/Task_Summary";
  static String transferTasks = "task/Transfer_Tasks";
  static String getLeadStatusReport = "Lead/Get_Lead_Status_Report";
  static String getLeadsByStage = "lead/Get_Leads_By_Stage";
  static String getPdfAnnexure1 = "lead/get_pdf_annexure1/";
  static String getPdfAnnexure2 = "lead/get_pdf_annexure2/";
  static String getPdfAnnexure3 = "lead/get_pdf_annexure3/";
  static String getPdfMnreAgreementPeaktron = "lead/get_pdf_mnre_agreement_peaktron/";
  static String getPdfNetMeterAgreement = "lead/get_pdf_net_meter_agreement/";
  static String getPdfMnreAgreement = "lead/get_pdf_mnre_agreement/";
  static String getPdfLoanAgreement = "lead/get_pdf_loan_agreement/";
  static String getPdfSchedule = "lead/get_pdf_schedule/";
  static String getPdfScheduleNew = "lead/get_pdf_schedule_pdf_new/";
  static String getPdfNetMeterRequest = "lead/get_pdf_net_meter_request/";
  static String getPdfCompletionReport = "lead/get_pdf_completion_report/";
  static String getPdfKsebNetMeter = "lead/get_pdf_kseb_net_meter/";
  static String getPdfVendorAgreement = "lead/get_pdf_vendor_agreement/";
  static String getPdfVendorAgreementSunfix =
      "lead/get_pdf_vendor_agreement_sunfix/";
  static String getPdfVendorFeasibilityReport =
      "lead/get_pdf_vendor_feasibility_report/";
  static String Search_Stock_Report = "Item/Search_Stock_Report/";

  static String getPdfWarranty = "lead/get_pdf_warranty/";
  static String getPdfWorkCompletionReport =
      "lead/get_pdf_work_completion_report/";
  static String getPdfChecklist = "lead/checklist/";
  static String getPdfWorkCompletionReportSunfix =
      "lead/workcompletrionreportsunfix/";
  static String getPdfChecklistSunfix = "lead/checklist_sunfix/";
  static String getPdfMarginVoucher = "lead/get_pdf_margin_voucher/";
  static String generateStatusImage = "lead/generate_image/";
  static String getCommissionReport = "lead/Get_Commission_Report";
  static String subContractsReport = "task/Sub_contracts_report";
  static String customerOutstandingReport = "lead/Customer_Outstanding_Report";
  static String saveCampaign = "settings/Save_Campaign";
  static String getCampaignList = "settings/Get_Campaign_List";
  static String getCampaignById = "settings/Get_Campaign_By_Id";
  static String deleteCampaign = "settings/Delete_Campaign";
  static String checkLeadContactExists = "lead/Check_Lead_Contact_Exists";
  static String searchLeadByContact = "lead/Search_Lead_By_Contact";
  static String searchStockUseReport = "item/Search_Stock_Use_Report";
  static String searchStockReturnReport = "item/Search_Stock_Return_Report";
  static String getStockDetails = "item/Get_Stock_Details";
  static String getCustomerTaskMonth = "task/Get_Customer_Task_Month";
  static String saveStructureMaterials =
      "quotation_details/Save_structure_materials";
  static String getLeadCustomerList = "lead/Get_Customer_List";
  static String getSalesReport = "item/Search_Sales_Report";
  static String getProfit = "quotation_master/Get_Profit";
  static String getTaskTypesOfProcessFlowWithCustomFields =
      "process_flow/Get_Task_Types_Of_Process_Flow_With_Custom_Field";
  static String saveDepartmentCustomFields =
      "department/Save_Department_Enquiry_CustomFields";
  static String getDepartmentCustomFields =
      "department/Get_Custom_Fields_By_Department_Enquiry";
  static String getStatusById = "status/Get_Status_By_Id";
  static String getTransferStatusById = "status/Get_Transfer_Status_By_Id";
  static String getCustomerOutstandingSummary =
      "lead/Get_Customer_Outstanding_Summary";
  static String getItemTypeDropdown = "item/Get_Item_Type_Dropdown";
  static String followupAmountReport = "followup/Followup_Amount_Report";
  static String getMultipleItemMaterials = "item/get_multiple_item_details";
  static String getFollowupAssignedUser = "followup/Get_Followup_Assigned_User";
  static String saveTargetEnquirySource = "lead/Save_Target_Enquiry_Source";
  static String getTargetEnquirySource = "lead/Get_Target_Enquiry_Source";
  static String getFieldCategory = "settings/Get_Field_Category";
  static String deleteTargetEnquirySource = "lead/Delete_Target_Enquiry_Source";
  static String saveRegistrationDate = "lead/Save_Registration_Date";
  static String getMenuPermissionPrint = "user_details/Get_print_Permission";
  static String searchmenuPrint = "user_details/Get_Selected_Print_Permission";
  static String saveMenuPermissionPrint =
      "user_details/Save_Print_Menu_Selection";
  static String getTermsAndWarranty = "settings/Get_Terms_And_Warranty";
  static String saveTermsAndWarranty = "settings/Save_Terms_And_Warranty";
  static String verifyDocument = "category/Update_Document_Verification_Status";
  static String savePriority = "settings/Save_Priority";
  static String getPriority = "settings/Get_Priority";
  static String deletePriority = "settings/Delete_Priority";
  static String updateLeadPriority = "settings/Change_Lead_Priority";

  static String workCompletionReport = "lead/Work_Completion_Report";

  static String updateTaskPriority = "settings/Change_Task_Priority";

  static String getAdminDashboard = "lead/Get_Admin_Dashboard";
  static String getAdminDashboardTaskList =
      "lead/Get_Admin_Dashboard_Task_List";

  static String getTargetReport = 'lead/Get_Target_Report';
  static String searchAccountsSummaryReport =
      'lead/Search_Accounts_Summary_Report';
  static String saveDesignation = 'settings/Save_Designation_Target';
  static String getDesignation = 'settings/Get_Designation_Target';
  static String deleteDesignation = 'settings/Delete_Designation_Target';

  static String duplicateEntryAttemptsReport =
      'lead/Duplicate_Entry_Attempts_Report';

  static String taskAgingReport = "task/Search_Task_Aging_Report";
  static String getProjectDurationReport = "lead/Get_Project_Duration_Report";

  static String logout = 'user_details/User_Logout';
  static String getNewLeadDashboard = "lead/Get_Lead_Dashboard_comorin";
  static String searchNewLeadDashboard = "lead/Search_lead_dashboard_comorin";
  static String searchTaskDashboard = "lead/Search_task_Dashboard";
  static String getAllHistory = "lead/Get_All_History";
  static String exportCustomer = "lead/Search_Customer_Export";
  static String searchDocumentCategory = "item/get_Document_Category";
  static String saveDocumentCategory = "item/save_Document_Category";
  static String deleteDocumentCategory = "item/delete_Document_Category";
  static String taskDeadlineReport = "task/Task_Deadline_Report";
  static String getOverdueTasks = "task/Get_Overdue_Tasks";
  static String getOverdueTaskCount = "task/Get_Overdue_Task_Count";
  static String getOverdueTaskStatusCount =
      "task/Get_Overdue_Task_Status_Count";
  static String getOverdueTasksStatus = "task/Get_Overdue_Tasks_Status";
  static String saveItemDocuments = "item/Save_Item_Documents";
  static String getItemDocumentsByItemId = "item/Get_Item_Documents_By_Item_Id";
  static String deleteItemDocument = "item/Delete_Item_Document";
  static String getItemDocumentCategories = "item/Get_Item_Document_Categories";
  static String getItemDocumentsByCategory =
      "item/Get_Item_Documents_By_Category";
  static String getCategoryPeriodicService = "item/Get_Category";
  static String getPeriodicServiceFields =
      "amc_status/Get_Periodic_Service_Fields";
  static String deleteAllTasks = "task/Delete_Task_By_Customer";
  static String searchCustomerDashboard = "lead/Search_customer_Dashboard";
  static String printInvoice = "lead/invoice_print";
  static const String saveCalendar = 'service/Save_Calendar';
  static const String getCalendar = 'service/Get_Calendar';
  static const String deleteCalendar = 'service/Delete_Calendar';
  static String printCalendarItem = "lead/calendar_print";
  static String printInvoiceItem = "lead/invoice_print_item";
  static String saveagencypayment = "lead/Save_Agency_Payment";
  static String listagencypayment = "lead/Get_Agency_Payment";
  static String deleteagencypayment = "lead/Delete_Agency_Payment";
  static String searchCustomersForReference =
      "lead/Search_Customers_for_reference";
  static String getPdfonepagequotationadmax =
      "lead/get_pdf_onepagequotationadmax/";
  static String getPdfrefundrequestadmax = "lead/get_pdf_refundrequestadmax/";
  static String getPdfadmaxvendorfeasibilityreport =
      "lead/get_pdf_admax_vendor_feasibility_report/";
  static String getadmaxPdf = "lead/get_pdf_admax_vendor_agreement/";
  static String getPdfadmaxannexure1 = "lead/get_pdf_admax_annexure1/";

  static String Completion_report_new = "lead/get_pdf_completion_report_new";
  static String Net_meter_Request_Letter1 =
      "lead/get_pdf_net_meter_request_new";
  static String Cover_Letter = "lead/get_pdf_cover_letter";
  static String Work_completion_report_new =
      "lead/get_pdf_work_completion_report_al_raisi";
  static String Net_meter_request1 = "lead/get_pdf_net_meter_application";
  static String getAdvance = "lead/Get_Advance";
  static String saveAdvance = "lead/Save_Advance";
  static String deleteAdvance = "lead/Delete_Advance";
  static String coopaLedgerReport = "lead/Coopa_Ledger_Report";
  static String leadSummaryReport = "lead/Employee_Lead_Summary_Report";
}
