import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vidyanexis/constants/app_colors.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/controller/models/item_model.dart';
import 'package:vidyanexis/controller/settings_provider.dart';

class QuotationItemCard extends StatefulWidget {
  final Item item;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final bool showActions;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final bool isFirstItem;

  const QuotationItemCard({
    super.key,
    required this.item,
    required this.onDelete,
    required this.onEdit,
    this.showActions = true,
    this.onMoveUp,
    this.onMoveDown,
    this.isFirstItem = false,
  });

  @override
  State<QuotationItemCard> createState() => _QuotationItemCardState();
}

class _QuotationItemCardState extends State<QuotationItemCard> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomerDetailsProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final showVastaSplit =
        widget.isFirstItem && settingsProvider.quotationItemAdhyaglobal == 1;

    final cardContent = Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Title and Delete Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (provider.isQuotationFieldVisible(1) ||
                    provider.isQuotationFieldVisible(103)) //item dropdown
                Expanded(
                  child: Text(
                    widget.item.ItemName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textBlack,
                    ),
                  ),
                ),
                if (widget.showActions)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.onMoveUp != null || widget.onMoveDown != null) ...[
                        GestureDetector(
                          onTap: widget.onMoveUp,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              size: 20,
                              color: widget.onMoveUp != null
                                  ? AppColors.primaryBlue
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.onMoveDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Icon(
                              Icons.arrow_downward_rounded,
                              size: 20,
                              color: widget.onMoveDown != null
                                  ? AppColors.primaryBlue
                                  : Colors.grey.shade300,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      GestureDetector(
                        onTap: widget.onDelete,
                        child: Text(
                          'Delete',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textRed,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Details
            if (provider.isQuotationFieldVisible(5)) 
            _buildDetailRow('Quantity', '${widget.item.Quantity} ${widget.item.Unit}'),
            const SizedBox(height: 8),
            if (provider.isQuotationFieldVisible(4)) 
            _buildDetailRow(
                'Unit Price', '₹${widget.item.UnitPrice.toStringAsFixed(2)}'),
            if (widget.item.priceRangeFrom != null && widget.item.priceRangeTo != null) ...[
              const SizedBox(height: 8),
              _buildDetailRow('Price Range',
                  '₹${widget.item.priceRangeFrom} - ₹${widget.item.priceRangeTo}'),
            ],
            const SizedBox(height: 8),
            if (provider.isQuotationFieldVisible(7)|| widget.item.AdditionalGSTRequired == 1) 
            _buildDetailRow('GST', '₹${widget.item.GST.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            if (provider.isQuotationFieldVisible(9)|| widget.item.AdditionalGSTRequired == 1) 
            _buildDetailRow('Total', '₹${widget.item.Amount.toStringAsFixed(2)}'),
            // UI-only Vasta split (first item only) – not saved to API
            // if (showVastaSplit) ...[
            //   const SizedBox(height: 12),
            //   _buildVastaSplit(widget.item),
            // ],
            // hide for now
          ],
        ),
      ),
    );

    if (widget.showActions) {
      return GestureDetector(
        onTap: widget.onEdit,
        child: cardContent,
      );
    } else {
      return cardContent;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label :',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textGrey2,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textBlack.withOpacity(0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVastaSplit(Item item) {
    final base = item.UnitPrice * item.Quantity;
    final part70 = base * 0.70;
    final gst5 = part70 * 0.05;
    final total70 = part70 + gst5;
    final part30 = base * 0.30;
    final gst18 = part30 * 0.18;
    final total30 = part30 + gst18;
    final itemTotal = total70 + total30;

    String r(double v) =>
        '₹${v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2)}';

    Widget row(String label, String calc, String amount, {bool bold = false}) {
      final style = GoogleFonts.plusJakartaSans(
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        fontSize: bold ? 13 : 12,
        color: AppColors.textBlack,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(flex: 4, child: Text(label, style: style)),
            Expanded(
              flex: 3,
              child: Text(calc, style: style, textAlign: TextAlign.right),
            ),
            Expanded(
              flex: 2,
              child: Text(amount, style: style, textAlign: TextAlign.right),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Item 1 - Base Amount: ${r(base)}',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  'Description',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textGrey2,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Calculation',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textGrey2,
                    fontSize: 11,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Amount',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.textGrey2,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 12),
          row('Base Amount', '', r(base)),
          row('70% Amount', '${base.toStringAsFixed(0)} × 70%', r(part70)),
          row('5% GST on 70%', '${part70.toStringAsFixed(0)} × 5%', r(gst5)),
          row(
            '70% Total',
            '${part70.toStringAsFixed(0)} + ${gst5.toStringAsFixed(0)}',
            r(total70),
          ),
          row('30% Balance', '${base.toStringAsFixed(0)} × 30%', r(part30)),
          row(
            '18% GST on 30%',
            '${part30.toStringAsFixed(0)} × 18%',
            r(gst18),
          ),
          row(
            '30% Total',
            '${part30.toStringAsFixed(0)} + ${gst18.toStringAsFixed(0)}',
            r(total30),
          ),
          const Divider(height: 12),
          row(
            'ITEM 1 TOTAL',
            '${total70.toStringAsFixed(0)} + ${total30.toStringAsFixed(0)}',
            r(itemTotal),
            bold: true,
          ),
          const SizedBox(height: 6),
          Text(
            'Final Item 1 Amount  ${r(itemTotal)}',
            style: GoogleFonts.plusJakartaSans(
              color: const Color(0xFF16A34A),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          Text(
            'Including both GST amounts.',
            style: GoogleFonts.plusJakartaSans(
              color: AppColors.textGrey2,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
