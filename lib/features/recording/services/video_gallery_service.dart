import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saver_gallery/saver_gallery.dart';

class VideoGalleryService {
  Future<void> save(File video) async {
    if (!await video.exists() || await video.length() == 0) {
      throw const FileSystemException('El video final no está disponible.');
    }

    final android = await DeviceInfoPlugin().androidInfo;
    if (android.version.sdkInt <= 28) {
      final permission = await Permission.storage.request();
      if (!permission.isGranted) {
        throw StateError(
          'Concede permiso de almacenamiento para guardar el video en Galería.',
        );
      }
    }

    final result = await SaverGallery.saveFile(
      filePath: video.path,
      fileName: video.uri.pathSegments.last,
      albumPath: 'CrazyPhoto 360/videos',
      skipIfExists: false,
    );
    if (!result.isSuccess) {
      throw StateError(
        result.errorMessage ?? 'Android no pudo guardar el video en Galería.',
      );
    }
  }
}
