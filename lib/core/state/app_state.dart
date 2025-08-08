import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import '../../firebase_config.dart';
import '../models/member.dart';
import '../models/project.dart';
import '../models/task.dart' as model;
// import '../models/comment.dart';
import '../models/attendance.dart';
import '../models/leave.dart';

class AppState extends ChangeNotifier {
  final FirebaseFirestore db;
  final FirebaseStorage storage;
  final FirebaseAuth auth;

  AppState({required this.db, required this.storage, required this.auth});

  AppMember? me;
  List<AppMember> team = [];
  List<Project> projects = [];
  List<model.Task> tasks = [];
  List<AttendanceRecord> attendance = [];
  List<LeaveRequest> leaves = [];
  List<String> notifications = [];

  String? selectedProjectId;

  StreamSubscription<QuerySnapshot<Object?>>? _subMembers;
  StreamSubscription<QuerySnapshot<Object?>>? _subProjectsShared;
  StreamSubscription<QuerySnapshot<Object?>>? _subProjectsMine;
  StreamSubscription<QuerySnapshot<Object?>>? _subTasks;
  StreamSubscription<QuerySnapshot<Object?>>? _subAttendance;
  StreamSubscription<QuerySnapshot<Object?>>? _subLeaves;

  String get ws => 'workspaces/${FirebaseConfig.workspaceId}';

  Future<void> start() async {
    final user = auth.currentUser;
    if (user == null) {
      // Handle not logged in
      return;
    }
    final uid = user.uid;
    // watch membership
    _subMembers = db.collection('$ws/members').snapshots().listen((snap) {
      team = snap.docs.map((d) => AppMember.from(d.data(), d.id)).toList();
      me = team.firstWhere(
        (m) => m.id == uid,
        orElse: () => AppMember(
          id: uid,
          email: user.email ?? '',
          displayName: user.displayName ?? '',
          role: 'member',
        ),
      );
      notifyListeners();
    });

    // projects: shared + where memberIds contains me
    _subProjectsShared = db.collection('$ws/projects').where('privacy', isEqualTo: 'shared').snapshots().listen((snap) {
      final shared = snap.docs.map((d) => Project.from(d.data(), d.id)).toList();
      projects = _mergeProjects(shared, projects);
      _refreshTasksSub();
      notifyListeners();
    });
    _subProjectsMine = db.collection('$ws/projects').where('memberIds', arrayContains: uid).snapshots().listen((snap) {
      final mine = snap.docs.map((d) => Project.from(d.data(), d.id)).toList();
      projects = _mergeProjects(mine, projects);
      if (selectedProjectId == null && projects.isNotEmpty) selectedProjectId = projects.first.id;
      _refreshTasksSub();
      notifyListeners();
    });

    // attendance + leaves (whole workspace; rules limit visibility)
    _subAttendance = db.collection('$ws/attendance').snapshots().listen((snap) {
      attendance = snap.docs.map((d) => AttendanceRecord.from(d.data(), d.id)).toList();
      notifyListeners();
    });
    _subLeaves = db.collection('$ws/leaves').snapshots().listen((snap) {
      leaves = snap.docs.map((d) => LeaveRequest.from(d.data(), d.id)).toList();
      notifyListeners();
    });
  }

  void disposeSubs() {
    _subMembers?.cancel();
    _subProjectsShared?.cancel();
    _subProjectsMine?.cancel();
    _subTasks?.cancel();
    _subAttendance?.cancel();
    _subLeaves?.cancel();
  }

  void _refreshTasksSub() {
    _subTasks?.cancel();
    final uid = auth.currentUser!.uid;
    Query q;
    if (selectedProjectId != null) {
      q = db.collection('$ws/tasks').where('projectId', isEqualTo: selectedProjectId);
    } else {
      q = db.collection('$ws/tasks').where('assigneeId', isEqualTo: uid);
    }
    _subTasks = q.snapshots().listen((snap) {
      tasks = snap.docs.map((d) => model.Task.from(d.data() as Map<String, dynamic>, d.id)).toList();
      notifyListeners();
    });
  }

  List<Project> _mergeProjects(List<Project> a, List<Project> b) {
    final map = { for (var p in b) p.id : p };
    for (var p in a) { map[p.id] = p; }
    return map.values.toList();
  }

