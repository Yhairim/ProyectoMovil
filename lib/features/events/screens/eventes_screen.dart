import 'package:flutter/material.dart';

import 'package:proyecto/core/constants/app_colors.dart';
import 'package:proyecto/features/gallery/screens/gallery_screen.dart';
import 'package:proyecto/features/profile/screens/profile_screen.dart';
import 'package:proyecto/features/users/models/user_model.dart';
import 'package:proyecto/features/events/models/event_model.dart';
import 'package:proyecto/features/events/services/event_service.dart';
import 'package:proyecto/features/events/widgets/event_card.dart';
import 'package:proyecto/features/events/screens/manage_event_screen.dart';

class EventesScreen extends StatefulWidget {
  const EventesScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<EventesScreen> createState() => _EventesScreenState();
}

class _EventesScreenState extends State<EventesScreen> {
  final _eventService = EventService();
  int _tab = 0;
  bool _loading = true;
  List<EventModel> _events = const [];

  bool get _canManageEvents => widget.user.role != UserRoles.eventAssistant;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final events = await _eventService.getEvents();
    if (!mounted) return;
    setState(() {
      _events = events;
      _loading = false;
    });
  }

  Future<void> _openEventEditor([EventModel? event]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ManageEventScreen(
          event: event,
          user: widget.user,
          canEdit: _canManageEvents,
        ),
      ),
    );
    if (saved == true) _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _eventsPage(),
      GalleryScreen(user: widget.user),
      ProfileScreen(user: widget.user),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Eventos',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library),
            label: 'Galería',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Cuenta',
          ),
        ],
      ),
      floatingActionButton: _tab == 0 && _canManageEvents
          ? FloatingActionButton.extended(
              onPressed: () => _openEventEditor(),
              backgroundColor: AppColors.purple,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo evento'),
            )
          : null,
    );
  }

  Widget _eventsPage() => RefreshIndicator(
    onRefresh: _loadEvents,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CrazyPhoto 360',
                    style: TextStyle(
                      color: AppColors.purple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Eventos',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _welcomeCard(),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Próximos eventos',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              '${_events.length} eventos',
              style: TextStyle(color: Colors.blueGrey.shade500),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(36),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_events.isEmpty)
          _emptyState()
        else
          ..._events.map(
            (event) =>
                EventCard(event: event, onTap: () => _openEventEditor(event)),
          ),
        const SizedBox(height: 8),
      ],
    ),
  );

  Widget _welcomeCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.cyan, AppColors.purple],
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Momentos que se quedan',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Funciones dentro de la aplicación',
          style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        _roleDescription(
          'Administrador',
          'Administra usuarios y crea, edita o elimina eventos.',
        ),
        _roleDescription('Usuario autenticado', 'Crea y configura eventos.'),
        _roleDescription(
          'Asistente de evento',
          'Consulta los eventos y prepara la cabina.',
        ),
      ],
    ),
  );

  Widget _roleDescription(String role, String description) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, size: 7, color: AppColors.navy),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(color: AppColors.navy),
              children: [
                TextSpan(
                  text: '$role: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.event_busy_outlined,
          size: 38,
          color: AppColors.purple,
        ),
        const SizedBox(height: 8),
        const Text(
          'Aún no hay eventos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text(
          _canManageEvents
              ? 'Crea un evento para organizar la sesión.'
              : 'El administrador todavía no asigna eventos.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
