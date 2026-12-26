class AcademicEventModel {
  final String id;
  final String title;
  final DateTime date;
  final String description;

  AcademicEventModel({
    required this.id,
    required this.title,
    required this.date,
    this.description = '',
  });

  AcademicEventModel copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? description,
  }) {
    return AcademicEventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String().split('T').first,
    'description': description,
  };

  factory AcademicEventModel.fromJson(Map<String, dynamic> json) {
    return AcademicEventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String? ?? '',
    );
  }
}
