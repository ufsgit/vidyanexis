import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidyanexis/controller/accounts_summary_report_provider.dart';
import 'package:vidyanexis/controller/advance_provider.dart';
import 'package:vidyanexis/controller/agency_payment_provider.dart';
import 'package:vidyanexis/controller/amc_report_provider.dart';
import 'package:vidyanexis/controller/attendance_report_provider.dart';
import 'package:vidyanexis/controller/audio_file_provider.dart';
import 'package:vidyanexis/controller/balance_report_provider.dart';
import 'package:vidyanexis/controller/calendar_tab_provider.dart';
import 'package:vidyanexis/controller/check_in_out_provider.dart';
import 'package:vidyanexis/controller/commission_report_provider.dart';
import 'package:vidyanexis/controller/company_provider.dart';
import 'package:vidyanexis/controller/conversion_report_provider.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/customer_lead_search_provider.dart';
import 'package:vidyanexis/controller/customer_outstanding_report_provider.dart';
import 'package:vidyanexis/controller/customer_provider.dart';
import 'package:vidyanexis/controller/customer_task_month_provider.dart';
import 'package:vidyanexis/controller/dashboard_provider.dart';
import 'package:vidyanexis/controller/deleted_lead_report_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/duplicate_entry_attempts_provider.dart';
import 'package:vidyanexis/controller/employee_lead_summary_provider.dart';
import 'package:vidyanexis/controller/employee_sales_report_provider.dart';
import 'package:vidyanexis/controller/employee_summary_provider.dart';
import 'package:vidyanexis/controller/enquiry_for_summary_provider.dart';
import 'package:vidyanexis/controller/enquiry_report_provider.dart';
import 'package:vidyanexis/controller/enquiry_source_provider.dart';
import 'package:vidyanexis/controller/expense_provider.dart';
import 'package:vidyanexis/controller/feedback_provider.dart';
import 'package:vidyanexis/controller/feedback_report_provider.dart';
import 'package:vidyanexis/controller/followup_amount_report_provider.dart';
import 'package:vidyanexis/controller/followup_reports_provider.dart';
import 'package:vidyanexis/controller/form_builder_provider.dart';
import 'package:vidyanexis/controller/image_upload_provider.dart';
import 'package:vidyanexis/controller/inovoice_report_provider.dart';
import 'package:vidyanexis/controller/invoice_tab_provider.dart';
import 'package:vidyanexis/controller/job_sheet_provider.dart';
import 'package:vidyanexis/controller/lead_check_in_provider.dart';
import 'package:vidyanexis/controller/lead_check_in_report_provider.dart';
import 'package:vidyanexis/controller/lead_creation_details_provider.dart';
import 'package:vidyanexis/controller/lead_creation_report_provider.dart';
import 'package:vidyanexis/controller/lead_details_provider.dart';
import 'package:vidyanexis/controller/lead_stage_detail_report_provider.dart';
import 'package:vidyanexis/controller/lead_stage_report_provider.dart';
import 'package:vidyanexis/controller/lead_summary_report_provider.dart';
import 'package:vidyanexis/controller/lead_status_report_provider.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/leads_report_provider.dart';
import 'package:vidyanexis/controller/ledger_report_provider.dart';
import 'package:vidyanexis/controller/location_tracking_provider.dart';
import 'package:vidyanexis/controller/login_controller.dart';
import 'package:vidyanexis/controller/models/form_settings_provider.dart';
import 'package:vidyanexis/controller/models/task_page_provider.dart';
import 'package:vidyanexis/controller/notification_provider.dart';
import 'package:vidyanexis/controller/overdue_task_provider.dart';
import 'package:vidyanexis/controller/overdue_task_status_provider.dart';
import 'package:vidyanexis/controller/payment_report_provider.dart';
import 'package:vidyanexis/controller/payment_schedule_provider.dart';
import 'package:vidyanexis/controller/process_flow_provider.dart';
import 'package:vidyanexis/controller/project_duration_report_provider.dart';
import 'package:vidyanexis/controller/quotation_report_provider.dart';
import 'package:vidyanexis/controller/receipt_report_provider.dart';
import 'package:vidyanexis/controller/report_upload_provider.dart';
import 'package:vidyanexis/controller/reports_provider.dart';
import 'package:vidyanexis/controller/sales_report_provider.dart';
import 'package:vidyanexis/controller/service_report_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/controller/side_bar_provider.dart';
import 'package:vidyanexis/controller/solar_lead_report_provider.dart';
import 'package:vidyanexis/controller/source_category_summary_provider.dart';
import 'package:vidyanexis/controller/stock_report_provider.dart';
import 'package:vidyanexis/controller/stock_return_report_provider.dart';
import 'package:vidyanexis/controller/stock_use_provider.dart';
import 'package:vidyanexis/controller/stock_use_report_provider.dart';
import 'package:vidyanexis/controller/stockreturn_provider.dart';
import 'package:vidyanexis/controller/sub_contract_report_provider.dart';
import 'package:vidyanexis/controller/target_enquiry_source_provider.dart';
import 'package:vidyanexis/controller/target_report_provider.dart';
import 'package:vidyanexis/controller/task_aging_report_provider.dart';
import 'package:vidyanexis/controller/task_deadline_report_provider.dart';
import 'package:vidyanexis/controller/task_report_provider.dart';
import 'package:vidyanexis/controller/task_summary_provider.dart';
import 'package:vidyanexis/controller/time_track_report_provider.dart';
import 'package:vidyanexis/controller/travel_allowance_provider.dart';
import 'package:vidyanexis/controller/warrenty_report_provider.dart';
import 'package:vidyanexis/controller/work_completion_report_provider.dart';
import 'package:vidyanexis/controller/work_report_provider.dart';
import 'package:vidyanexis/controller/work_summary_provider.dart';

