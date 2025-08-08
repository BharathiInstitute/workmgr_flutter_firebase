
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final isOwner = state.isOwner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Admin & Security', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Members', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...state.team.map((u) => ListTile(
              title: Text(u.displayName),
              subtitle: Text(u.email),
              trailing: DropdownButton<String>(
                value: u.role,
                items: ['owner','admin','member'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: isOwner ? (r) { if (r != null) state.updateUserRole(u.id, r); } : null,
              ),
            )),
            const SizedBox(height: 8),
            if (isOwner) OutlinedButton(onPressed: () => _addMember(context), child: const Text('Add member (placeholder)')),
          ])))),
          const SizedBox(width: 12),
          Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Projects & Privacy', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...state.projects.map((p) => ListTile(
              title: Text(p.name),
              subtitle: Text('Owner: ${p.ownerId}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Chip(label: Text(p.privacy), backgroundColor: p.privacy == 'private' ? Colors.amber.shade100 : Colors.green.shade100),
                const SizedBox(width: 8),
                if (isOwner) OutlinedButton(onPressed: () => state.toggleProjectPrivacy(p.id), child: const Text('Toggle')),
              ]),
            )),
          ])))),
        ]),
      ],
    );
  }

  Future<void> _addMember(BuildContext context) async {
    final name = TextEditingController();
    final email = TextEditingController();
    String role = 'member';
    final ok = await showDialog<bool>(context: context, builder: (_) => StatefulBuilder(builder: (context, setState) => AlertDialog(
      title: const Text('Add member (placeholder)'),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
        TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
        DropdownButtonFormField<String>(value: role, items: ['owner','admin','member'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(), onChanged: (r) => setState(() => role = r!), decoration: const InputDecoration(labelText: 'Role')),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add'))],
    ))) ?? false;
    if (!ok) return;
    // ignore: use_build_context_synchronously
    context.read<AppState>().addMemberPlaceholder(name.text.trim(), email.text.trim(), role);
  }
}
