import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/events/services/event_asset_service.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/events/services/event_service.dart';
import 'package:proyecto/features/events/screens/booth_configuration_screen.dart';

class ManageEventScreen extends StatefulWidget {
  const ManageEventScreen({
    super.key,
    required this.user,
    required this.canEdit,
    this.event,
  });

  final UserModel user;
  final bool canEdit;
  final EventModel? event;

  @override
  State<ManageEventScreen> createState() => _ManageEventScreenState();
}

class _ManageEventScreenState extends State<ManageEventScreen> {
  final _key = GlobalKey<FormState>();
  final _eventService = EventService();
  final _assetService = EventAssetService();
  late final TextEditingController _name;
  late final TextEditingController _location;
  late DateTime _date;
  late String _type;
  late int _duration;

  static const _types = [
    'Boda',
    'XV años',
    'Cumpleaños',
    'Graduación',
    'Evento',
    'Otro',
  ];

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _name = TextEditingController(text: event?.name);
    _location = TextEditingController(text: event?.location);
    _date = event?.date ?? DateTime.now().add(const Duration(days: 1));
    _type = event?.eventType ?? _types.first;
    _duration = event?.durationSeconds ?? 8;
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateTime.now()) ? DateTime.now() : _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    final previous = widget.event;
    final event = EventModel(
      id: previous?.id,
      name: _name.text.trim(),
      eventType: _type,
      location: _location.text.trim(),
      date: _date,
      durationSeconds: _duration,
      speedPreset: previous?.speedPreset ?? 'Normal',
      overlayPath: previous?.overlayPath,
      musicPath: previous?.musicPath,
      coverImagePath: previous?.coverImagePath,
      finalImagePath: previous?.finalImagePath,
      createdBy: previous?.createdBy ?? widget.user.id,
    );
    try {
      await _eventService.saveEvent(
        requesterRole: widget.user.role,
        event: event,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _showError('No se pudo guardar el evento: $error');
    }
  }

  Future<void> _delete() async {
    final event = widget.event;
    if (event?.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: Text('¿Quieres eliminar “${event!.name}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _eventService.deleteEvent(
        id: event!.id!,
        requesterRole: widget.user.role,
      );
      for (final path in [
        event.overlayPath,
        event.musicPath,
        event.coverImagePath,
        event.finalImagePath,
      ]) {
        await _assetService.removeFile(path);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _showError('No se pudo eliminar el evento: $error');
    }
  }

  Future<void> _openBoothConfiguration() async {
    final event = widget.event;
    if (event == null) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => BoothConfigurationScreen(user: widget.user, event: event),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.event == null
            ? 'Nuevo evento'
            : widget.canEdit
            ? 'Editar evento'
            : 'Evento',
      ),
      actions: [
        if (widget.canEdit && widget.event != null)
          IconButton(
            tooltip: 'Eliminar evento',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    ),
    body: Form(
      key: _key,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text(
            widget.event == null ? 'Detalles del evento' : widget.event!.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.canEdit
                ? 'Organiza los datos de tu evento.'
                : 'Consulta los detalles asignados para este evento.',
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _name,
            readOnly: !widget.canEdit,
            decoration: const InputDecoration(
              labelText: 'Nombre del evento',
              prefixIcon: Icon(Icons.celebration_outlined),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Agrega un nombre'
                : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(
              labelText: 'Tipo de evento',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: _types
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(),
            onChanged: widget.canEdit
                ? (value) => setState(() => _type = value ?? _types.first)
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _location,
            readOnly: !widget.canEdit,
            decoration: const InputDecoration(
              labelText: 'Lugar',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Agrega un lugar'
                : null,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: widget.canEdit ? _pickDate : null,
            icon: const Icon(Icons.calendar_month),
            label: Text('Fecha: ${_date.day}/${_date.month}/${_date.year}'),
          ),
          const SizedBox(height: 14),
          Card(
            color: AppColors.cyan.withValues(alpha: .12),
            child: ListTile(
              leading: const Icon(Icons.timer_outlined, color: AppColors.purple),
              title: const Text('Duración de grabación'),
              subtitle: Text('$_duration segundos'),
              trailing: widget.canEdit
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: _duration > 4
                              ? () => setState(() => _duration -= 2)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        IconButton(
                          onPressed: _duration < 60
                              ? () => setState(() => _duration += 2)
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 22),
          if (widget.canEdit)
            FilledButton(
              onPressed: _save,
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text('Guardar evento'),
              ),
            ),
          if (widget.event != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _openBoothConfiguration,
              icon: const Icon(Icons.tune),
              label: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Configuración de la cabina'),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
