
class Comment {
  final String id;
  final String authorId;
  final String text;
  final int ts;

  Comment({required this.id, required this.authorId, required this.text, required this.ts});

  factory Comment.from(Map<String, dynamic> j) => Comment(
    id: j['id'], authorId: j['authorId'], text: j['text'], ts: j['ts'],
  );

  Map<String, dynamic> toJson() => {'id': id, 'authorId': authorId, 'text': text, 'ts': ts};
}
