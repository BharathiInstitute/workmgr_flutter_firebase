
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../tasks/kanban_page.dart';
import '../tasks/my_tasks_page.dart';
import '../projects/projects_page.dart';
import '../attendance/attendance_page.dart';
import '../leaves/leaves_page.dart';
import '../reports/reports_page.dart';
import '../admin/admin_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Manager — Flutter + Firebase'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: DropdownButton<String>(
              value: state.me?.id,
              items: state.team.map((u) => DropdownMenuItem(value: u.id, child: Text('${u.displayName} • ${u.role}'))).toList(),
              onChanged: (_) {},
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: index,
            onDestinationSelected: (i) => setState(() => index = i),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.view_kanban_outlined), label: Text('Kanban')),
              NavigationRailDestination(icon: Icon(Icons.checklist), label: Text('My Tasks')),
              NavigationRailDestination(icon: Icon(Icons.work_outline), label: Text('Projects')),
              NavigationRailDestination(icon: Icon(Icons.access_time), label: Text('Attendance')),
              NavigationRailDestination(icon: Icon(Icons.event_available), label: Text('Leaves')),
              NavigationRailDestination(icon: Icon(Icons.assessment), label: Text('Reports')),
              NavigationRailDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: Text('Admin')),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: [
                const KanbanPage(),
                const MyTasksPage(),
                const ProjectsPage(),
                const AttendancePage(),
                const LeavesPage(),
                const ReportsPage(),
                const AdminPage(),
              ][index],
            ),
          ),
        ],
      ),
      bottomSheet: state.notifications.isEmpty ? null : Container(
        alignment: Alignment.bottomRight,
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: state.notifications.map((n) => Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black12)], border: Border.all(color: Colors.black12)),
            child: Row(mainAxisSize: MainAxisSize.min, children: const [Icon(Icons.notifications), SizedBox(width: 8), Text('')]),
          )).toList(),
        ),
      ),
    );
  }
}
