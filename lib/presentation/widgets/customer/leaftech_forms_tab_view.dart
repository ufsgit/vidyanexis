import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/models/form_model.dart';
import 'package:vidyanexis/controller/models/form_settings_provider.dart';
import 'package:vidyanexis/controller/settings_provider.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:vidyanexis/presentation/widgets/common/custom_form_filler_view.dart';
import 'package:vidyanexis/utils/pdf_action_helper.dart';

class LeaftechFormsTabView extends StatefulWidget {
  final String customerId;
  final VoidCallback onRefresh;

  const LeaftechFormsTabView({
    super.key,
    required this.customerId,
    required this.onRefresh,
  });

  @override
  State<LeaftechFormsTabView> createState() => _LeaftechFormsTabViewState();
}

class _LeaftechFormsTabViewState extends State<LeaftechFormsTabView> {
  final Set<String> _expandedFormKeys = <String>{};

  String _formKey(FormModel form) {
    final id = form.id.trim();
    if (id.isNotEmpty) return 'id_$id';
    return 'name_${form.name.trim().toLowerCase()}';
  }

  List<FormModel> _matchingSubmissions(
      FormModel template, List<FormModel> customerForms) {
    final templateId = template.id.trim();
    final templateName = template.name.trim().toLowerCase();
    return customerForms.where((sub) {
      if (templateId.isNotEmpty && sub.id.trim().isNotEmpty) {
        return sub.id.trim() == templateId;
      }
      return sub.name.trim().toLowerCase() == templateName;
    }).toList();
  }

  List<FormModel> _buildSections(
      List<FormModel> formTemplates, List<FormModel> customerForms) {
    final List<FormModel> sections = List<FormModel>.from(formTemplates);
    final existingKeys = sections.map(_formKey).toSet();

    for (final sub in customerForms) {
      final key = _formKey(sub);
      if (!existingKeys.contains(key)) {
        existingKeys.add(key);
        sections.add(sub);
      }
    }
    return sections;
  }

