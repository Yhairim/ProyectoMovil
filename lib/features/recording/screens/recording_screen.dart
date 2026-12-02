import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/recording/screens/editing_screen.dart';

class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key, this.event});

  final EventModel? event;

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen> {
  CameraController? _camera;
  Timer? _recordingTimer;
  String? _cameraError;
  bool _isRecording = false;
  bool _isStopping = false;
  int _secondsRemaining = 0;

  int get _recordingLimit => (widget.event?.durationSeconds ?? 15).clamp(4, 60);

  @override
  void initState() {
    super.initState();
    _secondsRemaining = _recordingLimit;
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('Este teléfono no tiene cámara.');
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: true,
      );
      _camera = controller;
      await controller.initialize();
      if (mounted) setState(() => _cameraError = null);
    } on CameraException catch (error) {
      if (mounted) {
        setState(() => _cameraError = _cameraErrorMessage(error));
      }
    } catch (error) {
      if (mounted) setState(() => _cameraError = error.toString());
    }
  }

  Future<void> _retryCamera() async {
    final previous = _camera;
    _camera = null;
    await previous?.dispose();
    if (mounted) setState(() => _cameraError = null);
    await _initializeCamera();
  }

  String _cameraErrorMessage(CameraException error) => switch (error.code) {
    'CameraAccessDenied' =>
      'Se necesita permiso para usar la cámara. Revisa los permisos de la app.',
    'AudioAccessDenied' =>
      'Se necesita permiso para usar el micrófono durante la grabación.',
    _ => 'No se pudo iniciar la cámara: ${error.description ?? error.code}',
  };

  Future<void> _startRecording() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized || _isRecording) return;
    try {
      await camera.startVideoRecording();
      if (!mounted) return;
      setState(() {
        _isRecording = true;
        _secondsRemaining = _recordingLimit;
        _cameraError = null;
      });
      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return timer.cancel();
        if (_secondsRemaining <= 1) {
          timer.cancel();
          _stopRecording();
        } else {
          setState(() => _secondsRemaining--);
        }
      });
    } on CameraException catch (error) {
      if (mounted) setState(() => _cameraError = _cameraErrorMessage(error));
    } catch (error) {
      if (mounted) setState(() => _cameraError = 'No se pudo grabar: $error');
    }
  }

  Future<void> _stopRecording() async {
    final camera = _camera;
    if (camera == null || !_isRecording || _isStopping) return;
    _recordingTimer?.cancel();
    setState(() => _isStopping = true);
    try {
      final recording = await camera.stopVideoRecording();
      final documents = await getApplicationDocumentsDirectory();
      final rawDirectory = Directory(p.join(documents.path, 'raw_videos'));
      await rawDirectory.create(recursive: true);
      final source = await File(recording.path).copy(
        p.join(rawDirectory.path, 'raw_${DateTime.now().millisecondsSinceEpoch}.mp4'),
      );
      if (!mounted) return;
      setState(() => _isRecording = false);
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => EditingScreen(
            source: source,
            event: widget.event,
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _isStopping = false;
          _isRecording = false;
          _cameraError = 'No se pudo guardar la grabación temporal: $error';
        });
      }
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      backgroundColor: const Color(0xFF08142E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Cabina 360'),
        automaticallyImplyLeading: !_isRecording && !_isStopping,
      ),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (camera != null && camera.value.isInitialized)
              CameraPreview(camera)
            else
              _cameraPlaceholder(),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: .35),
                      Colors.transparent,
                      Colors.black.withValues(alpha: .75),
                    ],
                    stops: const [0, .42, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              left: 18,
              right: 18,
              child: Text(
                widget.event?.name ?? 'CrazyPhoto 360',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black87)],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_cameraError != null) ...[
                    Text(
                      _cameraError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_isRecording)
                    Text(
                      '00:${_secondsRemaining.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Text(
                      'Hasta $_recordingLimit segundos',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isStopping || camera?.value.isInitialized != true
                          ? null
                          : _isRecording
                          ? _stopRecording
                          : _startRecording,
                      icon: Icon(
                        _isRecording ? Icons.stop_circle_outlined : Icons.circle,
                      ),
                      label: Text(
                        _isStopping
                            ? 'Guardando video...'
                            : _isRecording
                            ? 'Terminar grabación'
                            : 'Iniciar cabina',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _isRecording
                            ? Colors.redAccent
                            : AppColors.cyan,
                        foregroundColor: AppColors.navy,
                        padding: const EdgeInsets.symmetric(vertical: 17),
                      ),
                    ),
                  ),
                  if (_cameraError != null && !_isRecording) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _retryCamera,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar cámara'),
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

  Widget _cameraPlaceholder() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_cameraError == null) ...[
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          const Text('Preparando cámara', style: TextStyle(color: Colors.white)),
        ] else ...[
          const Icon(Icons.camera_alt_outlined, color: Colors.white70, size: 54),
          const SizedBox(height: 12),
          const Text('Vista previa de cámara', style: TextStyle(color: Colors.white70)),
        ],
      ],
    ),
  );
}
