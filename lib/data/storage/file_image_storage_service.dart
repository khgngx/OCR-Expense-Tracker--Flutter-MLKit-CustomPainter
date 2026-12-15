import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'image_storage_service.dart';

/// Mobile/desktop implementation: thumbnails are JPEG files in app documents.
class FileImageStorageService implements ImageStorageService {
  FileImageStorageService({this.baseDir});

  final Directory? baseDir;

  Future<Directory> _dir() async {
    final root = baseDir ?? await getApplicationDocumentsDirectory();
    return Directory(p.join(root.path, 'thumbnails')).create(recursive: true);
  }

  @override
  Future<String> saveThumbnail(String receiptId, Uint8List imageBytes) async {
    final safeId = p.basename(receiptId);
    if (safeId.isEmpty || safeId == '.' || safeId == '..') {
      throw ArgumentError.value(receiptId, 'receiptId', 'invalid file id');
    }
    final file = File(p.join((await _dir()).path, '$safeId.jpg'));
    await file.writeAsBytes(makeThumbnailBytes(imageBytes));
    return file.path;
  }

  @override
  Future<Uint8List?> load(String? reference) async {
    if (reference == null || reference.isEmpty) {
      return null;
    }
    try {
      return await File(reference).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> delete(String? reference) async {
    if (reference == null || reference.isEmpty) {
      return;
    }
    try {
      await File(reference).delete();
    } on FileSystemException {
      // Already deleted or unreadable; ignore.
    }
  }
}