  void _showFormDialog(FormModel form, {String? formDataDetailsId}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomFormFillerView(
            form: form,
            taskId: form.taskId ?? 0,
            customerId: int.tryParse(widget.customerId) ?? form.customerId ?? 0,
            taskTypeId: form.taskTypeId?.toString() ?? "",
            formDataDetailsId: formDataDetailsId,
            onSaved: widget.onRefresh,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formProvider = Provider.of<FormProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final sections =
        _buildSections(formProvider.forms, formProvider.customerForms);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          _buildAddFormButtonsBar(formProvider),
          Expanded(
            child: (formProvider.isFetchingCustomerForms &&
                        formProvider.customerForms.isEmpty) ||
                    (formProvider.isLoadingForms && formProvider.forms.isEmpty)
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.bluebutton,
                    ),
                  )
                : sections.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: sections.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final template = sections[index];
                          final submissions = _matchingSubmissions(
                              template, formProvider.customerForms);
                          return _buildAccordionSection(
                            template: template,
                            submissions: submissions,
                            formProvider: formProvider,
                            settingsProvider: settingsProvider,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddFormButtonsBar(FormProvider formProvider) {
    if (formProvider.isLoadingForms && formProvider.forms.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: Colors.white,
        child: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.bluebutton,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Loading forms...',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ],
        ),
      );
    }

    if (formProvider.forms.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        children: formProvider.forms.map((form) {
          return ElevatedButton.icon(
            onPressed: () => _showFormDialog(form),
            icon: const Icon(Icons.add, size: 18),
            label: Text(
              form.name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.bluebutton,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            "No forms available",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccordionSection({
    required FormModel template,
    required List<FormModel> submissions,
    required FormProvider formProvider,
    required SettingsProvider settingsProvider,
  }) {
    final key = _formKey(template);
    final isExpanded = _expandedFormKeys.contains(key);

    return Container(
      decoration: BoxDecoration(
        color: isExpanded ? Colors.white : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(10),
              bottom: Radius.circular(isExpanded ? 0 : 10),
            ),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedFormKeys.remove(key);
                } else {
                  _expandedFormKeys.add(key);
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          template.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: submissions.isNotEmpty
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${submissions.length}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: submissions.isNotEmpty
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isExpanded
                        ? AppColors.bluebutton
                        : const Color(0xFF475569),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: submissions.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'No ${template.name} submitted yet',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    )
                  : _buildFormDataTable(
                      template: template,
                      submissions: submissions,
                      formProvider: formProvider,
                      settingsProvider: settingsProvider,
                    ),
            ),
          ],
        ],
      ),
    );
  }

  List<FieldModel> _resolveColumns(
      FormModel template, List<FormModel> submissions) {
    final cols = List<FieldModel>.from(template.fields);
    if (cols.isEmpty && submissions.isNotEmpty) {
      cols.addAll(submissions.first.fields);
    }
    cols.sort((a, b) => a.orderBy.compareTo(b.orderBy));
    return cols;
  }

  String _findFieldValue(FormModel submission, FieldModel column) {
    for (final f in submission.fields) {
      if (f.id == column.id) {
        final v = (f.value ?? '').trim();
        return v.isEmpty ? '-' : v;
      }
    }
    for (final f in submission.fields) {
      if (f.label.trim().toLowerCase() == column.label.trim().toLowerCase()) {
        final v = (f.value ?? '').trim();
        return v.isEmpty ? '-' : v;
      }
    }
    return '-';
  }

  Widget _buildFormDataTable({
    required FormModel template,
    required List<FormModel> submissions,
    required FormProvider formProvider,
    required SettingsProvider settingsProvider,
  }) {
    final columns = _resolveColumns(template, submissions);
    if (columns.isEmpty) {
      return const SizedBox.shrink();
    }

    const headerColor = Color(0xFF1E3A6E);
    const borderColor = Color(0xFFCBD5E1);
    final bool canEdit = settingsProvider.menuIsEditMap[85] == 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          decoration: BoxDecoration(
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(4),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth - 2),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder.symmetric(
                  inside: const BorderSide(color: borderColor, width: 0.8),
                ),
                columnWidths: {
                  for (int i = 0; i < columns.length; i++)
                    i: const IntrinsicColumnWidth(flex: 1),
                  columns.length: const FixedColumnWidth(96),
                },
                children: [
                  // Dark Navy Header Row
                  TableRow(
                    decoration: const BoxDecoration(color: headerColor),
                    children: [
                      ...columns.map(
                        (col) => Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          child: Text(
                            col.label,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 11),
                        child: Text(
                          'Actions',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Data Rows
                  ...List.generate(submissions.length, (rowIndex) {
                    final submission = submissions[rowIndex];
                    final rowBg = rowIndex.isEven
                        ? Colors.white
                        : const Color(0xFFF4F6FA);
                    return TableRow(
                      decoration: BoxDecoration(color: rowBg),
                      children: [
                        ...columns.map(
                          (col) => Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Text(
                              _findFieldValue(submission, col),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (canEdit)
                                IconButton(
                                  tooltip: 'Edit',
                                  icon: const Icon(Icons.edit_note,
                                      size: 18, color: Color(0xFF2563EB)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 28, minHeight: 28),
                                  onPressed: () => _showFormDialog(
                                    submission,
                                    formDataDetailsId:
                                        submission.instanceId?.toString(),
                                  ),
                                ),
                              if (!kIsWeb)
                                IconButton(
                                  tooltip: 'Share',
                                  icon: const Icon(Icons.share,
                                      size: 17, color: Color(0xFF2563EB)),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                      minWidth: 28, minHeight: 28),
                                  onPressed: () {
                                    if (submission.instanceId != null) {
                                      PdfActionHelper.showShareOptions(
                                        context: context,
                                        title: 'Form ${submission.name}',
                                        onGenerate: () async {
                                          await Loader.showLoader(context);
                                          final bytes = await formProvider
                                              .fetchFormPdfBytes(
                                            customerId: widget.customerId,
                                            formDataDetailsId:
                                                submission.instanceId!,
                                          );
                                          Loader.stopLoader(context);
                                          return bytes ?? Uint8List(0);
                                        },
                                      );
                                    }
                                  },
                                ),
                              IconButton(
                                tooltip: 'Print',
                                icon: const Icon(Icons.print_outlined,
                                    size: 18, color: Color(0xFFF59E0B)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                    minWidth: 28, minHeight: 28),
                                onPressed: () {
                                  if (submission.instanceId != null) {
                                    formProvider.fetchAndPrintFormPdf(
                                      context: context,
                                      customerId: widget.customerId,
                                      formDataDetailsId: submission.instanceId!,
                                      taskId: submission.taskId,
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Print not available for this record'),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
