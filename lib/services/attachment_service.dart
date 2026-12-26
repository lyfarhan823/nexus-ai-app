import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/app_models.dart';

/// Handles photo/camera, PDF/document, and code file attachments.
class AttachmentService {
  final ImagePicker _imagePicker = ImagePicker();
  final Uuid _uuid = const Uuid();

  Future<MessageAttachment?> pickPhoto({bool fromCamera = false}) async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return null;
      final size = await file.length();
      return MessageAttachment(
        id: _uuid.v4(),
        name: file.name,
        kind: AttachmentKind.photo,
        path: file.path,
        sizeBytes: size,
      );
    } catch (_) {
      return null;
    }
  }

  Future<MessageAttachment?> pickDocument() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'md', 'csv'],
      );
      if (file == null) return null;
      final size = file.lengthSync() ?? await file.length();
      return MessageAttachment(
        id: _uuid.v4(),
        name: file.name,
        kind: AttachmentKind.document,
        path: file.path,
        sizeBytes: size,
      );
    } catch (_) {
      return null;
    }
  }

  Future<MessageAttachment?> pickCodeFile() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: [
          'dart',
          'py',
          'js',
          'ts',
          'tsx',
          'jsx',
          'json',
          'yaml',
          'yml',
          'kt',
          'java',
          'html',
          'css',
          'sh',
          'xml',
        ],
      );
      if (file == null) return null;
      final size = file.lengthSync() ?? await file.length();
      return MessageAttachment(
        id: _uuid.v4(),
        name: file.name,
        kind: AttachmentKind.code,
        path: file.path,
        sizeBytes: size,
      );
    } catch (_) {
      return null;
    }
  }
}
