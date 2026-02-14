import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';
import '../models/day_record.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  List<DayRecord> records = [];

  bool get isNight =>
      DateTime.now().hour >= 19 || DateTime.now().hour <= 5;

  Color get bgTop => isNight ? const Color(0xFF0B1C2C) : const Color(0xFFE8F4F8);
  Color get bgBottom => isNight ? const Color(0xFF132A3A) : const Color(0xFFF7FBFF);
  Color get textPrimary => isNight ? Colors.white : const Color(0xFF1A2A33);
  Color get textSecondary => isNight ? Colors.white70 : Colors.black54;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> stored = prefs.getStringList("history") ?? [];

    records = stored
        .map((e) => DayRecord.fromJson(jsonDecode(e)))
        .toList()
        .reversed
        .toList();

    setState(() {});
  }

  String moodEmoji(int score) {
    if (score >= 80) return "😊";
    if (score >= 60) return "🙂";
    if (score >= 40) return "😕";
    return "😣";
  }

  String moodLabel(int score) {
    if (score >= 80) return "Balanced day";
    if (score >= 60) return "Okay day";
    if (score >= 40) return "Low energy";
    return "Overloaded";
  }

  Color moodColor(int score) {
    if (score >= 80) return const Color(0xFF4CBFA6);
    if (score >= 60) return Colors.teal;
    if (score >= 40) return Colors.orange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,

        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            "Your Journey",
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: const Color(0xFF4CBFA6), // ← ONLY CHANGE
            ),
          ),
          iconTheme: IconThemeData(color: textPrimary),
        ),

        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bgTop, bgBottom],
            ),
          ),
          child: records.isEmpty
              ? Center(
                  child: Text(
                    "No reflections yet 🌙",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: textSecondary,
                    ),
                  ),
                )
              : Column(
                  children: [

                    const SizedBox(height: 10),

                    // GRAPH PANEL
                    Container(
                      constraints: const BoxConstraints(minHeight: 210),
                      margin: const EdgeInsets.symmetric(horizontal: 18),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isNight
                            ? const Color(0xFF1E3546)
                            : Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.07),
                            blurRadius: 18,
                          )
                        ],
                      ),
                      child: SizedBox(
                        height: 170,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: records.length,
                          itemBuilder: (context, index) {

                            final r = records[index];

                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [

                                  Text(moodEmoji(r.score),
                                      style: const TextStyle(fontSize: 22)),

                                  const SizedBox(height: 6),

                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    width: 26,
                                    height: min((r.score / 100) * 110, 110),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      gradient: LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          moodColor(r.score),
                                          moodColor(r.score).withOpacity(0.3),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    r.date.substring(5),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // DAY CARDS
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: records.length,
                        itemBuilder: (context, index) {

                          final r = records[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isNight
                                  ? const Color(0xFF1E3546)
                                  : Colors.white.withOpacity(0.92),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 14,
                                )
                              ],
                            ),
                            child: Row(
                              children: [

                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: moodColor(r.score).withOpacity(0.18),
                                  child: Text(moodEmoji(r.score),
                                      style: const TextStyle(fontSize: 24)),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.date,
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(moodLabel(r.score),
                                          style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: textSecondary)),
                                    ],
                                  ),
                                ),

                                Text("${r.score}",
                                    style: GoogleFonts.poppins(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: moodColor(r.score),
                                    )),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}