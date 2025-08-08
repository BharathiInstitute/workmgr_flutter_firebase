
class Project {
  final String id;
  String name;
  String privacy; // 'shared' | 'private'
  String ownerId;
  List<String> memberIds;

  Project({required this.id, required this.name, required this.privacy, required this.ownerId, required this.memberIds});

  factory Project.from(Map<String, dynamic> j, String id) => Project(
    id: id, name: j['name'], privacy: j['privacy'], ownerId: j['ownerId'], memberIds: (j['memberIds'] as List).cast<String>(),
  );

  Map<String, dynamic> toJson() => {'name': name, 'privacy': privacy, 'ownerId': ownerId, 'memberIds': memberIds};
}
