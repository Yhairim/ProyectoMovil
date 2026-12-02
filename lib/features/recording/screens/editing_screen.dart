import 'dart:io';

import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/recording/services/video_gallery_service.dart';
import 'package:proyecto/features/recording/services/video_processing_service.dart';
import 'package:proyecto/features/recording/screens/edited_video_screen.dart';

class EditingScreen extends StatefulWidget {
  const EditingScreen({
    super.key,
    required this.source,
    required this.event,
  });

  final File source;
  final EventModel? event;

  @override
  State<EditingScreen> createState() => _EditingScreenState();
}

class _EditingScreenState extends State<EditingScreen> {
  final _processor = VideoProcessingService();
  final _gallery = VideoGalleryService();
  double _progress = 0;
  int _stage = 1;
  String? _error;
  bool _running = false;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _process());
  }

  Future<void> _process() async {
    if (_running) return;
    setState(() {
      _running = true;
      _cancelling = false;
      _error = null;
      _progress = 0;
      _stage = 1;
    });
    try {
      final edited = await _processor.process(
        source: widget.source,
        event: widget.event ?? _defaultEvent,
        onProgress: (progress, stage) {
          if (!mounted) return;
          setState(() {
            _progress = progress;
            _stage = stage;
          });
        },
      );
      var savedToGallery = false;
      String? saveError;
      try {
        await _gallery.save(edited);
        savedToGallery = true;
      } catch (error) {
        saveError = error.toString();
      }
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EditedVideoScreen(
            video: edited,
            event: widget.event,
            savedToGallery: savedToGallery,
            galleryError: saveError,
          ),
        ),
      );
    } on VideoProcessingCancelled {
      if (mounted) {
        setState(() {
          _running = false;
          _error = 'Se canceló la edición. El video original sigue guardado.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _running = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _cancel() async {
    if (!_running || _cancelling) return;
    setState(() => _cancelling = true);
    await _processor.cancel();
  }

  @override
  void dispose() {
    _processor.cancel();
    super.dispose();
  }

  EventModel get _defaultEvent => EventModel(
    name: 'CrazyPhoto 360',
    eventType: 'Evento',
    location: '',
    date: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF08142E),
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF101B3C), Color(0xFF183F86), Color(0xFF101B3C)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: 440,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [AppColors.cyan, AppColors.purple],
                      ),
                    ),
                    child: const Icon(
                      Icons.movie_creation_outlined,
                      color: AppColors.navy,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    _error == null
                        ? 'Estamos preparando tu video'
                        : 'No pudimos terminar el video',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _error == null
                        ? 'Puede tardar un poco. Mantén la app abierta mientras terminamos.'
                        : 'Tu grabación original sigue guardada. Puedes volver a intentarlo.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, height: 1.45),
                  ),
                  const SizedBox(height: 30),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _running ? _progress : 0,
                      minHeight: 12,
                      backgroundColor: Colors.black26,
                      color: AppColors.cyan,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _error == null ? _stageLabel : 'Revisa el mensaje',
                        style: const TextStyle(color: Color(0xFFBBD8FF)),
                      ),
                      Text(
                        '${(_progress * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.orangeAccent),
                    ),
                  ],
                  const SizedBox(height: 26),
                  if (_running)
                    TextButton.icon(
                      onPressed: _cancelling ? null : _cancel,
                      icon: const Icon(Icons.cancel_outlined),
                      label: Text(_cancelling ? 'Cancelando...' : 'Cancelar'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                      ),
                    )
                  else if (_error != null) ...[
                    FilledButton.icon(
                      onPressed: _process,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Intentar de nuevo'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.cyan,
                        foregroundColor: AppColors.navy,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Volver'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  String get _stageLabel => switch (_stage) {
    1 => 'Preparando el video',
    2 => 'Aplicando los elementos',
    _ => 'Guardando el resultado',
  };
}
