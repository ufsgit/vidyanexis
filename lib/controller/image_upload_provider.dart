import 'dart:developer';
import 'package:vidyanexis/core/bloc/base_cubit.dart';
import 'dart:io';
// import 'dart:html' as html;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidyanexis/controller/customer_details_provider.dart';
import 'package:vidyanexis/http/cloudflare_upload.dart';
import 'package:vidyanexis/http/http_requests.dart';
import 'package:vidyanexis/http/http_urls.dart';
import 'package:vidyanexis/http/loader.dart';

class ImageUploadProvider extends BaseControllerCubit {
  ScrollController scrollController = ScrollController();
  TextEditingController docTypeController = TextEditingController();

  final List<Uint8List> _images = []; // List to store images
  final List<Uint8List> _pdfs = []; // List to store PDFs
  final List<Uint8List> _videos = []; // List to store video
  List<Map<String, String>> uploadedFilePaths = [];

  List<Uint8List> get images => _images;
  List<Uint8List> get pdfs => _pdfs;
  int? _selectedDocumentType;
  int? get selectedDocumentType => _selectedDocumentType;
  String customerId = '0';
  final List<Map<String, dynamic>> _fileInfoList = [];
  List<Map<String, dynamic>> get fileInfoList => _fileInfoList;
  List<Map<String, dynamic>> _lastUploadedDocuments = [];
  List<Map<String, dynamic>> get lastUploadedDocuments =>
      _lastUploadedDocuments;
  String? _selectedDocumentTypeName;
  String? get selectedDocumentTypeName => _selectedDocumentTypeName;

  void setCutomerId(String cid) {
    customerId = cid;
  }

