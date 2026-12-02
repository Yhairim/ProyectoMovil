import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/recording/services/video_gallery_service.dart';

class EditedVideoScreen extends StatefulWidget {
  const EditedVideoScreen({
    super.key,
    required this.video,
    required this.event,
    required this.savedToGallery,
    this.galleryError,
  });

  final File video;
  final EventModel? event;
  final bool savedToGallery;
  final String? galleryError;

  @override
  State<EditedVideoScreen> createState() => _EditedVideoScreenState();
}

class _EditedVideoScreenState extends State<EditedVideoScreen> {
  final _gallery = VideoGalleryService();
  late final VideoPlayerController _player;
  late bool _savedToGallery;
  String? _galleryError;
  String? _playerError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _savedToGallery = widget.savedToGallery;
    _galleryError = widget.galleryError;
    _player = VideoPlayerController.file(widget.video)
      ..initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((Object error) {
        if (mounted) setState(() => _playerError = error.toString());
      })
      ..addListener(_refreshPlayer);
  }

  void _refreshPlayer() {
    if (mounted) setState(() {});
  }

  Future<void> _saveToGallery() async {
    if (_saving || _savedToGallery) return;
    setState(() {
      _saving = true;
      _galleryError = null;
    });
    try {
      await _gallery.save(widget.video);
      if (mounted) setState(() => _savedToGallery = true);
    } catch (error) {
      if (mounted) setState(() => _galleryError = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _seek(double milliseconds) =>
      _player.seekTo(Duration(milliseconds: milliseconds.round()));

  String _time(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _player.removeListener(_refreshPlayer);
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialized = _player.value.isInitialized;
    final duration = initialized ? _player.value.duration : Duration.zero;
    final position = initialized ? _player.value.position : Duration.zero;
    final maximum = duration.inMilliseconds.toDouble().clamp(1, double.infinity).toDouble();
    final sliderValue = position.inMilliseconds.toDouble().clamp(0, maximum).toDouble();
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080808),
        foregroundColor: Colors.white,
        title: const Text('Video final'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _playerError != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No se pudo abrir el video: $_playerError',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      )
                    : initialized
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          AspectRatio(
                            aspectRatio: _player.value.aspectRatio,
                            child: VideoPlayer(_player),
                          ),
                          IconButton.filledTonal(
                            onPressed: () => _player.value.isPlaying
                                ? _player.pause()
                                : _player.play(),
                            iconSize: 44,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black45,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.all(20),
                            ),
                            icon: Icon(
                              _player.value.isPlaying
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            ),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              child: Column(
                children: [
                  if (initialized) ...[
                    Row(
                      children: [
                        Text(_time(position), style: const TextStyle(color: Colors.white70)),
                        Expanded(
                          child: Slider(
                            value: sliderValue,
                            min: 0,
                            max: maximum,
                            onChanged: _seek,
                            activeColor: const Color(0xFF448CFF),
                          ),
                        ),
                        Text(_time(duration), style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    Text(
                      widget.event?.name ?? 'CrazyPhoto 360',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saving || _savedToGallery ? null : _saveToGallery,
                      icon: Icon(
                        _savedToGallery
                            ? Icons.check_circle_outline
                            : Icons.download_outlined,
                      ),
                      label: Text(
                        _saving
                            ? 'Guardando en Galería...'
                            : _savedToGallery
                            ? 'Guardado en Galería'
                            : 'Guardar en Galería',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.cyan,
                        foregroundColor: AppColors.navy,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                  if (_galleryError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'El video sigue guardado dentro de la app. $_galleryError',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.orangeAccent),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
