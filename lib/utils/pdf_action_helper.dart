import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';
import 'package:vidyanexis/utils/file_downloader.dart';

class PdfActionHelper {
  /// Shows a modal bottom sheet with PDF actions: View/Print, Share to WhatsApp, Share via Email.
  static void showPdfOptions({
    required BuildContext context,
    required String title,
    Future<Uint8List> Function()? onGenerate,
    Future<Uint8List> Function(void Function(int received, int total) onProgress)?
        onGenerateWithProgress,
    String? pdfUrl,
    String? fileName,
    PdfPageFormat format = PdfPageFormat.a4,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.print, color: Colors.blue),
                title: const Text('View / Print'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (onGenerateWithProgress != null) {
                    try {
                      final bytes = await _runWithProgressDialog(
                        context: context,
                        title: title,
                        task: onGenerateWithProgress,
                      );
                      if (bytes.isNotEmpty) {
                        await Printing.layoutPdf(
                          onLayout: (format) async => bytes,
                          name: fileName ?? 'document.pdf',
                          format: format,
                        );
                      }
                    } catch (e) {
                      debugPrint('Error printing PDF: $e');
                    }
                  } else if (onGenerate != null) {
                    await Loader.showLoader(context);
                    try {
                      final bytes = await onGenerate();
                      Loader.stopLoader(context);
                      await Printing.layoutPdf(
                        onLayout: (format) async => bytes,
                        name: fileName ?? 'document.pdf',
                        format: format,
                      );
                    } catch (e) {
                      Loader.stopLoader(context);
                      debugPrint('Error printing PDF: $e');
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.blue),
                title: const Text('Share PDF Document'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (onGenerateWithProgress != null) {
                    try {
                      final bytes = await _runWithProgressDialog(
                        context: context,
                        title: title,
                        task: onGenerateWithProgress,
                      );
                      if (bytes.isNotEmpty) {
                        await Printing.sharePdf(
                          bytes: bytes,
                          filename:
                              fileName ?? '${title.replaceAll(' ', '_')}.pdf',
                        );
                      }
                    } catch (e) {
                      debugPrint('Error sharing PDF: $e');
                    }
                    return;
                  }
                  await Loader.showLoader(context);
                  try {
                    Uint8List? bytes;
                    if (onGenerate != null) {
                      bytes = await onGenerate();
                    } else if (pdfUrl != null) {
                      final fullUrl = pdfUrl.startsWith('http')
                          ? pdfUrl
                          : '${HttpUrls.baseUrl}$pdfUrl';
                      final response = await dio.Dio().get<Uint8List>(
                        fullUrl,
                        options:
                            dio.Options(responseType: dio.ResponseType.bytes),
                      );
                      bytes = response.data;
                    }

                    if (bytes != null && bytes.isNotEmpty) {
                      Loader.stopLoader(context);
                      await Printing.sharePdf(
                        bytes: bytes,
                        filename:
                            fileName ?? '${title.replaceAll(' ', '_')}.pdf',
                      );
                    }
                  } catch (e) {
                    debugPrint('Error sharing PDF: $e');
                  } finally {
                    Loader.stopLoader(context);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.download, color: Colors.blue),
                title: const Text('Download PDF'),
                onTap: () {
                  Navigator.pop(ctx);
                  _downloadPdf(
                    context: context,
                    title: title,
                    onGenerate: onGenerate,
                    onGenerateWithProgress: onGenerateWithProgress,
                    pdfUrl: pdfUrl,
                    fileName: fileName,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows a modal bottom sheet with ONLY share actions: WhatsApp and Email.
  /// Shares the ACTUAL PDF file (not a link).
  static void showShareOptions({
    required BuildContext context,
    required String title,
    Future<Uint8List> Function()? onGenerate,
    Future<Uint8List> Function(void Function(int received, int total) onProgress)?
        onGenerateWithProgress,
    String? pdfUrl,
    String? fileName,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  'Share $title',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.share, color: Colors.blue),
                title: const Text('Share PDF Document'),
                subtitle: const Text('Direct PDF File'),
                onTap: () async {
                  Navigator.pop(ctx);
                  if (onGenerateWithProgress != null) {
                    try {
                      final bytes = await _runWithProgressDialog(
                        context: context,
                        title: title,
                        task: onGenerateWithProgress,
                      );
                      if (bytes.isNotEmpty) {
                        await Printing.sharePdf(
                          bytes: bytes,
                          filename:
                              fileName ?? '${title.replaceAll(' ', '_')}.pdf',
                        );
                      }
                    } catch (e) {
                      debugPrint('Error sharing PDF: $e');
                    }
                    return;
                  }
                  await Loader.showLoader(context);
                  try {
                    Uint8List? bytes;
                    if (onGenerate != null) {
                      bytes = await onGenerate();
                    } else if (pdfUrl != null) {
                      final fullUrl = pdfUrl.startsWith('http')
                          ? pdfUrl
                          : '${HttpUrls.baseUrl}$pdfUrl';
                      final response = await dio.Dio().get<Uint8List>(
                        fullUrl,
                        options:
                            dio.Options(responseType: dio.ResponseType.bytes),
                      );
                      bytes = response.data;
                    }

                    if (bytes != null && bytes.isNotEmpty) {
                      Loader.stopLoader(context);
                      await Printing.sharePdf(
                        bytes: bytes,
                        filename:
                            fileName ?? '${title.replaceAll(' ', '_')}.pdf',
                      );
                    }
                  } catch (e) {
                    debugPrint('Error sharing PDF: $e');
                  } finally {
                    Loader.stopLoader(context);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.download, color: Colors.blue),
                title: const Text('Download PDF'),
                subtitle: const Text('Save to device'),
                onTap: () {
                  Navigator.pop(ctx);
                  _downloadPdf(
                    context: context,
                    title: title,
                    onGenerate: onGenerate,
                    onGenerateWithProgress: onGenerateWithProgress,
                    pdfUrl: pdfUrl,
                    fileName: fileName,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  static Future<Uint8List> _runWithProgressDialog({
    required BuildContext context,
    required String title,
    required Future<Uint8List> Function(
            void Function(int received, int total) onProgress)
        task,
  }) async {
    final progressNotifier = ValueNotifier<double?>(null);
    bool dialogOpen = true;
    BuildContext? dialogContext;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) {
        dialogContext = ctx;
        return PopScope(
          canPop: false,
          child: Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ValueListenableBuilder<double?>(
                  valueListenable: progressNotifier,
                  builder: (context, value, _) {
                    final percentText = value != null
                        ? '${(value * 100).clamp(0, 100).toInt()}%'
                        : 'Downloading...';
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEBF2FF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.download_rounded,
                                size: 20,
                                color: Color(0xFF0052FF),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              percentText,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0052FF),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE2E8F0),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF0052FF),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    ).whenComplete(() => dialogOpen = false);

    try {
      return await task((received, total) {
        if (total > 0) {
          progressNotifier.value = (received / total).clamp(0.0, 1.0);
        }
      });
    } finally {
      if (dialogOpen && dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }
      progressNotifier.dispose();
    }
  }

  static Future<void> _downloadPdf({
    required BuildContext context,
    required String title,
    Future<Uint8List> Function()? onGenerate,
    Future<Uint8List> Function(void Function(int received, int total) onProgress)?
        onGenerateWithProgress,
    String? pdfUrl,
    String? fileName,
  }) async {
    if (onGenerateWithProgress != null) {
      try {
        final bytes = await _runWithProgressDialog(
          context: context,
          title: title,
          task: onGenerateWithProgress,
        );
        if (bytes.isNotEmpty) {
          final resolvedName = fileName ?? '${title.replaceAll(' ', '_')}.pdf';
          if (kIsWeb || Platform.isAndroid) {
            try {
              await FileDownloader.saveFile(bytes, resolvedName);
              if (!kIsWeb && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Downloaded to Downloads folder'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (_) {
              await Printing.sharePdf(bytes: bytes, filename: resolvedName);
            }
          } else {
            await Printing.sharePdf(bytes: bytes, filename: resolvedName);
          }
        }
      } catch (e) {
        debugPrint('Error downloading PDF: $e');
      }
      return;
    }

    await Loader.showLoader(context);
    try {
      Uint8List? bytes;
      if (onGenerate != null) {
        bytes = await onGenerate();
      } else if (pdfUrl != null) {
        final fullUrl =
            pdfUrl.startsWith('http') ? pdfUrl : '${HttpUrls.baseUrl}$pdfUrl';
        final response = await dio.Dio().get<Uint8List>(
          fullUrl,
          options: dio.Options(responseType: dio.ResponseType.bytes),
        );
        bytes = response.data;
      }

      if (bytes != null && bytes.isNotEmpty) {
        final resolvedName = fileName ?? '${title.replaceAll(' ', '_')}.pdf';

        if (kIsWeb || Platform.isAndroid) {
          try {
            await FileDownloader.saveFile(bytes, resolvedName);
            Loader.stopLoader(context);
            if (!kIsWeb && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Downloaded to Downloads folder'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e) {
            Loader.stopLoader(context);
            await Printing.sharePdf(bytes: bytes, filename: resolvedName);
          }
        } else {
          Loader.stopLoader(context);
          await Printing.sharePdf(bytes: bytes, filename: resolvedName);
        }
      } else {
        Loader.stopLoader(context);
      }
    } catch (e) {
      Loader.stopLoader(context);
      debugPrint('Error downloading PDF: $e');
    }
  }
}
