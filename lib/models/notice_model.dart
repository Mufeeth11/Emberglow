/// Represents a school notice or circular fetched from the remote API.
class NoticeModel {
  const NoticeModel({
    required this.id,
    required this.title,
    required this.body,
  });

  final int id;
  final String title;
  final String body;

  /// Creates a [NoticeModel] from a JSON object returned by the notices API.
  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String? ?? '').trim(),
      body: (json['body'] as String? ?? '').trim(),
    );
  }

  /// Converts this notice to a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
    };
  }
}

