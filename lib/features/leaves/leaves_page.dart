
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class LeavesPage extends StatelessWidget {
  const LeavesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final canApprove = ['owner','admin'].contains(state.me?.role ?? 'member');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Leaves', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(children: [
          OutlinedButton(onPressed: () => _request(context), child: const Text('Request Leave')),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Requests', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DataTable(columns: [
              const DataColumn(label: Text('User')),
              const DataColumn(label: Text('Type')),
              const DataColumn(label: Text('Period')),
              const DataColumn(label: Text('Status')),
              if (canApprove) const DataColumn(label: Text('Action')),
            ], rows: state.leaves.map((l) => DataRow(cells: [
              DataCell(Text(state.team.firstWhere((u) => u.id == l.userId, orElse: () => state.me!).displayName)),
              DataCell(Text(l.type)),
              DataCell(Text('${l.startDate} → ${l.endDate}')),
              DataCell(Text(l.status)),
              if (canApprove) DataCell(Row(children: [
                OutlinedButton(onPressed: () => state.approveLeave(l.id, 'approved'), child: const Text('Approve')),
                const SizedBox(width: 8),
                OutlinedButton(onPressed: () => state.approveLeave(l.id, 'rejected'), child: const Text('Reject')),
              ])),
            ])).toList()),
          ])))),
          const SizedBox(width: 12),
          Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Team Calendar (current month)', style: TextStyle(fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            _MiniCalendar(),
          ])))),
        ]),
      ],
    );
  }

  Future<void> _request(BuildContext context) async {
    final type = TextEditingController(text: 'CL');
    final start = TextEditingController(text: DateTime.now().toIso8601String().substring(0,10));
    final end = TextEditingController(text: DateTime.now().toIso8601String().substring(0,10));
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Request Leave'),
      content: SizedBox(width: 400, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: type, decoration: const InputDecoration(labelText: 'Leave Type (CL/SL/PL)')),
        TextField(controller: start, decoration: const InputDecoration(labelText: 'Start (YYYY-MM-DD)')),
        TextField(controller: end, decoration: const InputDecoration(labelText: 'End (YYYY-MM-DD)')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit'))],
    )) ?? false;
    if (!ok) return;
    // ignore: use_build_context_synchronously
    context.read<AppState>().requestLeave(type.text.trim(), start.text.trim(), end.text.trim());
  }
}

class _MiniCalendar extends StatelessWidget {
  const _MiniCalendar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final startWeekday = first.weekday % 7; // 0 Sun .. 6 Sat
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final cells = <Widget>[];
    for (int i = 0; i < startWeekday; i++) {
      cells.add(Container());
    }
    for (int d = 1; d <= daysInMonth; d++) {
      final dateISO = DateTime(now.year, now.month, d).toIso8601String().substring(0,10);
      final dayLeaves = state.leaves.where((l) => l.status == 'approved' && l.startDate.compareTo(dateISO) <= 0 && l.endDate.compareTo(dateISO) >= 0).toList();
      cells.add(Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(border: Border.all(color: Colors.black12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$d', style: const TextStyle(fontSize: 11)),
          ...dayLeaves.take(3).map((l) => Container(
            alignment: Alignment.centerLeft,
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
            decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(4)),
            child: Text('${state.team.firstWhere((u) => u.id == l.userId, orElse: () => state.me!).displayName} • ${l.type}', style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis),
          )),
        ]),
      ));
    }
    return Column(
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text('Sun'), Text('Mon'), Text('Tue'), Text('Wed'), Text('Thu'), Text('Fri'), Text('Sat')]),
        const SizedBox(height: 6),
        GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells),
      ],
    );
  }
}
