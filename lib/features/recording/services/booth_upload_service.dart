import 'dart:io';

/// Punto de extensión para conectar después una API o almacenamiento en nube.
abstract interface class BoothUploadService {
  Future<void> upload(File video);
}

/// Mantiene explícito que la aplicación actual solo guarda archivos locales.
class PendingBoothUploadService implements BoothUploadService {
  @override
  Future<void> upload(File video) async {
    throw UnimplementedError(
      'La subida a la nube se conectará en una etapa futura.',
    );
  }
}
