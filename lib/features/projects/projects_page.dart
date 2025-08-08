
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Project List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 12, children: state.projects.map((p) => Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Chip(label: Text(p.privacy == 'private' ? 'Private' : 'Shared'), backgroundColor: p.privacy == 'private' ? Colors.amber.shade100 : Colors.green.shade100),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  OutlinedButton(onPressed: () => state.selectProject(p.id), child: const Text('Open')),
                  const SizedBox(width: 8),
                  OutlinedButton(onPressed: () => state.toggleProjectPrivacy(p.id), child: const Text('Toggle Privacy')),
                ]),
              ],
            ),
          ),
        )).toList()),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => _addProject(context), icon: const Icon(Icons.add), label: const Text('Add Project')),
      ],
    );
  }

  void _addProject(BuildContext context) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Project name?'),
      content: TextField(controller: ctrl),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Create'))],
    )) ?? false;
    if (ok && ctrl.text.trim().isNotEmpty) {
      // ignore: use_build_context_synchronously
      context.read<AppState>().addProject(ctrl.text.trim());
    }
  }
}
