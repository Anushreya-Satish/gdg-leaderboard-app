import 'package:flutter/material.dart';
import 'view_events.dart';

enum UserRole { admin, oc }

class HomeScreen extends StatelessWidget {
  final UserRole role;

  const HomeScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = role == UserRole.admin;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE0F7FA), 
        elevation: 0.5,
        titleSpacing: 16,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              isAdmin ? 'Admin' : 'OC',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isAdmin ? const Color(0xFFEA4335) : const Color(0xFF4285F4),
              ),
            ),
            const SizedBox(height: 24),

            if (isAdmin) ...[
              ActionCard(
                title: 'Create Event',
                icon: Icons.add_circle_outline_rounded,
                themeColor: const Color(0xFFEA4335),
                onTap: () {

                },
              ),
              const SizedBox(height: 20),
            ],

            ActionCard(
              title: 'View Events',
              icon: Icons.emoji_events_outlined,
              themeColor: const Color(0xFF4285F4),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ViewEventsScreen()),
                );
              },
            ),
            const SizedBox(height: 20),

            ActionCard(
              title: 'Add Points',
              icon: Icons.add_chart_rounded,
              themeColor: const Color(0xFF34A853),
              onTap: () {

              },
            ),
          ],
        ),
      ),
    );
  }
}

class ActionCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color themeColor;
  final VoidCallback? onTap;

  const ActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.themeColor,
    this.onTap,
  });

  @override
  State<ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<ActionCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: double.infinity,
      height: 90,
      decoration: BoxDecoration(
        color: _isPressed ? widget.themeColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isPressed ? widget.themeColor : Colors.black87,
          width: 2,
        ),
        boxShadow: _isPressed
            ? []
            : [
                const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          splashColor: widget.themeColor.withValues(alpha: 0.3),
          highlightColor: widget.themeColor.withValues(alpha: 0.1),
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: _isPressed ? Colors.white : widget.themeColor,
                  size: 28,
                ),
                const SizedBox(width: 16),
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _isPressed ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}