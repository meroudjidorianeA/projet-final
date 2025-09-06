class Note {
  final int? id;
  final String content;
  final int createdAt; // en millisecondes depuis epoch

  Note({this.id, required this.content, required this.createdAt});

  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'] as int?,
    content: map['content'] as String,
    createdAt: map['createdAt'] as int,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'content': content,
    'createdAt': createdAt,
  };
}
