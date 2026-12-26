class ScheduleModel {
  final String id;
  final String courseName;
  final String lecturer;
  final String room;
  final int dayOfWeek; // 1 = Senin, 7 = Minggu
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final int colorHex;
  final bool isReminderActive;

  ScheduleModel({
    required this.id,
    required this.courseName,
    required this.lecturer,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.colorHex,
    this.isReminderActive = false,
  });

  ScheduleModel copyWith({
    String? id,
    String? courseName,
    String? lecturer,
    String? room,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    int? colorHex,
    bool? isReminderActive,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      courseName: courseName ?? this.courseName,
      lecturer: lecturer ?? this.lecturer,
      room: room ?? this.room,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      colorHex: colorHex ?? this.colorHex,
      isReminderActive: isReminderActive ?? this.isReminderActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseName': courseName,
    'lecturer': lecturer,
    'room': room,
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
    'colorHex': colorHex,
    'isReminderActive': isReminderActive,
  };

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      courseName: json['courseName'] as String,
      lecturer: json['lecturer'] as String? ?? '',
      room: json['room'] as String? ?? '',
      dayOfWeek: json['dayOfWeek'] as int,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      colorHex: json['colorHex'] as int? ?? 0xFF2563EB,
      isReminderActive: json['isReminderActive'] as bool? ?? false,
    );
  }
}
