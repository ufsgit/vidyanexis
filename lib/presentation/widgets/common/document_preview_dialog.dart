import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vidyanexis/http/http_urls.dart';

Future<bool?> showDocumentPreviewDialog({
  required BuildContext context,
  required String fileName,
  required Uint8List? bytes,
  required String? mimeType,
  Future<bool> Function()? onUpload,
}) {
  final lower = fileName.toLowerCase();
  final isImage = (mimeType?.startsWith('image/') ?? false) ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.webp');
  final isPdf = (mimeType == 'application/pdf') || lower.endsWith('.pdf');

  bool isUploading = false;

  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return PopScope(
            canPop: !isUploading,
            child: Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  // Preview content
                  Center(
                    child: isImage && bytes != null
                        ? InteractiveViewer(
                            minScale: 0.5,
                            maxScale: 4,
                            child: Image.memory(
                              bytes,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.broken_image,
                                      size: 72, color: Colors.white70),
                                  SizedBox(height: 12),
                                  Text(
                                    'Unable to preview image',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : isPdf && bytes != null && bytes.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.only(
                                    top: 90, bottom: 100, left: 16, right: 16),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: PdfPreview(
                                    build: (format) => bytes,
                                    useActions: false,
                                    canChangeOrientation: false,
                                    canChangePageFormat: false,
                                    canDebug: false,
                                    dynamicLayout: false,
                                    allowPrinting: false,
                                    allowSharing: false,
                                    initialPageFormat: PdfPageFormat.a4,
                                    pdfFileName: fileName,
                                    loadingWidget: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                    onError: (context, error) => Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.picture_as_pdf,
                                              size: 80,
                                              color: Colors.red.shade400),
                                          const SizedBox(height: 12),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 24),
                                            child: Text(
                                              fileName,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : isPdf
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.picture_as_pdf,
                                          size: 80, color: Colors.red.shade400),
                                      const SizedBox(height: 12),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 24),
                                        child: Text(
                                          fileName,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.insert_drive_file,
                                      size: 72, color: Colors.white70),
                                  const SizedBox(height: 12),
                                  Text(
                                    fileName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                  ),

                  // Title
                  Positioned(
                    top: 48,
                    left: 16,
                    right: 60,
                    child: Text(
                      fileName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Close
                  Positioned(
                    top: 40,
                    right: 16,
                    child: IconButton(
                      icon: Icon(
                        Icons.close,
                        color: isUploading ? Colors.white38 : Colors.white,
                        size: 28,
                      ),
                      onPressed: isUploading
                          ? null
                          : () => Navigator.pop(ctx, false),
                    ),
                  ),

                  // Cancel / Upload at bottom
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 40,
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  isUploading ? Colors.grey : Colors.black,
                              backgroundColor:
                                  isUploading ? const Color(0xFFF1F5F9) : Colors.white,
                              side: BorderSide(
                                color: isUploading
                                    ? Colors.grey.shade400
                                    : Colors.black,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: isUploading
                                ? null
                                : () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A7AE8),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                                  const Color(0xFF1A7AE8),
                              disabledForegroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: isUploading
                                ? null
                                : () async {
                                    if (isUploading) return;
                                    setState(() {
                                      isUploading = true;
                                    });
                                    if (onUpload != null) {
                                      try {
                                        final ok = await onUpload();
                                        if (ctx.mounted) {
                                          if (ok) {
                                            Navigator.pop(ctx, true);
                                          } else {
                                            setState(() {
                                              isUploading = false;
                                            });
                                            ScaffoldMessenger.of(ctx)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Failed to upload document. Please try again.'),
                                              ),
                                            );
                                          }
                                        }
                                      } catch (e) {
                                        if (ctx.mounted) {
                                          setState(() {
                                            isUploading = false;
                                          });
                                          ScaffoldMessenger.of(ctx)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Upload failed: ${e.toString().replaceAll('Exception:', '').trim()}',
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    } else {
                                      Navigator.pop(ctx, true);
                                    }
                                  },
                            child: isUploading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Upload',
                                    style: TextStyle(
                                      fontSize: 14,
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
          );
        },
      );
    },
  );
}

/// Opens a viewer for an uploaded document URL: launches PDFs/office documents
/// externally in a new tab/viewer, and displays images in a full-screen dialog.
Future<void> openDocumentViewer(
  BuildContext context,
  String url,
  String title,
) async {
  final resolvedUrl =
      url.startsWith('http') ? url : '${HttpUrls.imgBaseUrl}$url';
  final lower = resolvedUrl.toLowerCase().split('?').first;
  final isNonImageDoc = lower.endsWith('.pdf') ||
      resolvedUrl.toLowerCase().contains('.pdf') ||
      lower.endsWith('.doc') ||
      lower.endsWith('.docx') ||
      lower.endsWith('.xls') ||
      lower.endsWith('.xlsx') ||
      lower.endsWith('.csv');

  if (isNonImageDoc) {
    try {
      final launched = await launchUrl(
        Uri.parse(resolvedUrl),
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open document')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open document: $e')),
        );
      }
    }
    return;
  }

  showDialog(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              child: Image.network(
                resolvedUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      color: Colors.white70,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await launchUrl(
                            Uri.parse(resolvedUrl),
                            mode: LaunchMode.externalApplication,
                            webOnlyWindowName: '_blank',
                          );
                        } catch (_) {}
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open Document'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ),
          Positioned(
            top: 48,
            left: 16,
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    ),
  );
}