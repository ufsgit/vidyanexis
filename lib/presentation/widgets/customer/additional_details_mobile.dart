import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/leads_provider.dart';
import 'package:vidyanexis/controller/models/custom_field_by_status.dart';
import 'package:vidyanexis/presentation/widgets/customer/label_value_widget.dart';

class AdditionalDetailsTabMobile extends StatelessWidget {
  const AdditionalDetailsTabMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final leadsProvider = Provider.of<LeadsProvider>(context);
    final customFields = leadsProvider.customFieldEnquiryFor;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE9EDF5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Additional Details',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textBlack,
                    ),
                  ),
                  CopyAdditionalDetailsButton(customFields: customFields),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFE9EDF5)),
              const SizedBox(height: 12),
              AdditionalDetailsContent(customFields: customFields),
            ],
          ),
        ),
      ),
    );
  }
}

class CopyAdditionalDetailsButton extends StatelessWidget {
  final List<CustomFieldByStatusId>? customFields;

  const CopyAdditionalDetailsButton({
    super.key,
    required this.customFields,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final list = customFields ?? [];
        final validFields = list.where((field) =>
            (field.customFieldName != null &&
                field.customFieldName!.trim().isNotEmpty) &&
            (field.datavalue != null && field.datavalue!.trim().isNotEmpty));

        if (validFields.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No additional details available to copy'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        final copyText = validFields.map((field) {
          final label = field.customFieldName!.replaceAll('_', ' ').trim();
          final value = field.datavalue?.trim() ?? '';
          return '$label: $value';
        }).join('\n');

        await Clipboard.setData(ClipboardData(text: copyText));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Additional details copied to clipboard!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppColors.primaryBlue.withOpacity(0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.copy_rounded,
              size: 14,
              color: AppColors.primaryBlue,
            ),
            const SizedBox(width: 5),
            Text(
              'Copy',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdditionalDetailsContent extends StatelessWidget {
  final List<CustomFieldByStatusId>? customFields;

  const AdditionalDetailsContent({
    super.key,
    required this.customFields,
  });

  @override
  Widget build(BuildContext context) {
    if (customFields == null || customFields!.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          'No additional details available',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppColors.textGrey3,
          ),
        ),
      );
    }

    final validFields = customFields!
        .where((field) =>
            (field.customFieldName != null &&
                field.customFieldName!.trim().isNotEmpty) &&
            (field.datavalue != null && field.datavalue!.trim().isNotEmpty))
        .toList();

    if (validFields.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          'No additional details available',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: AppColors.textGrey3,
          ),
        ),
      );
    }

    final hasCategories = validFields.any(
        (f) => f.categoryName != null && f.categoryName!.trim().isNotEmpty);

    if (!hasCategories) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: validFields
            .map((field) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: LabelValueWidget(
                    label: field.customFieldName!.replaceAll('_', ' '),
                    value: field.datavalue!,
                  ),
                ))
            .toList(),
      );
    }

    final Map<String, List<CustomFieldByStatusId>> groupedFields = {};
    final List<CustomFieldByStatusId> uncategorized = [];

    for (var f in validFields) {
      final cat = f.categoryName?.trim();
      if (cat != null && cat.isNotEmpty) {
        groupedFields.putIfAbsent(cat, () => []).add(f);
      } else {
        uncategorized.add(f);
      }
    }

    final List<Widget> children = [];

    for (var entry in groupedFields.entries) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 6.0),
        child: Text(
          entry.key,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textGrey3,
          ),
        ),
      ));
      children.addAll(entry.value.map((field) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: LabelValueWidget(
              label: field.customFieldName!.replaceAll('_', ' '),
              value: field.datavalue!,
            ),
          )));
    }

    if (uncategorized.isNotEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 6.0),
        child: Text(
          'Other Fields',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textGrey3,
          ),
        ),
      ));
      children.addAll(uncategorized.map((field) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: LabelValueWidget(
              label: field.customFieldName!.replaceAll('_', ' '),
              value: field.datavalue!,
            ),
          )));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
