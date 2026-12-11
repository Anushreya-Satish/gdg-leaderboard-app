import 'package:flutter/material.dart';

class Team {
  String name;
  int points;
  Team({required this.name, this.points = 0});
}

class GdgEvent {
  String name;
  String date;
  String time;
  String venue;
  String description;
  List<Team> teams;

  GdgEvent({
    required this.name,
    required this.date,
    required this.time,
    required this.venue,
    this.description = '',
    List<Team>? teams,
  }) : teams = teams ?? [];
}

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore();

  final List<GdgEvent> events = [
    GdgEvent(
      name: 'GDG DevFest Hackathon',
      date: '15 Dec 2026',
      time: '09:00 AM - 05:00 PM',
      venue: 'Anna Auditorium, VIT',
      description: 'Annual flagship hackathon with live team scoring and podium prizes.',
      teams: [
        Team(name: 'Code Crafters', points: 120),
        Team(name: 'Flutter Wizards', points: 150),
        Team(name: 'Pixel Pioneers', points: 90),
        Team(name: 'Byte Builders', points: 60),
      ],
    ),
  ];

  void addEvent({
    required String name,
    required String date,
    required String time,
    required String venue,
    String description = '',
  }) {
    events.insert(
      0,
      GdgEvent(
        name: name,
        date: date,
        time: time,
        venue: venue,
        description: description,
      ),
    );
    notifyListeners();
  }

  void updateEvent(
    GdgEvent event, {
    required String name,
    required String date,
    required String time,
    required String venue,
    String description = '',
  }) {
    event.name = name;
    event.date = date;
    event.time = time;
    event.venue = venue;
    event.description = description;
    notifyListeners();
  }

  void deleteEvent(GdgEvent event) {
    events.remove(event);
    notifyListeners();
  }

  void addTeam(GdgEvent event, String teamName) {
    event.teams.add(Team(name: teamName));
    notifyListeners();
  }

  void updatePoints(Team team, int delta) {
    team.points += delta;
    notifyListeners();
  }

  void setPoints(Team team, int newPoints) {
    team.points = newPoints;
    notifyListeners();
  }
}