/// Centralized BLoC/Cubit registry for [MultiBlocProvider] in `main.dart`.
class AppBlocs {
  AppBlocs._();

  static List<BlocProvider> get providers => [
        // Core, Auth & Navigation
        BlocProvider<CompanyProvider>(create: (_) => CompanyProvider()),
        BlocProvider<LoginController>(create: (_) => LoginController()),
        BlocProvider<SettingsProvider>(create: (_) => SettingsProvider()),
        BlocProvider<SidebarProvider>(create: (_) => SidebarProvider()),
        BlocProvider<NotificationProvider>(
            create: (_) => NotificationProvider()),
        BlocProvider<DashboardProvider>(create: (_) => DashboardProvider()),
        BlocProvider<DropDownProvider>(create: (_) => DropDownProvider()),

        // Leads & Customers
        BlocProvider<LeadsProvider>(create: (_) => LeadsProvider()),
        BlocProvider<LeadDetailsProvider>(create: (_) => LeadDetailsProvider()),
        BlocProvider<CustomerProvider>(create: (_) => CustomerProvider()),
        BlocProvider<CustomerDetailsProvider>(
            create: (_) => CustomerDetailsProvider()),
        BlocProvider<CustomerLeadSearchProvider>(
            create: (_) => CustomerLeadSearchProvider()),
        BlocProvider<LeadCheckInProvider>(create: (_) => LeadCheckInProvider()),
        BlocProvider<CheckInOutProvider>(create: (_) => CheckInOutProvider()),

        // Tasks, Forms & Operations
        BlocProvider<TaskPageProvider>(create: (_) => TaskPageProvider()),
        BlocProvider<ProcessFlowProvider>(create: (_) => ProcessFlowProvider()),
        BlocProvider<FormProvider>(create: (_) => FormProvider()),
        BlocProvider<FormBuilderProvider>(create: (_) => FormBuilderProvider()),
        BlocProvider<ImageUploadProvider>(create: (_) => ImageUploadProvider()),
        BlocProvider<AudioFileProvider>(create: (_) => AudioFileProvider()),
        BlocProvider<FeedbackProvider>(create: (_) => FeedbackProvider()),
        BlocProvider<JobSheetProvider>(create: (_) => JobSheetProvider()),
        BlocProvider<CalendarTabProvider>(create: (_) => CalendarTabProvider()),
        BlocProvider<LocationTrackingProvider>(
            create: (_) => LocationTrackingProvider()),

        // Finance, Stock & Expenses
        BlocProvider<ExpenseProvider>(create: (_) => ExpenseProvider()),
        BlocProvider<TravelAllowanceProvider>(
            create: (_) => TravelAllowanceProvider()),
        BlocProvider<PaymentScheduleProvider>(
            create: (_) => PaymentScheduleProvider()),
        BlocProvider<InvoiceTabProvider>(create: (_) => InvoiceTabProvider()),
        BlocProvider<StockUseProvider>(create: (_) => StockUseProvider()),
        BlocProvider<StockreturnProvider>(create: (_) => StockreturnProvider()),
        BlocProvider<AgencyPaymentProvider>(
            create: (_) => AgencyPaymentProvider()),
        BlocProvider<AdvanceProvider>(create: (_) => AdvanceProvider()),

        // Reports & Analytics
        BlocProvider<ReportUploadProvider>(
            create: (_) => ReportUploadProvider()),
        BlocProvider<ReportsProvider>(create: (_) => ReportsProvider()),
        BlocProvider<TaskReportProvider>(create: (_) => TaskReportProvider()),
        BlocProvider<ServiceReportProvider>(
            create: (_) => ServiceReportProvider()),
        BlocProvider<AMCReportProvider>(create: (_) => AMCReportProvider()),
        BlocProvider<ConversionReportProvider>(
            create: (_) => ConversionReportProvider()),
        BlocProvider<WorkSummaryProvider>(create: (_) => WorkSummaryProvider()),
        BlocProvider<WorkReportProvider>(create: (_) => WorkReportProvider()),
        BlocProvider<WorkCompletionReportProvider>(
            create: (_) => WorkCompletionReportProvider()),
        BlocProvider<InvoiceReportProvider>(
            create: (_) => InvoiceReportProvider()),
        BlocProvider<LedgerReportProvider>(
            create: (_) => LedgerReportProvider()),
        BlocProvider<LeadSummaryReportProvider>(
            create: (_) => LeadSummaryReportProvider()),
        BlocProvider<AttendanceReportProvider>(
            create: (_) => AttendanceReportProvider()),
        BlocProvider<FeedbackReportProvider>(
            create: (_) => FeedbackReportProvider()),
        BlocProvider<WarrentyReportProvider>(
            create: (_) => WarrentyReportProvider()),
        BlocProvider<FollowupReportsProvider>(
            create: (_) => FollowupReportsProvider()),
        BlocProvider<FollowupAmountReportProvider>(
            create: (_) => FollowupAmountReportProvider()),
        BlocProvider<QuotationReportProvider>(
            create: (_) => QuotationReportProvider()),
        BlocProvider<EnquirySourceProvider>(
            create: (_) => EnquirySourceProvider()),
        BlocProvider<EmployeeSummaryProvider>(
            create: (_) => EmployeeSummaryProvider()),
        BlocProvider<EmployeeLeadSummaryProvider>(
            create: (_) => EmployeeLeadSummaryProvider()),
        BlocProvider<EmployeeSalesReportProvider>(
            create: (_) => EmployeeSalesReportProvider()),
        BlocProvider<EnquiryForSummaryProvider>(
            create: (_) => EnquiryForSummaryProvider()),
        BlocProvider<SourceCategorySummaryProvider>(
            create: (_) => SourceCategorySummaryProvider()),
        BlocProvider<EnquiryReportProvider>(
            create: (_) => EnquiryReportProvider()),
        BlocProvider<TimeTrackReportProvider>(
            create: (_) => TimeTrackReportProvider()),
        BlocProvider<LeadReportProvider>(create: (_) => LeadReportProvider()),
        BlocProvider<BalanceReportProvider>(
            create: (_) => BalanceReportProvider()),
        BlocProvider<PaymentReportProvider>(
            create: (_) => PaymentReportProvider()),
        BlocProvider<StockReportProvider>(create: (_) => StockReportProvider()),
        BlocProvider<LeadCheckInReportProvider>(
            create: (_) => LeadCheckInReportProvider()),
        BlocProvider<ReceiptReportProvider>(
            create: (_) => ReceiptReportProvider()),
        BlocProvider<SolarLeadReportProvider>(
            create: (_) => SolarLeadReportProvider()),
        BlocProvider<DeletedLeadReportProvider>(
            create: (_) => DeletedLeadReportProvider()),
        BlocProvider<LeadStatusReportProvider>(
            create: (_) => LeadStatusReportProvider()),
        BlocProvider<LeadStageReportProvider>(
            create: (_) => LeadStageReportProvider()),
        BlocProvider<LeadStageDetailReportProvider>(
            create: (_) => LeadStageDetailReportProvider()),
        BlocProvider<TaskAgingReportProvider>(
            create: (_) => TaskAgingReportProvider()),
        BlocProvider<TaskSummaryProvider>(create: (_) => TaskSummaryProvider()),
        BlocProvider<CommissionReportProvider>(
            create: (_) => CommissionReportProvider()),
        BlocProvider<SubContractReportProvider>(
            create: (_) => SubContractReportProvider()),
        BlocProvider<CustomerOutstandingReportProvider>(
            create: (_) => CustomerOutstandingReportProvider()),
        BlocProvider<StockUseReportProvider>(
            create: (_) => StockUseReportProvider()),
        BlocProvider<StockReturnReportProvider>(
            create: (_) => StockReturnReportProvider()),
        BlocProvider<CustomerTaskMonthProvider>(
            create: (_) => CustomerTaskMonthProvider()),
        BlocProvider<SalesReportProvider>(create: (_) => SalesReportProvider()),
        BlocProvider<TargetEnquirySourceProvider>(
            create: (_) => TargetEnquirySourceProvider()),
        BlocProvider<TargetReportProvider>(
            create: (_) => TargetReportProvider()),
        BlocProvider<AccountsSummaryReportProvider>(
            create: (_) => AccountsSummaryReportProvider()),
        BlocProvider<DuplicateEntryAttemptsProvider>(
            create: (_) => DuplicateEntryAttemptsProvider()),
        BlocProvider<TaskDeadlineReportProvider>(
            create: (_) => TaskDeadlineReportProvider()),
        BlocProvider<OverdueTaskProvider>(create: (_) => OverdueTaskProvider()),
        BlocProvider<OverdueTaskStatusProvider>(
            create: (_) => OverdueTaskStatusProvider()),
        BlocProvider<ProjectDurationReportProvider>(
            create: (_) => ProjectDurationReportProvider()),
        BlocProvider<LeadCreationReportProvider>(
            create: (_) => LeadCreationReportProvider()),
        BlocProvider<LeadCreationDetailsProvider>(
            create: (_) => LeadCreationDetailsProvider()),
      ];
}
