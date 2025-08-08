
enum TaskStatus { todo, inProgress, done }
enum Priority { urgent, high, medium, low }
enum LeaveStatus { pending, approved, rejected }

String statusLabel(TaskStatus s) => switch(s) {
  TaskStatus.todo => 'Todo',
  TaskStatus.inProgress => 'In Progress',
  TaskStatus.done => 'Done',
};

String priorityLabel(Priority p) => switch(p) {
  Priority.urgent => 'Urgent',
  Priority.high => 'High',
  Priority.medium => 'Medium',
  Priority.low => 'Low',
};
