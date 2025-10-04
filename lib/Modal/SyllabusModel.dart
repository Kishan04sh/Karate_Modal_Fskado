class SyllabusModel {
  final int beltId;
  final String beltName;
  final int belt_level;
  final double fee;
  final List<SyllabusTopic> syllabus;

  SyllabusModel({
    required this.beltId,
    required this.beltName,
    required this.belt_level,
    required this.fee,
    required this.syllabus,
  });

  factory SyllabusModel.fromJson(Map<String, dynamic> json) {
    return SyllabusModel(
      beltId: int.tryParse(json['belt_id'].toString()) ?? 0,
      beltName: json['belt_name'] ?? '',
      belt_level: int.tryParse(json['belt_level'].toString()) ?? 0,
      fee: double.tryParse(json['fee'].toString()) ?? 0.0,
      syllabus: (json['syllabus'] as List)
          .map((topic) => SyllabusTopic.fromJson(topic))
          .toList(),
    );
  }
}

class SyllabusTopic {
  final int id;
  final String topicName;
  final int isCommon;

  SyllabusTopic({
    required this.id,
    required this.topicName,
    required this.isCommon,
  });

  factory SyllabusTopic.fromJson(Map<String, dynamic> json) {
    return SyllabusTopic(
      id: int.tryParse(json['id'].toString()) ?? 0,
      topicName: json['topic_name'] ?? '',
      isCommon: int.tryParse(json['is_common'].toString()) ?? 0,
    );
  }
}
