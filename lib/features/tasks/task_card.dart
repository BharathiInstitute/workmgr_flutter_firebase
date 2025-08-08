import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/task.dart' as model;

class TaskCard extends StatelessWidget {
  final model.Task task;
  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final assignee = state.team.firstWhere((u) => u.id == task.assigneeId, orElse: () => state.me!);
    final due = task.dueDate;
    final overdue = DateTime.tryParse(due) != null && DateTime.parse(due).isBefore(DateTime.now()) && task.status != 'Done';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(task.title.isEmpty ? '(no title)' : task.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            _priorityChip(task.priority),
          ]),
          const SizedBox(height: 4),
          Text(task.desc, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.person, size: 14), const SizedBox(width: 4), Text(assignee.displayName),
            const SizedBox(width: 8), const Text('•'),
            const SizedBox(width: 8), const Icon(Icons.event, size: 14), const SizedBox(width: 4), Text('Due $due'),
            if (overdue) ...[const SizedBox(width: 8), Chip(label: const Text('Overdue'), backgroundColor: Colors.redAccent)],
          ]),
          const SizedBox(height: 8),
          Row(children: [
            OutlinedButton(onPressed: () => _openEdit(context), child: const Text('Open')),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: () => context.read<AppState>().deleteTask(task.id), child: const Text('Delete')),
          ]),
        ]),
      ),
    );
  }

  Widget _priorityChip(String p) {
    Color bg;
    switch (p) {
      case 'Urgent': bg = Colors.red.shade100; break;
      case 'High': bg = Colors.amber.shade100; break;
      case 'Medium': bg = Colors.grey.shade200; break;
      case 'Low': bg = Colors.grey.shade200; break;
      default: bg = Colors.grey.shade200;
    }
    return Chip(label: Text(p), backgroundColor: bg);
  }

  void _openEdit(BuildContext context) {
    showDialog(context: context, builder: (_) => _EditTaskDialog(task: task));
  }
}

class _EditTaskDialog extends StatefulWidget {
  final model.Task task;
  _EditTaskDialog({required this.task});

  @override
  State<_EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<_EditTaskDialog> {
  late TextEditingController title;
  late TextEditingController desc;
  late String status;
  late String priority;
  late String start;
  late String due;
  late String assigneeId;
  late TextEditingController commentCtrl;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    title = TextEditingController(text: t.title);
    desc = TextEditingController(text: t.desc);
    status = t.status;
    priority = t.priority;
    start = t.startDate;
    due = t.dueDate;
    assigneeId = t.assigneeId;
    commentCtrl = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = widget.task;
    return AlertDialog(
      title: const Text('Task'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
            Row(children: [
              Expanded(child: DropdownButtonFormField<String>(value: status, items: ['Todo','In Progress','Done'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(), onChanged: (v) => setState(() => status = v!), decoration: const InputDecoration(labelText: 'Status'))),
              const SizedBox(width: 12),
              Expanded(child: DropdownButtonFormField<String>(value: priority, items: ['Urgent','High','Medium','Low'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(), onChanged: (v) => setState(() => priority = v!), decoration: const InputDecoration(labelText: 'Priority'))),
            ]),
            Row(children: [
              Expanded(child: TextFormField(initialValue: start, decoration: const InputDecoration(labelText: 'Start (YYYY-MM-DD)'), onChanged: (v) => start = v)),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(initialValue: due, decoration: const InputDecoration(labelText: 'Due (YYYY-MM-DD)'), onChanged: (v) => due = v)),
            ]),
            DropdownButtonFormField<String>(value: assigneeId, items: state.team.map((u) => DropdownMenuItem(value: u.id, child: Text(u.displayName))).toList(), onChanged: (v) => setState(() => assigneeId = v ?? assigneeId), decoration: const InputDecoration(labelText: 'Assignee')),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: Text('Comments', style: Theme.of(context).textTheme.titleSmall)),
            const SizedBox(height: 6),
            Column(
              children: t.comments.map((c) => ListTile(
                dense: true,
                title: Text('${state.team.firstWhere((u) => u.id == c.authorId, orElse: () => state.me!).displayName}: ${c.text}'),
                subtitle: Text(DateTime.fromMillisecondsSinceEpoch(c.ts).toString()),
              )).toList(),
            ),
            Row(children: [
              Expanded(child: TextField(controller: commentCtrl, decoration: const InputDecoration(hintText: 'Write a comment… use @Name to mention'))),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: () { state.addComment(t.id, commentCtrl.text); commentCtrl.clear(); }, child: const Text('Send')),
            ]),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        FilledButton(onPressed: () async {
          final updated = model.Task(
            id: t.id, projectId: t.projectId, title: title.text.trim(), desc: desc.text.trim(), assigneeId: assigneeId,
            status: status, priority: priority, startDate: start, dueDate: due, attachments: t.attachments, comments: t.comments,
          );
          await context.read<AppState>().updateTask(updated);
          // ignore: use_build_context_synchronously
          Navigator.pop(context);
        }, child: const Text('Save')),
      ],
    );
  }
}
