class PeaceEngine {

  // SCORE CALCULATION
  static int calculateScore(double sleep, double work, double social, double screen) {
    int score = 100;

    if (sleep < 6) score -= 25;
    if (work > 9) score -= 20;
    if (social < 1) score -= 20;
    if (screen > 6) score -= 20;

    return score.clamp(0, 100);
  }

  // EMOTION BASED ON SCORE
  static String emotion(int score) {
    if (score >= 80) return "😊";
    if (score >= 60) return "🙂";
    if (score >= 40) return "😕";
    return "😣";
  }

  // PERSONALITY TYPE
  static String personality(int score) {
    if (score >= 80) return "Balanced Soul 🌿";
    if (score >= 60) return "Busy Achiever ⚡";
    if (score >= 40) return "Tired Thinker 😔";
    return "Overloaded Mind 🔥";
  }

  // INSIGHT MESSAGE
  static String insight(double sleep, double work, double social, double screen) {

    if (sleep < 6 && work > 9) {
      return "You worked hard but your body didn't recover";
    }

    if (social < 1) {
      return "Your day lacked human connection";
    }

    if (screen > 6) {
      return "Your mind had heavy digital exposure";
    }

    return "Your day feels fairly balanced";
  }

  // SMART SUGGESTIONS
  static List<String> suggestions(double sleep, double work, double social, double screen, double remaining) {

    List<String> s = [];

    if (remaining <= 0) {
      s.add("Prepare to rest and close your day 🌙");
      return s;
    }

    if (social < 1) s.add("Call or meet someone you trust");
    if (screen > 6) s.add("Stay away from phone for 20 minutes");
    if (sleep < 6) s.add("Take a short nap");
    if (work > 9) s.add("Step outside for fresh air");

    if (s.isEmpty) s.add("Use your remaining time doing something joyful");

    return s;
  }
}