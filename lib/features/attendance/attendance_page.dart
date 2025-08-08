
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final today = DateTime.now();
    final todayList = state.attendance.where((a) => DateTime.fromMillisecondsSinceEpoch(a.ts).toLocal().toString().substring(0,10) == today.toString().substring(0,10)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Attendance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(children: [
          OutlinedButton.icon(onPressed: () => _clock(context, 'in'), icon: const Icon(Icons.login), label: const Text('Clock In')),
          const SizedBox(width: 8),
          OutlinedButton.icon(onPressed: () => _clock(context, 'out'), icon: const Icon(Icons.logout), label: const Text('Clock Out')),
        ]),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Today's activity", style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DataTable(columns: const [
                DataColumn(label: Text('When')),
                DataColumn(label: Text('User')),
                DataColumn(label: Text('Type')),
                DataColumn(label: Text('Geo')),
                DataColumn(label: Text('Note')),
              ], rows: todayList.map((a) => DataRow(cells: [
                DataCell(Text(DateTime.fromMillisecondsSinceEpoch(a.ts).toLocal().toString().split(' ').last.split('.').first)),
                DataCell(Text(state.team.firstWhere((u) => u.id == a.userId, orElse: () => state.me!).displayName)),
                DataCell(Text(a.type.toUpperCase())),
                DataCell(Text('${a.lat.toStringAsFixed(4)}, ${a.lng.toStringAsFixed(4)}')),
                DataCell(Text(a.note.isEmpty ? '—' : a.note)),
              ])).toList()),
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _clock(BuildContext context, String type) async {
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Notes? (optional)'),
      content: TextField(controller: noteCtrl),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save'))],
    )) ?? false;
    if (!ok) return;
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        // ignore: use_build_context_synchronously
        context.read<AppState>().toast('Location denied');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      // ignore: use_build_context_synchronously
      context.read<AppState>().clock(type, pos.latitude, pos.longitude, noteCtrl.text);
    } catch (_) {
      // ignore: use_build_context_synchronously
      context.read<AppState>().toast('Geolocation not supported');
    }
  }
}
