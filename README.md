# CrazyPhoto 360

Aplicación Flutter para administrar eventos y preparar sesiones de cabina 360 en Android. Los videos se procesan y guardan localmente en el teléfono.

## Inicio

1. Instala Flutter 3.50 o posterior.
2. Ejecuta `flutter pub get`.
3. Inicia la aplicación en Android.
4. En el primer inicio, crea la cuenta de administrador.

## Cuentas y eventos

- El inicio de sesión utiliza nombre completo y contraseña de una cuenta local; se solicita cada vez que se abre la app.
- El administrador crea usuarios y gestiona eventos.
- El usuario autenticado crea y configura eventos.
- El asistente consulta eventos y prepara la cabina.
- Los eventos no usan campo de descripción.

## Configuración de la cabina

- Los presets **Normal** y **Lento** se guardan en el evento para uso futuro; por ahora no cambian la velocidad del video.
- Boomerang aparece desactivado.
- Las imágenes de portada y final se pueden seleccionar y guardar en el evento, pero no se añaden al video.
- El overlay PNG y la canción seleccionada sí se agregan durante el procesamiento.
- La pantalla de edición muestra el progreso y permite reintentar si hay un error.
- El resultado se conserva dentro de la app y se copia a la Galería del teléfono.
- `BoothUploadService` queda como punto de extensión, sin realizar subidas a la nube.

## Dependencias principales

- `camera`: vista previa y grabación de video con audio.
- `ffmpeg_kit_flutter_new_min_gpl`: FFmpeg y FFprobe para aplicar overlay, mezclar música y codificar el MP4. Incluye `libx264` bajo licencia GPL; revisa sus obligaciones antes de distribuir la app.
- `video_player`: reproducción del video final.
- `saver_gallery`: copia el archivo a la galería multimedia de Android.
- `permission_handler` y `device_info_plus`: permiso de escritura heredado para Android 9 o anterior.
- `path_provider`: almacenamiento privado local de grabaciones y resultados.

## Archivos principales

- `lib/features/auth/screens/login_screen.dart`: formulario de nombre completo y contraseña.
- `lib/features/users/services/user_service.dart`: búsqueda de cuenta local por nombre completo y verificación del hash de contraseña.
- `lib/features/events/screens/manage_event_screen.dart`: crear, consultar, editar o eliminar eventos.
- `lib/features/events/screens/booth_configuration_screen.dart`: selección de opciones e inicio de grabación.
- `lib/features/events/screens/eventes_screen.dart`: lista de eventos y funciones por rol; no abre la cámara directamente.
- `lib/features/gallery/screens/gallery_screen.dart`: leyenda para el futuro QR y lista de eventos navegable.
- `lib/features/recording/screens/recording_screen.dart`: vista previa y grabación.
- `lib/features/recording/screens/editing_screen.dart`: barra de progreso y estado del procesamiento.
- `lib/features/recording/services/video_processing_service.dart`: FFprobe, overlay, música y exportación local.
- `lib/features/recording/services/video_gallery_service.dart`: guardado en la galería del teléfono.
- `lib/features/recording/screens/edited_video_screen.dart`: reproducción y reintento de guardado.
- `lib/features/recording/services/booth_upload_service.dart`: interfaz vacía para futura subida.
