import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/recording/screens/recording_screen.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/events/services/event_asset_service.dart';
import 'package:proyecto/features/events/services/event_service.dart';

class BoothConfigurationScreen extends StatefulWidget {
  const BoothConfigurationScreen({
    super.key,
    required this.user,
    required this.event,
  });

  final UserModel user;
  final EventModel event;

  @override
  State<BoothConfigurationScreen> createState() =>
      _BoothConfigurationScreenState();
}

class _BoothConfigurationScreenState extends State<BoothConfigurationScreen> {
  final _assets = EventAssetService();
  final _events = EventService();
  final Set<String> _newAssets = {};
  late String _speedPreset;
  late String? _overlayPath;
  late String? _musicPath;
  late String? _coverImagePath;
  late String? _finalImagePath;
  bool _starting = false;
  bool _saved = false;

  bool get _canSave =>
      widget.user.role == UserRoles.administrator ||
      widget.user.role == UserRoles.authenticatedUser;

  @override
  void initState() {
    super.initState();
    _speedPreset = widget.event.speedPreset;
    _overlayPath = widget.event.overlayPath;
    _musicPath = widget.event.musicPath;
    _coverImagePath = widget.event.coverImagePath;
    _finalImagePath = widget.event.finalImagePath;
  }

  @override
  void dispose() {
    if (!_saved) {
      for (final path in _newAssets) {
        _assets.removeFile(path);
      }
    }
    super.dispose();
  }

  Future<void> _pickImage(String kind) async {
    try {
      final path = await _assets.pickImage(kind);
      if (path == null || !mounted) return;
      _newAssets.add(path);
      setState(() {
        switch (kind) {
          case 'overlay':
            _overlayPath = path;
          case 'cover':
            _coverImagePath = path;
          case 'final':
            _finalImagePath = path;
        }
      });
    } catch (error) {
      _showError('No se pudo seleccionar la imagen: $error');
    }
  }

  Future<void> _pickMusic() async {
    try {
      final path = await _assets.pickMusic();
      if (path == null || !mounted) return;
      _newAssets.add(path);
      setState(() => _musicPath = path);
    } catch (error) {
      _showError('No se pudo seleccionar la canción: $error');
    }
  }

  Future<void> _startRecording() async {
    if (_starting) return;
    setState(() => _starting = true);
    final configuredEvent = EventModel(
      id: widget.event.id,
      name: widget.event.name,
      eventType: widget.event.eventType,
      location: widget.event.location,
      date: widget.event.date,
      durationSeconds: widget.event.durationSeconds,
      speedPreset: _speedPreset,
      overlayPath: _overlayPath,
      musicPath: _musicPath,
      coverImagePath: _coverImagePath,
      finalImagePath: _finalImagePath,
      createdBy: widget.event.createdBy,
    );

    try {
      if (_canSave) {
        await _events.saveEvent(
          event: configuredEvent,
          requesterRole: widget.user.role,
        );
        await _removeReplacedAssets();
      }
      _saved = true;
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RecordingScreen(event: configuredEvent),
        ),
      );
    } catch (error) {
      if (mounted) _showError('No se pudo preparar la cabina: $error');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _removeReplacedAssets() async {
    final previousPaths = [
      widget.event.overlayPath,
      widget.event.musicPath,
      widget.event.coverImagePath,
      widget.event.finalImagePath,
    ];
    final selectedPaths = {
      _overlayPath,
      _musicPath,
      _coverImagePath,
      _finalImagePath,
    };
    for (final path in previousPaths) {
      if (path != null && !selectedPaths.contains(path)) {
        await _assets.removeFile(path);
      }
    }
    for (final path in _newAssets) {
      if (!selectedPaths.contains(path)) await _assets.removeFile(path);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Configuración de la cabina')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          widget.event.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Elige las opciones para esta sesión.',
          style: TextStyle(color: Colors.blueGrey.shade600),
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<String>(
          initialValue: _speedPreset,
          decoration: const InputDecoration(
            labelText: 'Efecto de velocidad',
            prefixIcon: Icon(Icons.speed),
          ),
          items: const [
            DropdownMenuItem(
              value: 'Normal',
              child: Text('Normal: 1x → 0.5x → 1x'),
            ),
            DropdownMenuItem(
              value: 'Lento',
              child: Text('Lento: 0.25x → 1x → 0.25x'),
            ),
          ],
          onChanged: _starting
              ? null
              : (value) => setState(() => _speedPreset = value ?? 'Normal'),
        ),
        const SizedBox(height: 14),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          tileColor: Colors.white,
          title: const Text('Boomerang'),
          subtitle: const Text('Disponible más adelante'),
          value: false,
          onChanged: null,
        ),
        const SizedBox(height: 18),
        _sectionTitle('Imágenes'),
        _imagePanel(
          title: 'Imagen de portada',
          path: _coverImagePath,
          icon: Icons.image_outlined,
          kind: 'cover',
        ),
        _imagePanel(
          title: 'Imagen final',
          path: _finalImagePath,
          icon: Icons.photo_outlined,
          kind: 'final',
        ),
        const SizedBox(height: 8),
        _sectionTitle('Overlay y audio'),
        _imagePanel(
          title: 'Overlay PNG',
          path: _overlayPath,
          icon: Icons.layers_outlined,
          kind: 'overlay',
        ),
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.music_note, color: AppColors.purple),
            title: const Text('Canción de fondo'),
            subtitle: Text(
              _musicPath == null
                  ? 'Sin canción seleccionada'
                  : p.basename(_musicPath!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: 'Seleccionar canción',
              onPressed: _starting ? null : _pickMusic,
              icon: const Icon(Icons.file_upload_outlined),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _starting ? null : _startRecording,
          icon: _starting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.videocam_outlined),
          label: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(_starting ? 'Preparando...' : 'Comenzar a grabar'),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.purple,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      title,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
    ),
  );

  Widget _imagePanel({
    required String title,
    required String? path,
    required IconData icon,
    required String kind,
  }) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: AppColors.purple),
            title: Text(title),
            subtitle: Text(
              path == null ? 'Sin selección' : p.basename(path),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (path != null && File(path).existsSync()) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(path),
                height: 120,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _starting ? null : () => _pickImage(kind),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(path == null ? 'Seleccionar' : 'Cambiar selección'),
            ),
          ),
        ],
      ),
    ),
  );
}
