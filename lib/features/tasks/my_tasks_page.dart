
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class MyTasksPage extends StatelessWidget {
  const MyTasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.me?.id ?? '';
    final my = state.tasks.where((t) => t.assigneeId == me).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('My Tasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Expanded(child: ListView.builder(
          itemCount: my.length,
          itemBuilder: (_, i) {
            final t = my[i];
            return ListTile(
              title: Text(t.title),
              subtitle: Text(t.desc),
              trailing: DropdownButton<String>(
                value: t.assigneeId,
                items: state.team.map((u) => DropdownMenuItem(value: u.id, child: Text(u.displayName))).toList(),
                onChanged: (v) { if (v != null) state.assignTask(t.id, v); },
              ),
            );
          },
        )),
      ],
    );
  }
}
