import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/events/screens/manage_event_screen.dart';
import 'package:proyecto/features/events/services/event_service.dart';
import 'package:proyecto/features/users/models/user_model.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _events = EventService();
  late Future<List<EventModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _events.getEvents();
  }

  Future<void> _refresh() async {
    final future = _events.getEvents();
    setState(() => _future = future);
    await future;
  }

  void _openEvent(EventModel event) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ManageEventScreen(
          event: event,
          user: widget.user,
          canEdit: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<EventModel>>(
    future: _future,
    builder: (context, snapshot) {
      final events = snapshot.data ?? const <EventModel>[];
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          children: [
            const Text(
              'Galería',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Recuerdos de tus eventos',
              style: TextStyle(color: Colors.blueGrey.shade600),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.cyan.withValues(alpha: .18),
                    AppColors.purple.withValues(alpha: .18),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.qr_code_2, color: AppColors.purple, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Aquí se mostraría el código QR de los eventos'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Eventos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (snapshot.connectionState != ConnectionState.done)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              const Text('No se pudieron cargar los eventos.')
            else if (events.isEmpty)
              const Text('Crea o asigna un evento para comenzar.')
            else
              ...events.map(
                (event) => Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x335CE1E6),
                      child: Icon(
                        Icons.movie_outlined,
                        color: AppColors.purple,
                      ),
                    ),
                    title: Text(event.name),
                    subtitle: Text(
                      '${event.eventType} · ${event.date.day}/'
                      '${event.date.month}/${event.date.year}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openEvent(event),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
