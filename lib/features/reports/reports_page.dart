
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final open = state.tasks.where((t) => t.status != 'Done').length;
    final overdue = state.tasks.where((t) {
      final d = DateTime.tryParse(t.dueDate);
      return d != null && d.isBefore(DateTime.now()) && t.status != 'Done';
    }).length;
    final byPriority = ['Urgent','High','Medium','Low'].map((p) => {'p': p, 'n': state.tasks.where((t) => t.priority == p).length}).toList();
    final todayStr = DateTime.now().toLocal().toString().substring(0,10);
    final attToday = state.attendance.where((a) => DateTime.fromMillisecondsSinceEpoch(a.ts).toLocal().toString().substring(0,10) == todayStr).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Reports (Lite)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(spacing: 12, children: [
          _StatCard(title: 'Open tasks', value: open.toString()),
          _StatCard(title: 'Overdue', value: overdue.toString(), warn: true),
          Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('By priority', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            ...byPriority.map((e) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: const [Icon(Icons.flag, size: 16), SizedBox(width: 6),]),
              Text(e['p'] as String),
              Chip(label: Text('${e['n']}')),
            ])).toList(),
          ]))),
        ]),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Attendance — Today', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          if (attToday.isEmpty) const Text('No entries yet.', style: TextStyle(color: Colors.grey)),
          ...attToday.map((a) => Row(children: [
            const Icon(Icons.access_time, size: 16), const SizedBox(width: 6),
            Text(TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(a.ts)).format(context)),
            const SizedBox(width: 8), Text('• ${state.team.firstWhere((u) => u.id == a.userId, orElse: () => state.me!).displayName} • ${a.type.toUpperCase()} • ${a.lat.toStringAsFixed(3)}, ${a.lng.toStringAsFixed(3)}'),
          ])).toList(),
        ]))),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final bool warn;
  const _StatCard({required this.title, required this.value, this.warn = false});

  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: warn ? Colors.red : null)),
    ])));
  }
}
