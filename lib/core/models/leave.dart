
class LeaveRequest {
  final String id;
  final String userId;
  final String type; // CL/SL/PL
  String startDate;
  String endDate;
  String status; // pending | approved | rejected

  LeaveRequest({required this.id, required this.userId, required this.type, required this.startDate, required this.endDate, required this.status});

  factory LeaveRequest.from(Map<String, dynamic> j, String id) => LeaveRequest(
    id: id, userId: j['userId'], type: j['type'], startDate: j['startDate'], endDate: j['endDate'], status: j['status'],
  );
}
