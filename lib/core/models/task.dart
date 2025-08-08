
import 'comment.dart';
import 'enums.dart';

class Task {
  final String id;
  final String projectId;
  String title;
  String desc;
  String assigneeId;
  String status;   // 'Todo' | 'In Progress' | 'Done' (using strings to match web client)
  String priority; // 'Urgent' | 'High' | 'Medium' | 'Low'
  String startDate;
  String dueDate;
  List<Map<String, dynamic>> attachments;
  List<Comment> comments;

  Task({
    required this.id,
    required this.projectId,
    required this.title,
    required this.desc,
    required this.assigneeId,
    required this.status,
    required this.priority,
    required this.startDate,
    required this.dueDate,
    required this.attachments,
    required this.comments,
  });

  factory Task.from(Map<String, dynamic> j, String id) => Task(
    id: id,
    projectId: j['projectId'],
    title: j['title'] ?? '',
    desc: j['desc'] ?? '',
    assigneeId: j['assigneeId'] ?? '',
    status: j['status'] ?? 'Todo',
    priority: j['priority'] ?? 'Medium',
    startDate: j['startDate'] ?? '',
    dueDate: j['dueDate'] ?? '',
    attachments: (j['attachments'] as List? ?? []).cast<Map<String, dynamic>>(),
    comments: (j['comments'] as List? ?? []).map((e) => Comment.from(Map<String, dynamic>.from(e))).toList(),
  );

  Map<String, dynamic> toJson() => {
    'projectId': projectId,
    'title': title,
    'desc': desc,
    'assigneeId': assigneeId,
    'status': status,
    'priority': priority,
    'startDate': startDate,
    'dueDate': dueDate,
    'attachments': attachments,
    'comments': comments.map((e) => e.toJson()).toList(),
  };
}
