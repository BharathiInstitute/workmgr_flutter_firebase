import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/task.dart' as model;
import 'task_card.dart' as widgets;

class KanbanPage extends StatelessWidget {
  const KanbanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final tasks = state.tasks;
    final todo = tasks.where((t) => t.status == 'Todo').toList();
    final inProgress = tasks.where((t) => t.status == 'In Progress').toList();
    final done = tasks.where((t) => t.status == 'Done').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Kanban', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: () => _openTaskDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('New Task'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: DragAndDropLists(
            children: [
              DragAndDropList(header: _header('Todo', todo.length), children: todo.map((t) => DragAndDropItem(child: widgets.TaskCard(task: t))).toList()),
              DragAndDropList(header: _header('In Progress', inProgress.length), children: inProgress.map((t) => DragAndDropItem(child: widgets.TaskCard(task: t))).toList()),
              DragAndDropList(header: _header('Done', done.length), children: done.map((t) => DragAndDropItem(child: widgets.TaskCard(task: t))).toList()),
            ],
            onItemReorder: (oldItemIndex, oldListIndex, newItemIndex, newListIndex) async {
              final status = ['Todo','In Progress','Done'][newListIndex];
              model.Task movedTask;
              if (oldListIndex == 0) {
                movedTask = todo[oldItemIndex];
              } else if (oldListIndex == 1) {
                movedTask = inProgress[oldItemIndex];
              } else {
                movedTask = done[oldItemIndex];
              }
              await context.read<AppState>().moveTaskToStatus(movedTask.id, status);
            },
            onListReorder: (oldListIndex, newListIndex) {},
            listWidth: 320,
            listPadding: const EdgeInsets.only(right: 12),
            lastItemTargetHeight: 48,
            addLastItemTargetHeightToTop: true,
            listDragHandle: const DragHandle(child: Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.drag_handle))),
            itemDragHandle: const DragHandle(child: Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.drag_indicator))),
          ),
        ),
      ],
    );
  }

  Widget _header(String title, int count) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        CircleAvatar(radius: 12, child: Text('$count')),
      ]),
    );
  }

  void _openTaskDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => const _TaskDialog());
  }
}

class _TaskDialog extends StatefulWidget {
  const _TaskDialog();

  @override
  State<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<_TaskDialog> {
  final title = TextEditingController();
  final desc = TextEditingController();
  String status = 'Todo';
  String priority = 'Medium';
  String start = DateTime.now().toIso8601String().substring(0,10);
  String due = DateTime.now().toIso8601String().substring(0,10);
  String? assigneeId;

  @override
  void initState() {
    super.initState();
    // assigneeId will be set in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    final uniqueTeam = {for (var u in state.team) u.id: u}.values.toList();
    if (assigneeId == null || uniqueTeam.where((u) => u.id == assigneeId).isEmpty) {
      setState(() {
        assigneeId = uniqueTeam.isNotEmpty ? (state.me?.id != null && uniqueTeam.any((u) => u.id == state.me!.id) ? state.me!.id : uniqueTeam.first.id) : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final projectId = state.selectedProjectId ?? (state.projects.isNotEmpty ? state.projects.first.id : '');
    // Ensure unique team members by ID
    final uniqueTeam = {for (var u in state.team) u.id: u}.values.toList();
    return AlertDialog(
      title: const Text('New Task'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
              DropdownButtonFormField<String>(
                value: assigneeId,
                items: uniqueTeam.map((u) => DropdownMenuItem(value: u.id, child: Text(u.displayName))).toList(),
                onChanged: (v) => setState(() => assigneeId = v ?? assigneeId),
                decoration: const InputDecoration(labelText: 'Assignee'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        FilledButton(onPressed: () async {
          if (title.text.trim().isEmpty) return;
          final t = model.Task(
            id: 'new',
            projectId: projectId,
            title: title.text.trim(),
            desc: desc.text.trim(),
            assigneeId: assigneeId ?? '',
            status: status,
            priority: priority,
            startDate: start,
            dueDate: due,
            attachments: [],
            comments: [],
          );
          await state.addTask(t);
          // ignore: use_build_context_synchronously
          Navigator.pop(context);
        }, child: const Text('Save')),
      ],
    );
  }
}
