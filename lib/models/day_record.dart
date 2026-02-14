class DayRecord {
  final String date;
  final int score;
  final String personality;
  final double work;
  final double sleep;
  final double social;
  final double screen;

  DayRecord({
    required this.date,
    required this.score,
    required this.personality,
    required this.work,
    required this.sleep,
    required this.social,
    required this.screen,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'score': score,
        'personality': personality,
        'work': work,
        'sleep': sleep,
        'social': social,
        'screen': screen,
      };

  factory DayRecord.fromJson(Map<String, dynamic> json) => DayRecord(
        date: json['date'],
        score: json['score'],
        personality: json['personality'],
        work: (json['work'] as num).toDouble(),
        sleep: (json['sleep'] as num).toDouble(),
        social: (json['social'] as num).toDouble(),
        screen: (json['screen'] as num).toDouble(),
      );
}