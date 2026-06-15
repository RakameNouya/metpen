import 'package:hive/hive.dart';

class SessionLog {
  final String id;
  final DateTime date;
  final int durationSeconds;
  final int totalDrills;
  final int successDrills;
  final List<String> syllablesPracticed;
  final String exitType;

  SessionLog({
    required this.id,
    required this.date,
    required this.durationSeconds,
    required this.totalDrills,
    required this.successDrills,
    required this.syllablesPracticed,
    required this.exitType,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
        'totalDrills': totalDrills,
        'successDrills': successDrills,
        'syllablesPracticed': syllablesPracticed,
        'exitType': exitType,
      };

  factory SessionLog.fromJson(Map<dynamic, dynamic> json) => SessionLog(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        durationSeconds: json['durationSeconds'] as int,
        totalDrills: json['totalDrills'] as int,
        successDrills: json['successDrills'] as int,
        syllablesPracticed: (json['syllablesPracticed'] as List).cast<String>(),
        exitType: json['exitType'] as String,
      );
}

class SessionLogAdapter extends TypeAdapter<SessionLog> {
  @override
  final int typeId = 1;

  @override
  SessionLog read(BinaryReader reader) {
    final id = reader.readString();
    final date = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final durationSeconds = reader.readInt();
    final totalDrills = reader.readInt();
    final successDrills = reader.readInt();
    final syllablesPracticed = reader.readList().cast<String>();
    final exitType = reader.readString();
    return SessionLog(
      id: id,
      date: date,
      durationSeconds: durationSeconds,
      totalDrills: totalDrills,
      successDrills: successDrills,
      syllablesPracticed: syllablesPracticed,
      exitType: exitType,
    );
  }

  @override
  void write(BinaryWriter writer, SessionLog obj) {
    writer.writeString(obj.id);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeInt(obj.durationSeconds);
    writer.writeInt(obj.totalDrills);
    writer.writeInt(obj.successDrills);
    writer.writeList(obj.syllablesPracticed);
    writer.writeString(obj.exitType);
  }
}

class ExitType {
  static const String graceful = 'graceful';
  static const String manual = 'manual';
  static const String timeout = 'timeout';
}
