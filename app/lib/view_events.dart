import 'package:flutter/material.dart';

class ViewEventsScreen extends StatefulWidget {
  const ViewEventsScreen({super.key});

  @override
  State<ViewEventsScreen> createState() => _ViewEventsScreenState();
}

class _ViewEventsScreenState extends State<ViewEventsScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _allEvents = [
    {
      'title': 'GDG Open Day',
      'date': 'Oct 04, 2026',
      'desc': 'Nethaji Auditorium'
    },
    {
      'title': 'Game Arcade',
      'date': 'Aug 28, 2026',
      'desc': 'Kasturba Hall'
    },
    {
      'title': 'Web2 + Web3 Hackathon',
      'date': 'Sep 11, 2026',
      'desc': 'Nethaji Auditorium'
    },
    {
      'title': 'Flutter Wars',
      'date': 'Oct 12, 2026',
      'desc': 'Nethaji Auditorium'
    },
  ];

  final List<Color> _gdgColors = [
    const Color(0xFF4285F4), 
    const Color(0xFFEA4335), 
    const Color(0xFFFBBC04), 
    const Color(0xFF34A853), 
  ];

  List<Map<String, String>> _filteredEvents = [];

  @override
  void initState() {
    super.initState();
    _filteredEvents = _allEvents;
    _searchController.addListener(_filterEvents);
  }

  void _filterEvents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEvents = _allEvents.where((event) {
        final title = event['title']!.toLowerCase();
        return title.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0F7FA),
        elevation: 0.5,
        titleSpacing: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            const Text(
              'GDG Leaderboard App',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Events',
                hintStyle: const TextStyle(color: Colors.black26),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF4285F4)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey, width: 0.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF4285F4), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'All Events',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _filteredEvents.isEmpty
                  ? const Center(
                      child: Text(
                        'No events found',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _filteredEvents.length,
                      itemBuilder: (context, index) {
                        final event = _filteredEvents[index];
                        final cardColor = _gdgColors[index % _gdgColors.length];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 110,
                                  color: cardColor,
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              event['title']!,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            Text(
                                              event['date']!,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: cardColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          event['desc']!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => EventDetailScreen(
                                                    eventTitle: event['title']!,
                                                    eventDate: event['date']!,
                                                    eventDesc: event['desc']!,
                                                    accentColor: cardColor,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              'View Details →',
                                              style: TextStyle(
                                                color: cardColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class EventDetailScreen extends StatelessWidget {
  final String eventTitle;
  final String eventDate;
  final String eventDesc;
  final Color accentColor;

  const EventDetailScreen({
    super.key,
    required this.eventTitle,
    required this.eventDate,
    required this.eventDesc,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0F7FA),
        title: Text(eventTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eventTitle,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Date: $eventDate',
              style: TextStyle(fontSize: 16, color: accentColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Details: $eventDesc',
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}