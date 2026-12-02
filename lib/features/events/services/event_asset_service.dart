import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class EventAssetService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<String?> pickImage(String assetType) async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 92,
    );
    if (image == null) return null;
    final bytes = await image.readAsBytes();
    return _saveBytes(bytes, image.name, assetType);
  }

  Future<String?> pickMusic() async {
    final file = await FilePicker.pickFile(type: FileType.audio);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return _saveBytes(bytes, file.name, 'music');
  }

  Future<String> _saveBytes(
    List<int> bytes,
    String name,
    String category,
  ) async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, 'event_assets'));
    await directory.create(recursive: true);
    final extension = p.extension(name).toLowerCase();
    final safeExtension = extension.isEmpty ? '.bin' : extension;
    final fileName =
        '${category}_${DateTime.now().microsecondsSinceEpoch}'
        '$safeExtension';
    final destination = File(p.join(directory.path, fileName));
    await destination.writeAsBytes(bytes, flush: true);
    return destination.path;
  }

  Future<void> removeFile(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
