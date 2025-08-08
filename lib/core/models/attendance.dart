
class AttendanceRecord {
  final String id;
  final String userId;
  final String type; // in | out
  final int ts;
  final double lat;
  final double lng;
  final String note;

  AttendanceRecord({required this.id, required this.userId, required this.type, required this.ts, required this.lat, required this.lng, required this.note});

  factory AttendanceRecord.from(Map<String, dynamic> j, String id) => AttendanceRecord(
    id: id, userId: j['userId'], type: j['type'], ts: j['ts'], lat: (j['lat'] as num).toDouble(), lng: (j['lng'] as num).toDouble(), note: j['note'] ?? '',
  );
}
