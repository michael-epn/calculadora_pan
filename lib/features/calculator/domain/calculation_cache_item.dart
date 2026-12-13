import 'package:uuid/uuid.dart';

class CalculationCacheItem {
  CalculationCacheItem({
    String? id,
    DateTime? timestamp,
    required this.mode,
    required this.inputSnapshotJson,
    required this.resultSnapshotJson,
  }) : id = id ?? const Uuid().v4(),
       timestamp = timestamp ?? DateTime.now().toUtc();

  final String id;
  final DateTime timestamp;
  final String mode;
  final String inputSnapshotJson;
  final String resultSnapshotJson;

  Map<String, Object?> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'mode': mode,
    'inputSnapshotJson': inputSnapshotJson,
    'resultSnapshotJson': resultSnapshotJson,
  };

  factory CalculationCacheItem.fromJson(Map<String, Object?> json) =>
      CalculationCacheItem(
        id: json['id']! as String,
        timestamp: DateTime.parse(json['timestamp']! as String),
        mode: json['mode']! as String,
        inputSnapshotJson: json['inputSnapshotJson']! as String,
        resultSnapshotJson: json['resultSnapshotJson']! as String,
      );
}
