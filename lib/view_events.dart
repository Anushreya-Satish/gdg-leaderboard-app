import 'package:flutter/material.dart';
import 'app_store.dart';
import 'event_screens.dart';

enum UserRole { admin, oc }

void _confirmAndDeleteEvent(
  BuildContext context,
  GdgEvent event, {
  bool popScreenAfterDelete = false,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete Event?'),
      content: Text(
        'Are you sure you want to delete "${event.name}"? All teams and points inside it will be removed.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEA4335),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            AppStore.instance.deleteEvent(event);
            Navigator.pop(ctx);
            if (popScreenAfterDelete && context.mounted) {
              Navigator.pop(context);
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${event.name}" deleted.')),
              );
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

class ViewEventsScreen extends StatelessWidget {
  final UserRole role;
  const ViewEventsScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = role == UserRole.admin;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar(
        'Events',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isAdmin
                      ? const Color(0xFFEA4335).withValues(alpha: 0.12)
                      : const Color(0xFF4285F4).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isAdmin ? 'Admin' : 'OC',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isAdmin
                        ? const Color(0xFFEA4335)
                        : const Color(0xFF4285F4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFFEA4335),
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateEventScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Create Event',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final events = AppStore.instance.events;
          if (events.isEmpty) {
            return Center(
              child: Text(
                isAdmin
                    ? 'No events yet. Tap "+ Create Event" below to add one.'
                    : 'No events scheduled yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final event = events[index];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailsScreen(
                        event: event,
                        isAdmin: isAdmin,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black87, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4285F4).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          color: Color(0xFF4285F4),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 14, color: Colors.black54),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${event.date} • ${event.time}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.black54),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 15, color: Color(0xFFEA4335)),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    event.venue,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.black54),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isAdmin) ...[
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF4285F4),
                          ),
                          tooltip: 'Edit Event',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CreateEventScreen(existingEvent: event),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFEA4335),
                          ),
                          tooltip: 'Delete Event',
                          onPressed: () =>
                              _confirmAndDeleteEvent(context, event),
                        ),
                      ] else
                        const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class EventDetailsScreen extends StatelessWidget {
  final GdgEvent event;
  final bool isAdmin;

  const EventDetailsScreen({
    super.key,
    required this.event,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar(
        'Event Details',
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: Color(0xFF4285F4),
              ),
              tooltip: 'Edit Event',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateEventScreen(existingEvent: event),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Color(0xFFEA4335),
              ),
              tooltip: 'Delete Event',
              onPressed: () => _confirmAndDeleteEvent(
                context,
                event,
                popScreenAfterDelete: true,
              ),
            ),
          ],
        ],
      ),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black87, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const Divider(height: 28, thickness: 1.2),
                      _detailRow(
                        icon: Icons.calendar_today_rounded,
                        color: const Color(0xFF4285F4),
                        label: 'Date',
                        value: event.date,
                      ),
                      const SizedBox(height: 16),
                      _detailRow(
                        icon: Icons.access_time_rounded,
                        color: const Color(0xFF34A853),
                        label: 'Time',
                        value: event.time,
                      ),
                      const SizedBox(height: 16),
                      _detailRow(
                        icon: Icons.location_on_rounded,
                        color: const Color(0xFFEA4335),
                        label: 'Venue',
                        value: event.venue,
                      ),
                      const SizedBox(height: 16),
                      _detailRow(
                        icon: Icons.groups_rounded,
                        color: const Color(0xFFFBBC04),
                        label: 'Registered Teams',
                        value: '${event.teams.length} Teams',
                      ),
                      if (event.description.trim().isNotEmpty) ...[
                        const Divider(height: 28, thickness: 1.2),
                        const Text(
                          'About Event',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          event.description,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Manage Teams & Add/Change Points
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF34A853),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EventManageScreen(event: event),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_chart_rounded),
                    label: const Text(
                      'Manage Teams & Points',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // View Live Leaderboard
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black87, width: 1.8),
                      foregroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LeaderboardScreen(event: event),
                        ),
                      );
                    },
                    icon: const Icon(Icons.emoji_events, color: Color(0xFFFBBC04)),
                    label: const Text(
                      'View Live Leaderboard',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}