  // --- helpers ---
  bool get isOwner => (me?.role ?? 'member') == 'owner' || (auth.currentUser?.email ?? '').toLowerCase() == FirebaseConfig.ownerEmail.toLowerCase();
  // Optionally, add a null check for auth.currentUser in isOwner
  // bool get isOwner => (me?.role ?? 'member') == 'owner' || ((auth.currentUser?.email ?? '').toLowerCase() == FirebaseConfig.ownerEmail.toLowerCase());

  void toast(String msg) {
    notifications.insert(0, msg);
    if (notifications.length > 5) notifications = notifications.sublist(0,5);
    notifyListeners();
    Future.delayed(const Duration(seconds: 3), () {
      notifications.remove(msg);
      notifyListeners();
    });
  }

  // --- actions ---
  Future<void> selectProject(String id) async {
    selectedProjectId = id;
    _refreshTasksSub();
    notifyListeners();
  }

  Future<void> addProject(String name) async {
    if (!isOwner) { toast('Owner only'); return; }
    final uid = auth.currentUser!.uid;
    await db.collection('$ws/projects').add({
      'name': name,
      'privacy': 'private',
      'ownerId': uid,
      'memberIds': [uid],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    toast('Project created');
  }

  Future<void> toggleProjectPrivacy(String id) async {
    final ref = db.doc('$ws/projects/$id');
    final snap = await ref.get(); if (!snap.exists) return;
    final privacy = (snap.data()!['privacy'] == 'private') ? 'shared' : 'private';
    await ref.update({'privacy': privacy, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> addMemberPlaceholder(String name, String email, String role) async {
    // Placeholder member doc; real users appear on first login via Cloud Function
    await db.collection('$ws/members').add({'displayName': name, 'email': email, 'role': role});
  }

  Future<void> updateUserRole(String userId, String role) async {
    await db.doc('$ws/members/$userId').update({'role': role});
  }

  Future<void> addTask(model.Task t) async {
    await db.collection('$ws/tasks').add(t.toJson());
    toast('Task created');
  }

  Future<void> updateTask(model.Task t) async {
    await db.doc('$ws/tasks/${t.id}').update(t.toJson());
    toast('Task updated');
  }

  Future<void> deleteTask(String id) async {
    await db.doc('$ws/tasks/$id').delete();
    toast('Task deleted');
  }

  Future<void> moveTaskToStatus(String id, String status) async {
    await db.doc('$ws/tasks/$id').update({'status': status});
  }

  Future<void> assignTask(String id, String assigneeId) async {
    await db.doc('$ws/tasks/$id').update({'assigneeId': assigneeId});
    final u = team.firstWhere((e) => e.id == assigneeId, orElse: () => AppMember(id: assigneeId, email: '', displayName: 'User', role: 'member'));
    toast('Assigned to ${u.displayName}');
  }

  Future<void> addComment(String taskId, String text) async {
    final ref = db.doc('$ws/tasks/$taskId');
    final snap = await ref.get();
    if (!snap.exists) return;
    final comments = (snap.data()!['comments'] as List? ?? []);
    comments.add({'id': DateTime.now().millisecondsSinceEpoch.toString(), 'authorId': auth.currentUser!.uid, 'text': text, 'ts': DateTime.now().millisecondsSinceEpoch});
    await ref.update({'comments': comments});
  }

  Future<void> clock(String type, double lat, double lng, String note) async {
    await db.collection('$ws/attendance').add({'userId': auth.currentUser!.uid, 'type': type, 'ts': DateTime.now().millisecondsSinceEpoch, 'lat': lat, 'lng': lng, 'note': note});
    toast('Clock ${type == 'in' ? 'in' : 'out'} recorded');
  }

  Future<void> requestLeave(String type, String start, String end) async {
    await db.collection('$ws/leaves').add({'userId': auth.currentUser!.uid, 'type': type.toUpperCase(), 'startDate': start, 'endDate': end, 'status': 'pending'});
    toast('Leave requested');
  }

  Future<void> approveLeave(String id, String status) async {
    await db.doc('$ws/leaves/$id').update({'status': status});
  }

  Future<String> uploadAttachment(String projectId, String taskId, String fileName, List<int> bytes, String contentType) async {
    final path = 'workspaces/${FirebaseConfig.workspaceId}/projects/$projectId/tasks/$taskId/$fileName';
    final ref = storage.ref(path);
    final meta = SettableMetadata(contentType: contentType);
    await ref.putData(Uint8List.fromList(bytes), meta);
    return ref.getDownloadURL();
  }
}
