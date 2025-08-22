import 'dart:io';

class RecentFile {
  final File file;
  final DateTime convertedTime;

  RecentFile({
    required this.file,
    required this.convertedTime,
  });

  Map<String, dynamic> toJson() => {
        'path': file.path,
        'convertedTime': convertedTime.toIso8601String(),
      };

  static RecentFile fromJson(Map<String, dynamic> json) => RecentFile(
        file: File(json['path']),
        convertedTime: DateTime.parse(json['convertedTime']),
      );
}
