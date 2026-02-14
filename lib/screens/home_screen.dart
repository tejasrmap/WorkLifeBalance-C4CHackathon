// ignore_for_file: sized_box_for_whitespace
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import '../models/day_record.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _breathController;
  late Animation<double> _breathAnimation;

  double work = 6;
  double sleep = 8;
  double social = 2;
  double screen = 2;

  double get used => work + sleep + social + screen;
  double get remaining => max(0, 24 - used);

  int score = 100;
  String emotion = "😊";
  String personality = "Balanced Soul 🌿";
  String greeting = "";
  String insight = "Reflect your day gently 🌿";
  List<String> suggestions = [];
  Color moodColor = const Color(0xFF4CBFA6);

  bool get isNight =>
      DateTime.now().hour >= 19 || DateTime.now().hour <= 5;

  Color get bgTop => isNight ? const Color(0xFF0B1C2C) : const Color(0xFFE8F4F8);
  Color get bgBottom => isNight ? const Color(0xFF132A3A) : const Color(0xFFF7FBFF);
  Color get cardColor => isNight ? const Color(0xFF1E3546) : Colors.white;
  Color get textPrimary => isNight ? Colors.white : const Color(0xFF1A2A33);
  Color get textSecondary => isNight ? Colors.white70 : Colors.black54;

  @override
  void initState() {
    super.initState();
    greeting = _timeGreeting();

    _breathController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat(reverse: true);

    _breathAnimation = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _breathController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  String _timeGreeting() {
    int h = DateTime.now().hour;
    if (h < 12) return "Good Morning ☀️";
    if (h < 17) return "Good Afternoon 🌤";
    return "Good Evening 🌙";
  }

  void analyzeDay() {
    score = 100;
    List<String> issues = [];

    if (sleep < 6) { score -= 25; issues.add("sleep"); }
    if (work > 9) { score -= 20; issues.add("work"); }
    if (social < 1) { score -= 20; issues.add("social"); }
    if (screen > 6) { score -= 20; issues.add("screen"); }

    score = score.clamp(0, 100);

    if (score >= 80) {
      emotion = "😊";
      moodColor = const Color(0xFF4CBFA6);
      personality = "Balanced Soul 🌿";
    } else if (score >= 60) {
      emotion = "🙂";
      moodColor = Colors.teal;
      personality = "Busy Achiever ⚡";
    } else if (score >= 40) {
      emotion = "😕";
      moodColor = Colors.orange;
      personality = "Tired Thinker 😔";
    } else {
      emotion = "😣";
      moodColor = Colors.redAccent;
      personality = "Overloaded Mind 🔥";
    }

   suggestions.clear();

if (remaining <= 0) {
  insight = "You’ve done enough today — wind down and rest 🌙";
  suggestions.add("Put the phone away and relax your mind");
  return;
}

if (issues.contains("screen") && issues.contains("social")) {
  insight = "You spent a lot of time on screens today.";
  suggestions.add("Try talking to a friend instead of scrolling 🤝");
}

if (issues.contains("sleep")) {
  suggestions.add("Give your body some recovery time — even 20 min rest helps 😴");
}

if (issues.contains("work")) {
  suggestions.add("Step outside and breathe fresh air for a few minutes 🌿");
}

if (issues.contains("social") && !issues.contains("screen")) {
  suggestions.add("Connect with someone you like — it boosts mood 💬");
}

if (suggestions.isEmpty) {
  insight = "You still have free time left today.";
  suggestions.add("Do something that makes you happy ✨");
}

// if no main insight chosen yet
insight = insight.isEmpty ? "Here’s a gentle suggestion for your day:" : insight;
insight = suggestions.first;
    insight = suggestions.first;
    setState(() {});
    saveTodayRecord();
  }

  Future<void> saveTodayRecord() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> stored = prefs.getStringList("history") ?? [];

    final today = DayRecord(
      date: DateTime.now().toString().substring(0, 10),
      score: score,
      personality: personality,
      sleep: sleep,
      work: work,
      social: social,
      screen: screen,
    );

    stored.add(jsonEncode(today.toJson()));
    await prefs.setStringList("history", stored);
  }

  void resetDay() {
    setState(() {
      work = 6;
      sleep = 8;
      social = 2;
      screen = 2;
      score = 100;
      emotion = "😊";
      personality = "Balanced Soul 🌿";
      insight = "A fresh day begins 🌿";
      suggestions.clear();
      moodColor = const Color(0xFF4CBFA6);
    });
  }

  Future<void> _ritualReset() async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Close Today 🌙", style: GoogleFonts.poppins()),
        content: Text("You did what you could today.\nLet it rest peacefully.", style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetDay();
            },
            child: Text("Welcome Tomorrow 🌅", style: GoogleFonts.poppins()),
          )
        ],
      ),
    );
  }

  Widget peaceButton(String text, VoidCallback onTap, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: moodColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        onPressed: onTap,
      ),
    );
  }

  Widget _card(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isNight ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(text,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(fontSize: 15, height: 1.4, color: textPrimary)),
    );
  }

  Widget _stepper(String title, double value, Function(double) onChanged) {
    return Row(
      children: [
        Expanded(child: Text(title, style: GoogleFonts.poppins(color: textPrimary))),
        IconButton(icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => onChanged(value > 0 ? value - 0.5 : 0)),
        Text(value.toStringAsFixed(1), style: GoogleFonts.poppins(color: textPrimary)),
        IconButton(icon: const Icon(Icons.add_circle_outline),
            onPressed: () => onChanged(used < 24 ? value + 0.5 : value)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            color: isNight
                ? const Color(0xFF132A3A).withOpacity(0.85)
                : Colors.white.withOpacity(0.85),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text("PeaceXplorer",
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: isNight ? Colors.white : const Color(0xFF1A2A33))),
            iconTheme: IconThemeData(color: isNight ? Colors.white : const Color(0xFF1A2A33)),
          ),
        ),
      ),

      // Drawer unchanged visually but font matched
      drawer: Drawer(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bgTop, bgBottom]),
          ),
          child: ListView(
            children: [
              Container(
                padding: const EdgeInsets.only(top: 60, left: 20, bottom: 20),
                decoration: BoxDecoration(
                  color: isNight ? const Color(0xFF1E3546) : Colors.white.withOpacity(0.9),
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
                ),
                child: Text("PeaceXplorer 🌿", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: textPrimary)),
              ),
              ListTile(
                leading: Icon(Icons.timeline, color: moodColor),
                title: Text("Your Journey", style: GoogleFonts.poppins(color: textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()));
                },
              ),
              ListTile(
                leading: Icon(Icons.nightlight_round, color: moodColor),
                title: Text("Close Today", style: GoogleFonts.poppins(color: textPrimary)),
                onTap: () {
                  Navigator.pop(context);
                  _ritualReset();
                },
              ),
            ],
          ),
        ),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bgTop, bgBottom]),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              Text(greeting, style: GoogleFonts.poppins(fontSize: 20, color: textPrimary)),
              const SizedBox(height: 20),

              AnimatedBuilder(
                animation: _breathAnimation,
                builder: (_, child) => Transform.scale(scale: _breathAnimation.value, child: child),
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [Colors.white, moodColor.withOpacity(0.35), moodColor.withOpacity(0.15)]),
                    boxShadow: [BoxShadow(color: moodColor.withOpacity(0.45), blurRadius: 45)],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("$score", style: GoogleFonts.poppins(fontSize: 52, fontWeight: FontWeight.bold, color: textPrimary)),
                      Text(emotion, style: const TextStyle(fontSize: 36)),
                      Text(personality, style: GoogleFonts.poppins(color: textSecondary)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              _card(insight),
              ...suggestions.map((e) => _card(e)),

              const SizedBox(height: 20),
              _stepper("Work", work, (v) => setState(() => work = v)),
              _stepper("Sleep", sleep, (v) => setState(() => sleep = v)),
              _stepper("Social", social, (v) => setState(() => social = v)),
              _stepper("Screen", screen, (v) => setState(() => screen = v)),

              const SizedBox(height: 15),

              Column(
                children: [
                  Text("Day usage ${used.toStringAsFixed(1)}h / 24h", style: GoogleFonts.poppins(color: textSecondary)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(value: used / 24, minHeight: 12, color: moodColor),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              peaceButton("Reflect my day 🌿", analyzeDay, Icons.spa),
            ],
          ),
        ),
      ),
    );
  }
}