  // Method to add files (supports images and PDFs)
  Future<void> addMultipleFile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'csv'
      ],
    );

    if (result != null) {
      for (var platformFile in result.files) {
        Uint8List? fileData;

        // Handle Web and Mobile/Platform paths
        if (platformFile.bytes != null) {
          // For Web
          fileData = platformFile.bytes;
        } else if (platformFile.path != null) {
          // For Android/iOS
          fileData = await File(platformFile.path!).readAsBytes();
        }

        if (fileData != null) {
          // Determine the file type using its content (byte data)
          String fileType = '';
          if (platformFile.bytes != null) {
            fileType = determineFileType(fileData);
          } else if (platformFile.path != null) {
            fileType =
                lookupMimeType(platformFile.path!, headerBytes: fileData) ?? '';
          }
          print(fileType);

          if (fileType == 'application/pdf') {
            _pdfs.add(fileData);
            print('PDF file added: ${platformFile.name}');
          } else if (fileType.startsWith('image/')) {
            _images.add(fileData);
            print('Image file added: ${platformFile.name}');
          } else {
            print('Unsupported file type: ${platformFile.name}');
          }

          // Notify listeners if applicable
          notifyListeners();
        } else {
          print('Unable to read file data for ${platformFile.name}');
        }
      }
    } else {
      print('No file selected.');
    }
  }

  static Future<Map<String, dynamic>?> addFile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'csv'
      ],
    );

    if (result == null || result.files.isEmpty) {
      print('No file selected.');
      return null;
    }

    var platformFile = result.files.first;

    if (kIsWeb) {
      // Web: Use `bytes` instead of `path`
      if (platformFile.bytes != null) {
        return {
          'data': platformFile.bytes,
          'name': platformFile.name
        }; // Return file data and file name for web
      } else {
        print('Error: File has no bytes data.');
        return null;
      }
    } else {
      // Mobile: Use path to access file
      if (platformFile.path != null) {
        final file = File(platformFile.path!);
        final fileData = await file.readAsBytes();
        return {
          'data': fileData,
          'name': platformFile.name
        }; // Return file data and file name for mobile
      } else {
        print('Error: File has no valid path.');
        return null;
      }
    }
  }

  Future<void> addFileMobile() async {
    if (!kIsWeb) {
      await Permission.storage.request();
      await Permission.photos.request();
    }

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: [
        'jpg', 'jpeg', 'png',
        'pdf',
        'doc', 'docx',
        'xls', 'xlsx', 'csv',
        'mp4', 'mkv', 'webm', // videos
      ],
    );

    if (result != null) {
      for (var platformFile in result.files) {
        Uint8List? fileData;

        // Handle Web and Mobile/Platform paths
        if (platformFile.bytes != null) {
          // For Web
          fileData = platformFile.bytes;
        } else if (platformFile.path != null) {
          // For Android/iOS
          fileData = await File(platformFile.path!).readAsBytes();
        }

        if (fileData != null) {
          // Determine the file type using its content (byte data)
          String fileType = '';
          if (platformFile.bytes != null) {
            fileType = determineFileType(fileData);
          } else if (platformFile.path != null) {
            fileType =
                lookupMimeType(platformFile.path!, headerBytes: fileData) ?? '';
          }

          print('Detected fileType: $fileType');
          String ext = platformFile.extension?.toLowerCase() ?? '';

          if (fileType == 'application/pdf' || ext == 'pdf') {
            _pdfs.add(fileData);
            _fileInfoList.add({
              'name': platformFile.name,
              'type': 'pdf',
              'mimeType': 'application/pdf',
              'data': fileData,
              'docTypeId': _selectedDocumentType,
              'docTypeName': _selectedDocumentTypeName,
            });
            print('PDF file added: ${platformFile.name}');
          }

          // ===== IMAGE =====
          else if (fileType.startsWith('image/') ||
              ['jpg', 'jpeg', 'png'].contains(ext)) {
            _images.add(fileData);
            _fileInfoList.add({
              'name': platformFile.name,
              'type': 'image',
              'mimeType': 'image/${ext.isEmpty ? 'jpeg' : ext}',
              'data': fileData,
              'docTypeId': _selectedDocumentType,
              'docTypeName': _selectedDocumentTypeName,
            });
            print('Image file added: ${platformFile.name}');
          }

          // ===== DOCUMENT =====
          else if (['doc', 'docx', 'xls', 'xlsx', 'csv'].contains(ext)) {
            _pdfs.add(
                fileData); // or create a separate _documents list if preferred
            _fileInfoList.add({
              'name': platformFile.name,
              'type': 'document',
              'mimeType': ext,
              'data': fileData,
              'docTypeId': _selectedDocumentType,
              'docTypeName': _selectedDocumentTypeName,
            });
            print('Document file added: ${platformFile.name}');
          }

          // ===== VIDEO (NEW) =====
          else if (fileType.startsWith('video/') ||
              ['mp4', 'mkv', 'webm'].contains(ext)) {
            // Make sure you have a list like: List<Uint8List> _videos = [];
            _videos.add(fileData);

            _fileInfoList.add({
              'name': platformFile.name,
              'type': 'video',
              'mimeType': fileType.isNotEmpty
                  ? fileType
                  : 'video/${ext.isEmpty ? 'mp4' : ext}',
              'data': fileData,
              'docTypeId': _selectedDocumentType,
              'docTypeName': _selectedDocumentTypeName,
            });
            print('Video file added: ${platformFile.name}');
          } else {
            print('Unsupported file type: ${platformFile.name}');
          }

          notifyListeners();
        } else {
          print('Unable to read file data for ${platformFile.name}');
        }
      }
    } else {
      print('No file selected.');
    }
  }

  Future<void> addPhotoMobile({bool allowCamera = false}) async {
    // if (kIsWeb) return;

    if (!await _requestPhotoPermission()) {
      print('Photo permission denied');
      return;
    }

    final ImagePicker picker = ImagePicker();
    final ImageSource source =
        allowCamera ? ImageSource.camera : ImageSource.gallery;

    if (source == ImageSource.camera) {
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        _images.add(bytes);
        _fileInfoList.add({
          'name': photo.name,
          'type': 'image',
          'data': bytes,
          'docTypeId': _selectedDocumentType,
          'docTypeName': _selectedDocumentTypeName,
        });
        notifyListeners();
      }
    } else {
      // Gallery - multi select
      final List<XFile> images = await picker.pickMultiImage(imageQuality: 85);
      for (final xfile in images) {
        final bytes = await xfile.readAsBytes();
        _images.add(bytes);
        _fileInfoList.add({
          'name': xfile.name,
          'type': 'image',
          'data': bytes,
          'docTypeId': _selectedDocumentType,
          'docTypeName': _selectedDocumentTypeName,
        });
      }
      if (images.isNotEmpty) notifyListeners();
    }
  }

  Future<void> addVideoFromCamera() async {
    // if (kIsWeb) return;

    try {
      final ImagePicker picker = ImagePicker();

      print('Opening Android video camera...');

      final XFile? video = await picker.pickVideo(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxDuration: const Duration(minutes: 5),
      );

      if (video == null) {
        print('Video recording cancelled');
        return;
      }

      print('Video path: ${video.path}');
      print('Video name: ${video.name}');

      final Uint8List bytes = await video.readAsBytes();

      final String ext = video.name.contains('.')
          ? video.name.split('.').last.toLowerCase()
          : 'mp4';

      _videos.add(bytes);

      _fileInfoList.add({
        'name': video.name,
        'type': 'video',
        'mimeType': ext == 'mov' ? 'video/quicktime' : 'video/$ext',
        'data': bytes,
        'docTypeId': _selectedDocumentType,
        'docTypeName': _selectedDocumentTypeName,
      });

      notifyListeners();

      print('Video successfully added');
    } on PlatformException catch (e) {
      print('ImagePicker Platform Error: ${e.code}');
      print('Error message: ${e.message}');
    } catch (e, stackTrace) {
      print('Video camera error: $e');
      print(stackTrace);
    }
  }

