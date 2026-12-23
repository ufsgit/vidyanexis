import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/advance_provider.dart';
import 'package:vidyanexis/controller/drop_down_provider.dart';
import 'package:vidyanexis/controller/models/advance_model.dart';

class AddAdvanceDialog extends StatefulWidget {
  final AdvanceModel? editModel;
  const AddAdvanceDialog({super.key, this.editModel});

  @override
  State<AddAdvanceDialog> createState() => _AddAdvanceDialogState();
}

class _AddAdvanceDialogState extends State<AddAdvanceDialog> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdvanceProvider>(context, listen: false);
      final dropDownProvider =
          Provider.of<DropDownProvider>(context, listen: false);

      if (widget.editModel != null) {
        provider.populateForEdit(widget.editModel!);
      } else {
        provider.resetForm();
      }

      // Load users if not already loaded
      if (dropDownProvider.staffData.isEmpty) {
        dropDownProvider.getUserDetails(context);
      }
    });
  }

  Future<void> _pickDate(BuildContext context, AdvanceProvider provider) async {
    DateTime initial = DateTime.now();
    try {
      initial = DateFormat('dd MMM yyyy').parse(provider.dateController.text);
    } catch (_) {}

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      provider.dateController.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdvanceProvider>(context);
    final dropDownProvider = Provider.of<DropDownProvider>(context);
    final isEdit = widget.editModel != null;
    final users = dropDownProvider.staffData
        .where((u) => u.workingStatus == '1')
        .toList();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ────────────────────────────────────────────────────
                Row(
                  children: [
                    Text(
                      isEdit ? 'Edit Advance' : 'Add Advance',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── User Dropdown ─────────────────────────────────────────────
                _buildLabel('User *'),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: provider.selectedUserId,
                  isExpanded: true,
                  decoration: _inputDecoration(hintText: 'Select user'),
                  items: users.map((u) {
                    return DropdownMenuItem(
                      value: u.userDetailsId,
                      child: Text(
                        u.userDetailsName,
                        style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      final user =
                          users.firstWhere((u) => u.userDetailsId == val);
                      provider.selectedUserId = user.userDetailsId;
                      provider.selectedUserName = user.userDetailsName;
                    }
                  },
                  validator: (val) =>
                      val == null ? 'Please select a user' : null,
                ),
                const SizedBox(height: 16),

                // ── Date ──────────────────────────────────────────────────────
                _buildLabel('Date *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: provider.dateController,
                  readOnly: true,
                  decoration: _inputDecoration(
                    hintText: 'Select date',
                    suffix: const Icon(Icons.calendar_today_rounded, size: 18),
                  ),
                  onTap: () => _pickDate(context, provider),
                  validator: (val) => (val == null || val.isEmpty)
                      ? 'Please select a date'
                      : null,
                ),
                const SizedBox(height: 16),

                // ── Description ───────────────────────────────────────────────
                _buildLabel('Description'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: provider.descriptionController,
                  maxLines: 2,
                  decoration: _inputDecoration(hintText: 'Enter description'),
                ),
                const SizedBox(height: 16),

                // ── Amount ────────────────────────────────────────────────────
                _buildLabel('Amount *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: provider.amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  decoration: _inputDecoration(hintText: '0.00'),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty)
                      return 'Please enter amount';
                    final amt = double.tryParse(val.trim());
                    if (amt == null || amt <= 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // ── Buttons ───────────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 14, color: Colors.black54),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: provider.isSaving
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;
                                final saved = await provider.saveAdvance(
                                  context,
                                  editId: widget.editModel?.advanceId ?? 0,
                                );
                                if (saved && context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: provider.isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                isEdit ? 'Update' : 'Save',
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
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

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration({String hintText = '', Widget? suffix}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle:
          GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.grey[400]),
      suffixIcon: suffix,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: true,
      fillColor: Colors.grey[50],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.secondaryBlue),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}
