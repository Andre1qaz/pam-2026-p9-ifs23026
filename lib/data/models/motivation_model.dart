/// Model data untuk satu motivasi dari API
class Motivation {
  final int id;
  final String text;
  final String createdAt;

  Motivation({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  factory Motivation.fromJson(Map<String, dynamic> json) {
    return Motivation(
      id: json['id'] as int,
      text: json['text'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'created_at': createdAt,
      };
}