// Helper method for permission handling (cleaner than inline)
  Future<bool> _requestPhotoPermission() async {
    // Modern Android 13+ uses more granular permissions
    final status = await Permission.photos.request();

    if (status.isGranted) {
      return true;
    }

    // For older Android or iOS fallback
    if (await Permission.storage.isDenied) {
      await Permission.storage.request();
    }

    return await Permission.photos.isGranted;
  }

  // Helper function to determine file type
  String determineFileType(Uint8List data) {
    if (data.isEmpty) return 'unknown';

    // PDF: %PDF
    if (data.length >= 4 &&
        data[0] == 0x25 &&
        data[1] == 0x50 &&
        data[2] == 0x44 &&
        data[3] == 0x46) {
      return 'application/pdf';
    }

    // JPEG: FF D8
    if (data.length >= 2 && data[0] == 0xFF && data[1] == 0xD8) {
      return 'image/jpeg';
    }

    // PNG: 89 50 4E 47
    if (data.length >= 4 &&
        data[0] == 0x89 &&
        data[1] == 0x50 &&
        data[2] == 0x4E &&
        data[3] == 0x47) {
      return 'image/png';
    }

    // MP4 / MOV / M4V (ftyp box)
    if (data.length >= 12 &&
        data[4] == 0x66 && // f
        data[5] == 0x74 && // t
        data[6] == 0x79 && // y
        data[7] == 0x70) {
      // p
      return 'video/mp4';
    }

    // EBML header (used by both WebM and MKV)
    // 1A 45 DF A3
    if (data.length >= 4 &&
        data[0] == 0x1A &&
        data[1] == 0x45 &&
        data[2] == 0xDF &&
        data[3] == 0xA3) {
      // Look further for the DocType string to distinguish WebM vs Matroska
      // Common positions: around offset 0x20 - 0x40
      final header = String.fromCharCodes(
        data.sublist(0, data.length > 64 ? 64 : data.length),
      );

      if (header.contains('webm')) {
        return 'video/webm';
      }
      if (header.contains('matroska')) {
        return 'video/mkv'; // or 'video/mkv'
      }

      // Fallback if we can't find the string
      return 'video/mkv';
    }

    // Old Microsoft Office (doc / xls)
    if (data.length >= 8 &&
        data[0] == 0xD0 &&
        data[1] == 0xCF &&
        data[2] == 0x11 &&
        data[3] == 0xE0 &&
        data[4] == 0xA1 &&
        data[5] == 0xB1 &&
        data[6] == 0x1A &&
        data[7] == 0xE1) {
      return 'application/msword';
    }

    return 'unknown';
  }

  void clearFiles() {
    _images.clear();
    _pdfs.clear();
    _videos.clear();
    _selectedDocumentType = null;
    _fileInfoList.clear();
    uploadedFilePaths.clear();
    _documentDescriptions.clear();
    notifyListeners();
  }

  /// Removes only the files that belong to [docTypeId].
  /// Useful when the user cancels a per-row preview without disturbing
  /// files already staged for other document types.
  void removeFilesForDocType(int docTypeId) {
    _fileInfoList.removeWhere((f) => f['docTypeId'] == docTypeId);
    _images.clear(); // _images / _pdfs mirror _fileInfoList; rebuild them
    _pdfs.clear();
    for (var f in _fileInfoList) {
      final data = f['data'] as Uint8List;
      if (f['type'] == 'pdf' || f['type'] == 'document') {
        _pdfs.add(data);
      } else {
        _images.add(data);
      }
    }
    notifyListeners();
  }

  void removeFileAt(int index) {
    if (index >= 0 && index < _fileInfoList.length) {
      final f = _fileInfoList.removeAt(index);
      final data = f['data'];
      if (data is Uint8List) {
        _images.remove(data);
        _pdfs.remove(data);
      }
      notifyListeners();
    }
  }

  void removeImage(Uint8List image) {
    _images.remove(image);
    notifyListeners();
  }

  void removePdf(Uint8List pdf) {
    _pdfs.remove(pdf);
    notifyListeners();
  }

  // Upload images to AWS
  Future<void> uploadImagesToAws(String taskId, BuildContext context) async {
    if (_images.isEmpty) return;
    await _uploadFilesToAws(_images, 'image/jpeg', taskId, context);
  }

  // Upload PDFs to AWS
  Future<void> uploadPdfsToAws(String taskId, BuildContext context) async {
    if (_pdfs.isEmpty) return;
    await _uploadFilesToAws(_pdfs, 'application/pdf', taskId, context);
  }

  // Upload all files (images and PDFs)
  Future<void> uploadAllFiles(BuildContext context,
      {bool shouldPop = true}) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "0";

      Loader.showLoader(context);

      // Upload Images
      for (var fileData in _images) {
        String? uploadedFilePath =
            await saveToAws(fileData, 'image/jpeg', userId, context);
        if (uploadedFilePath != null) {
          uploadedFilePaths
              .add({'File_Path': HttpUrls.imgBaseUrl + uploadedFilePath});
        } else {
          Loader.stopLoader(context);
          return;
        }
      }

      // Upload PDFs
      for (var fileData in _pdfs) {
        String? uploadedFilePath =
            await saveToAws(fileData, 'application/pdf', userId, context);
        if (uploadedFilePath != null) {
          uploadedFilePaths
              .add({'File_Path': HttpUrls.imgBaseUrl + uploadedFilePath});
        } else {
          Loader.stopLoader(context);
          return;
        }
      }

      await saveImagesApi(context, shouldPop: shouldPop);
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('All Documents uploaded successfully')),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Error uploading documents')),
      );
      print('Error uploading documents: $e');
    } finally {
      Loader.stopLoader(context);
    }
  }

  // Common method to upload files to AWS
  Future<void> _uploadFilesToAws(List<Uint8List> files, String fileType,
      String taskId, BuildContext context,
      {bool shouldPop = true}) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      Loader.showLoader(context);
      for (var fileData in files) {
        String? uploadedFilePath =
            await saveToAws(fileData, fileType, taskId, context);
        if (uploadedFilePath != null) {
          print('$fileType uploaded: $uploadedFilePath');
          uploadedFilePaths
              .add({'File_Path': HttpUrls.imgBaseUrl + uploadedFilePath});
        } else {
          print('Upload failed for $fileType');
          Loader.stopLoader(context);
          return;
        }
      }
      await saveImagesApi(context, shouldPop: shouldPop);
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('All Documents uploaded successfully')),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Error uploading $fileType')),
      );
      print('Error uploading $fileType: $e');
    } finally {
      Loader.stopLoader(context);
    }
  }

  // Save a single file to AWS
  Future<String?> saveToAws(Uint8List fileData, String fileType, String taskId,
      BuildContext context) async {
    try {
      final String? uploadedFilePath =
          await CloudflareUpload.uploadToCloudflare(
              fileData, fileType, taskId, context);
      return uploadedFilePath;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Upload Failed')),
        );
      }
      print('Error uploading to AWS: $e');
      return null;
    }
  }

  Future<void> saveImagesApi(BuildContext context,
      {bool shouldPop = true}) async {
    print(uploadedFilePaths);
    print(_selectedDocumentType);
    print(customerId);

    final customerDetailsProvider =
        context.read<CustomerDetailsProvider>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "0";
      String userName = preferences.getString('userName') ?? "";

      final response = await HttpRequest.httpPostRequest(
          endPoint: HttpUrls.saveImage,
          bodyData: {
            "Images_Id": 0,
            "Customer_Id": customerId,
            "Document_Type_Id": _selectedDocumentType ?? 0,
            "File_Paths": uploadedFilePaths,
            "User_Details_Id": userId,
            "Description": getDescription(_selectedDocumentType),
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        log('Success');

        clearFiles();
        print(data);

        if (customerId.isNotEmpty && customerId != '0') {
          customerDetailsProvider.getDocument(customerId, context,
              forceRefresh: true);
        }

        if (shouldPop) {
          navigator.pop(true);
        }
      } else {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  void updateDocumentType(int newValue, String? taskTypeName) {
    _selectedDocumentType = newValue;
    _selectedDocumentTypeName = taskTypeName;
    print(_selectedDocumentType);
    notifyListeners();
  }

  Future<List<String>> uploadAllDocumentsGrouped(
    BuildContext context, {
    bool shouldPop = true,
    String? taskId,
  }) async {
    final customerDetailsProvider =
        context.read<CustomerDetailsProvider>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final List<String> uploadedUrls = [];

    try {
      if (_fileInfoList.isEmpty) return [];

      SharedPreferences preferences = await SharedPreferences.getInstance();
      String userId = preferences.getString('userId') ?? "0";

      Map<int?, List<Map<String, dynamic>>> groupedFiles = {};
      for (var file in _fileInfoList) {
        int? typeId = file['docTypeId'];
        groupedFiles.putIfAbsent(typeId, () => []).add(file);
      }

      bool anySuccess = false;
      bool skippedInvalidType = false;
      final List<Map<String, dynamic>> uploadedDocResults = [];

      for (var entry in groupedFiles.entries) {
        int? typeId = entry.key;

        // â”€â”€ Guard: never send Document_Type_Id 0 or null to the API â”€â”€
        if (typeId == null || typeId == 0) {
          debugPrint(
              '[ImageUploadProvider] Skipping ${entry.value.length} file(s) '
              'with invalid Document_Type_Id ($typeId). '
              'Check that updateDocumentType() is called before addFileMobile().');
          skippedInvalidType = true;
          continue;
        }

        List<Map<String, dynamic>> files = entry.value;
        List<Map<String, String>> currentUploadedPaths = [];

        for (var file in files) {
          Uint8List fileData = file['data'];
          String mimeType = file['mimeType'] ??
              (file['type'] == 'pdf' ? 'application/pdf' : 'image/jpeg');

          String? uploadedPath =
              await saveToAws(fileData, mimeType, userId, context);
          if (uploadedPath != null) {
            final fullUrl = HttpUrls.imgBaseUrl + uploadedPath;
            currentUploadedPaths.add({'File_Path': fullUrl});
            uploadedUrls.add(fullUrl);
          }
        }

        if (currentUploadedPaths.isNotEmpty) {
          final response = await HttpRequest.httpPostRequest(
            endPoint: HttpUrls.saveImage,
            bodyData: {
              "Images_Id": 0,
              "Customer_Id": customerId,
              "Document_Type_Id": typeId,
              "File_Paths": currentUploadedPaths,
              "User_Details_Id": userId,
              "Description": getDescription(typeId),
              "TaskId": int.tryParse(taskId ?? "0") ?? 0,
            },
          );

          if (response != null && response.statusCode == 200) {
            anySuccess = true;
            String docTypeName = files.first['docTypeName']?.toString() ?? '';
            String firstUrl = currentUploadedPaths.first['File_Path'] ?? '';
            uploadedDocResults.add({
              'documentTypeId': typeId,
              'documentTypeName': docTypeName,
              'url': firstUrl,
              'urls': currentUploadedPaths
                  .map((p) => p['File_Path'] as String)
                  .toList(),
            });
          }
        }
      }

      if (skippedInvalidType && !anySuccess) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Upload skipped: document type not selected. '
                'Please select a document type before uploading.'),
          ),
        );
        return [];
      }

      if (anySuccess) {
        _lastUploadedDocuments = List.from(uploadedDocResults);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Documents uploaded successfully')),
        );
        clearFiles();
        if (customerId.isNotEmpty && customerId != '0') {
          customerDetailsProvider.getDocument(customerId, context,
              forceRefresh: true);
        }
        if (shouldPop) navigator.pop(uploadedDocResults);
        return uploadedUrls;
      } else {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Failed to upload some documents')),
        );
        return [];
      }
    } catch (e) {
      print('Error in uploadAllDocumentsGrouped: $e');
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('An error occurred during upload')),
      );
      return [];
    }
  }

  // Descriptions per document type
  final Map<int, String> _documentDescriptions = {};
  Map<int, String> get documentDescriptions => _documentDescriptions;

  void updateDescription(int docTypeId, String description) {
    _documentDescriptions[docTypeId] = description;
    notifyListeners();
  }

  String getDescription(int? docTypeId) {
    if (docTypeId == null) return '';
    return _documentDescriptions[docTypeId] ?? '';
  }
}
