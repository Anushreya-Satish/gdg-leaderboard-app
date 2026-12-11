import 'package:flutter/material.dart';
import 'app_store.dart';

// Shared GDG AppBar matching your theme
PreferredSizeWidget gdgAppBar(String title, {List<Widget>? actions}) {
  return AppBar(
    backgroundColor: const Color(0xFFE0F7FA),
    elevation: 0.5,
    title: Row(
      children: [
        Image.asset('assets/logo.png', height: 28, fit: BoxFit.contain),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ],
    ),
    actions: actions,
  );
}

// 1. CREATE / EDIT EVENT SCREEN
class CreateEventScreen extends StatefulWidget {
  final GdgEvent? existingEvent;
  const CreateEventScreen({super.key, this.existingEvent});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _venueController;
  late final TextEditingController _descController;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final event = widget.existingEvent;
    _nameController = TextEditingController(text: event?.name ?? '');
    _dateController = TextEditingController(text: event?.date ?? '');
    _timeController = TextEditingController(text: event?.time ?? '');
    _venueController = TextEditingController(text: event?.venue ?? '');
    _descController = TextEditingController(text: event?.description ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _venueController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      _dateController.text =
          '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      _timeController.text = picked.format(context);
    }
  }

  void _saveEvent() {
    final name = _nameController.text.trim();
    final date = _dateController.text.trim();
    final time = _timeController.text.trim();
    final venue = _venueController.text.trim();

    if (name.isEmpty || date.isEmpty || time.isEmpty || venue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in Event Name, Date, Time, and Venue.'),
        ),
      );
      return;
    }

    if (_isEditing) {
      AppStore.instance.updateEvent(
        widget.existingEvent!,
        name: name,
        date: date,
        time: time,
        venue: venue,
        description: _descController.text.trim(),
      );
    } else {
      AppStore.instance.addEvent(
        name: name,
        date: date,
        time: time,
        venue: venue,
        description: _descController.text.trim(),
      );
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? '"$name" updated!' : '"$name" created!'),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar(_isEditing ? 'Edit Event' : 'Create Event'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: _inputDecoration(
                'Event Name *',
                'e.g., GDG Solutions Challenge',
                Icons.event_rounded,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dateController,
              readOnly: true,
              onTap: _pickDate,
              decoration: _inputDecoration(
                'Date *',
                'Tap to select date',
                Icons.calendar_today_rounded,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _timeController,
              readOnly: true,
              onTap: _pickTime,
              decoration: _inputDecoration(
                'Time *',
                'Tap to select time',
                Icons.access_time_rounded,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _venueController,
              decoration: _inputDecoration(
                'Venue *',
                'e.g., SJT Seminar Hall 1',
                Icons.location_on_outlined,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: _inputDecoration(
                'Description (Optional)',
                'Brief details about rules or tracks...',
                Icons.notes_rounded,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isEditing
                      ? const Color(0xFF4285F4)
                      : const Color(0xFFEA4335),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saveEvent,
                child: Text(
                  _isEditing ? 'Save Changes' : 'Create Event',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 2. SELECT EVENT SCREEN (For Public Leaderboard)
class SelectEventScreen extends StatelessWidget {
  final bool openLeaderboardDirectly;
  const SelectEventScreen({super.key, this.openLeaderboardDirectly = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar(
          openLeaderboardDirectly ? 'Live Leaderboards' : 'Select Event'),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final events = AppStore.instance.events;
          if (events.isEmpty) {
            return const Center(child: Text('No events created yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final event = events[index];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => openLeaderboardDirectly
                          ? LeaderboardScreen(event: event)
                          : EventManageScreen(event: event),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black87, width: 2),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.name,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${event.date} • ${event.venue} (${event.teams.length} Teams)',
                              style: const TextStyle(
                                  color: Colors.black54, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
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

// 3. ADD TEAMS & CHANGE POINTS SCREEN (Admin + OC)
class EventManageScreen extends StatelessWidget {
  final GdgEvent event;
  const EventManageScreen({super.key, required this.event});

  void _addTeamDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Team'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter team name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                AppStore.instance.addTeam(event, controller.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editPointsDialog(BuildContext context, Team team) {
    final controller = TextEditingController(text: team.points.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Change Points: ${team.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Points'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              if (val != null) {
                AppStore.instance.setPoints(team, val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar(
        event.name,
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events, color: Color(0xFFFBBC04)),
            tooltip: 'View Leaderboard',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => LeaderboardScreen(event: event)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4285F4),
        foregroundColor: Colors.white,
        onPressed: () => _addTeamDialog(context),
        icon: const Icon(Icons.group_add),
        label: const Text('Add Team'),
      ),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final sortedTeams = [...event.teams]
            ..sort((a, b) => b.points.compareTo(a.points));
          if (sortedTeams.isEmpty) {
            return const Center(
                child: Text('No teams added yet. Tap "Add Team".'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
            itemCount: sortedTeams.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final team = sortedTeams[index];
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black87, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(team.name,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('${team.points} pts',
                              style: const TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: Color(0xFFEA4335)),
                      onPressed: () =>
                          AppStore.instance.updatePoints(team, -10),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: Color(0xFF34A853)),
                      onPressed: () => AppStore.instance.updatePoints(team, 10),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Color(0xFF4285F4)),
                      onPressed: () => _editPointsDialog(context, team),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// 4. LIVE LEADERBOARD WEBSITE SCREEN WITH HIGHLIGHTED PODIUM
class LeaderboardScreen extends StatelessWidget {
  final GdgEvent event;
  const LeaderboardScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: gdgAppBar('${event.name} Leaderboard'),
      body: ListenableBuilder(
        listenable: AppStore.instance,
        builder: (context, _) {
          final teams = [...event.teams]
            ..sort((a, b) => b.points.compareTo(a.points));
          if (teams.isEmpty) {
            return const Center(child: Text('Waiting for teams...'));
          }

          final top3 = teams.take(3).toList();
          final rest = teams.skip(3).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (top3.length > 1)
                          Expanded(
                            child: _podiumCard(2, top3[1], 150,
                                const Color(0xFFE2E8F0), const Color(0xFF64748B)),
                          ),
                        const SizedBox(width: 12),
                        if (top3.isNotEmpty)
                          Expanded(
                            child: _podiumCard(1, top3[0], 195,
                                const Color(0xFFFEF08A), const Color(0xFFCA8A04)),
                          ),
                        const SizedBox(width: 12),
                        if (top3.length > 2)
                          Expanded(
                            child: _podiumCard(3, top3[2], 130,
                                const Color(0xFFFED7AA), const Color(0xFFC2410C)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    ...List.generate(rest.length, (index) {
                      final team = rest[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border:
                              Border.all(color: Colors.black87, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text('#${index + 4}',
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54)),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Text(team.name,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600)),
                            ),
                            Text('${team.points} pts',
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4285F4))),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _podiumCard(
      int rank, Team team, double height, Color bg, Color accent) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border.all(color: accent, width: 2.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: accent,
            child: Text('#$rank',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          Text(
            team.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text('${team.points} pts',
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 14, color: accent)),
        ],
      ),
    );
  }
}