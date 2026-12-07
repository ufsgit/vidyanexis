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
  return showMultiDocumentPreviewDialog(
    context: context,
    files: [
      {
        'name': fileName,
        'data': bytes,
        'mimeType': mimeType,
      }
    ],
    onUpload: onUpload,
  );
}

Future<bool?> showMultiDocumentPreviewDialog({
  required BuildContext context,
  required List<Map<String, dynamic>> files,
  Future<bool> Function()? onUpload,
  Future<List<Map<String, dynamic>>?> Function()? onAddMoreCamera,
  Future<List<Map<String, dynamic>>?> Function()? onAddMoreFiles,
}) {
  if (files.isEmpty) return Future.value(false);

  List<Map<String, dynamic>> currentFiles = List<Map<String, dynamic>>.from(files);
  int currentIndex = 0;
  bool isUploading = false;

  Widget buildPreviewBody(Map<String, dynamic> file) {
    final fileName = file['name'] as String? ?? 'document';
    final bytes = file['data'] as Uint8List?;
    final mimeType = file['mimeType'] as String?;

    final lower = fileName.toLowerCase();
    final isImage = (mimeType?.startsWith('image/') ?? false) ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');
    final isPdf = (mimeType == 'application/pdf') || lower.endsWith('.pdf');

    if (isImage && bytes != null) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4,
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 72, color: Colors.white70),
              SizedBox(height: 12),
              Text(
                'Unable to preview image',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (isPdf && bytes != null && bytes.isNotEmpty) {
      return Padding(
        padding:
            const EdgeInsets.only(top: 90, bottom: 100, left: 16, right: 16),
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
              child: CircularProgressIndicator(color: Colors.white),
            ),
            onError: (context, error) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.picture_as_pdf,
                      size: 80, color: Colors.red.shade400),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      fileName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (isPdf) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.picture_as_pdf, size: 80, color: Colors.red.shade400),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              fileName,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.insert_drive_file, size: 72, color: Colors.white70),
        const SizedBox(height: 12),
        Text(
          fileName,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      ],
    );
  }

  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final currentFile = currentFiles[currentIndex];
          final fileName = currentFile['name'] as String? ?? 'document';
          final hasMultiple = currentFiles.length > 1;

          return PopScope(
            canPop: !isUploading,
            child: Dialog(
              backgroundColor: Colors.black,
              insetPadding: EdgeInsets.zero,
              child: Stack(
                children: [
                  // Preview content
                  Center(
                    key: ValueKey('preview_$currentIndex'),
                    child: buildPreviewBody(currentFile),
                  ),

                  // Title & counter
                  Positioned(
                    top: 48,
                    left: 16,
                    right: 60,
                    child: Row(
                      children: [
                        if (hasMultiple) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${currentIndex + 1} / ${currentFiles.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        Expanded(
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
                      ],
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
                      onPressed:
                          isUploading ? null : () => Navigator.pop(ctx, false),
                    ),
                  ),

                  // Left Arrow
                  if (hasMultiple && currentIndex > 0)
                    Positioned(
                      left: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: const Icon(Icons.chevron_left,
                                color: Colors.white, size: 32),
                            onPressed: isUploading
                                ? null
                                : () {
                                    setState(() {
                                      currentIndex--;
                                    });
                                  },
                          ),
                        ),
                      ),
                    ),

                  // Right Arrow
                  if (hasMultiple && currentIndex < currentFiles.length - 1)
                    Positioned(
                      right: 12,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: const Icon(Icons.chevron_right,
                                color: Colors.white, size: 32),
                            onPressed: isUploading
                                ? null
                                : () {
                                    setState(() {
                                      currentIndex++;
                                    });
                                  },
                          ),
                        ),
                      ),
                    ),

                  // Bottom Actions: Cancel / + Camera / Upload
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
                              backgroundColor: isUploading
                                  ? const Color(0xFFF1F5F9)
                                  : Colors.white,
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
                        if (onAddMoreCamera != null) ...[
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white12,
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: isUploading
                                ? null
                                : () async {
                                    final updated = await onAddMoreCamera();
                                    if (ctx.mounted &&
                                        updated != null &&
                                        updated.isNotEmpty) {
                                      setState(() {
                                        currentFiles = updated;
                                        currentIndex = currentFiles.length - 1;
                                      });
                                    }
                                  },
                            icon: const Icon(Icons.camera_alt, size: 18),
                            label: const Text('+ Photo'),
                          ),
                        ],
                        if (onAddMoreFiles != null) ...[
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white12,
                              side: const BorderSide(color: Colors.white54),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: isUploading
                                ? null
                                : () async {
                                    final updated = await onAddMoreFiles();
                                    if (ctx.mounted &&
                                        updated != null &&
                                        updated.isNotEmpty) {
                                      setState(() {
                                        currentFiles = updated;
                                        currentIndex = currentFiles.length - 1;
                                      });
                                    }
                                  },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add'),
                          ),
                        ],
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A7AE8),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFF1A7AE8),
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
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Text(
                                    hasMultiple
                                        ? 'Upload (${currentFiles.length})'
                                        : 'Upload',
                                    style: const TextStyle(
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

/// Opens a viewer for a single uploaded document URL.
Future<void> openDocumentViewer(
  BuildContext context,
  String url,
  String title,
) {
  return openMultiDocumentViewer(context, [url], title);
}

/// Opens a viewer for one or more uploaded document URLs with left/right arrows.
Future<void> openMultiDocumentViewer(
  BuildContext context,
  List<String> urls,
  String title, {
  int initialIndex = 0,
}) async {
  if (urls.isEmpty) return;

  String resolveUrl(String raw) =>
      raw.startsWith('http') ? raw : '${HttpUrls.imgBaseUrl}$raw';

  bool isNonImage(String resolvedUrl) {
    final lower = resolvedUrl.toLowerCase().split('?').first;
    return lower.endsWith('.pdf') ||
        resolvedUrl.toLowerCase().contains('.pdf') ||
        lower.endsWith('.doc') ||
        lower.endsWith('.docx') ||
        lower.endsWith('.xls') ||
        lower.endsWith('.xlsx') ||
        lower.endsWith('.csv');
  }

  // If there is only a single non-image document, keep the direct launch behaviour
  if (urls.length == 1 && isNonImage(resolveUrl(urls.first))) {
    final resolvedUrl = resolveUrl(urls.first);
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

  int currentIndex = initialIndex.clamp(0, urls.length - 1);

  if (!context.mounted) return;
  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) {
        final resolvedUrl = resolveUrl(urls[currentIndex]);
        final nonImage = isNonImage(resolvedUrl);
        final hasMultiple = urls.length > 1;

        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              Center(
                key: ValueKey('viewer_$currentIndex'),
                child: nonImage
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.insert_drive_file_outlined,
                            color: Colors.white70,
                            size: 64,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              resolvedUrl.split('/').last,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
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
                      )
                    : InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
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
                right: 60,
                child: Row(
                  children: [
                    if (hasMultiple)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${currentIndex + 1} / ${urls.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasMultiple && currentIndex > 0)
                Positioned(
                  left: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(Icons.chevron_left,
                            color: Colors.white, size: 32),
                        onPressed: () {
                          setState(() {
                            currentIndex--;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              if (hasMultiple && currentIndex < urls.length - 1)
                Positioned(
                  right: 12,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Material(
                      color: Colors.black54,
                      shape: const CircleBorder(),
                      child: IconButton(
                        icon: const Icon(Icons.chevron_right,
                            color: Colors.white, size: 32),
                        onPressed: () {
                          setState(() {
                            currentIndex++;
                          });
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
