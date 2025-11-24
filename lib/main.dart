import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:test_demo/RemoteActivityBanner.dart';
import 'package:test_demo/task.dart';

void main() {
  runApp(const TaskSharingApp());
}

class TaskSharingApp extends StatelessWidget {
  const TaskSharingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Realtime Data Sharing',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const TaskDashboard(),
    );
  }
}

class TaskDashboard extends StatefulWidget {
  const TaskDashboard({super.key});

  @override
  State<TaskDashboard> createState() => _TaskDashboardState();
}

class _TaskDashboardState extends State<TaskDashboard> {
  late final TaskSyncService _syncService;
  final TextEditingController _taskController = TextEditingController();
  final GlobalKey _shareButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _syncService = TaskSyncService(
      ownerId: 'vedantsoni@flutter.dev',
      collaboratorId: 'collaborator@dashboard.dev',
    );
  }

  @override
  void dispose() {
    _taskController.dispose();
    _syncService.dispose();
    super.dispose();
  }

  void _handleSubmit(String value) {
    _syncService.addTask(value, actorId: _syncService.ownerId);
  }

  Future<void> _shareTasks() async {
    final payload = _syncService.exportTasksForSharing();
    if (payload.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least one task before sharing.')),
        );
      }
      return;
    }

    // iOS/iPadOS needs position origin for share sheet
    Rect? sharePositionOrigin;
    final btnContext = _shareButtonKey.currentContext;
    if (btnContext != null) {
      final box = btnContext.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final pos = box.localToGlobal(Offset.zero);
        sharePositionOrigin = Rect.fromLTWH(
          pos.dx,
          pos.dy,
          box.size.width,
          box.size.height,
        );
      }
    }

    await Share.share(
      payload,
      subject: 'Join my realtime task list',
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  void _simulateRemoteChange() {
    _syncService.simulateRemoteUpdate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Task Board'),
        actions: [
          IconButton(
            key: _shareButtonKey,
            tooltip: 'Share via email or other apps',
            onPressed: _shareTasks,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TaskComposer(
              controller: _taskController,
              onSubmit: _handleSubmit,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<List<Task>>(
                stream: _syncService.stream,
                initialData: _syncService.current,
                builder: (context, snapshot) {
                  final tasks = snapshot.data ?? [];
                  return TaskListView(
                    tasks: tasks,
                    onToggle: (task) {
                      _syncService.toggleStatus(
                        task,
                        actorId: _syncService.ownerId,
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            RemoteActivityBanner(onSimulate: _simulateRemoteChange),
          ],
        ),
      ),
    );
  }
}

class TaskComposer extends StatelessWidget {
  const TaskComposer({
    required this.controller,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  void _safeSubmit(BuildContext context) {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    onSubmit(text);
    controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Describe a task to share with teammates',
                ),
                onSubmitted: (_) => _safeSubmit(context),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _safeSubmit(context),
              icon: const Icon(Icons.send),
              label: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskListView extends StatelessWidget {
  const TaskListView({
    required this.tasks,
    required this.onToggle,
    super.key,
  });

  final List<Task> tasks;
  final ValueChanged<Task> onToggle;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text(
          'Share the first task to start collaborating in real time.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return TaskTile(
          task: tasks[index],
          onToggle: () => onToggle(tasks[index]),
        );
      },
    );
  }
}

class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onToggle,
    super.key,
  });

  final Task task;
  final VoidCallback onToggle;

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final statusColor = task.isDone ? theme.tertiary : theme.primary;

    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(
          task.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          color: statusColor,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? theme.onSurfaceVariant : null,
          ),
        ),
        subtitle: Text(
          'Updated by ${task.lastUpdatedBy} • ${_formatTime(task.updatedAt)}',
        ),
        trailing: IconButton(
          tooltip: 'Toggle completion',
          icon: const Icon(Icons.sync),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

class TaskSyncService {
  TaskSyncService({
    required this.ownerId,
    required this.collaboratorId,
  });

  final String ownerId;
  final String collaboratorId;
  final _tasks = <Task>[];
  final _controller = StreamController<List<Task>>.broadcast();
  final _random = Random();

  List<Task> get current => List.unmodifiable(_tasks);
  Stream<List<Task>> get stream => _controller.stream;

  void addTask(String description, {required String actorId}) {
    final text = description.trim();
    if (text.isEmpty) return;

    final task = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: text,
      isDone: false,
      createdBy: actorId,
      lastUpdatedBy: actorId,
      updatedAt: DateTime.now(),
    );
    _tasks.insert(0, task);
    _emit();
  }

  void toggleStatus(Task task, {required String actorId}) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;

    _tasks[index] = _tasks[index].copyWith(
      isDone: !_tasks[index].isDone,
      lastUpdatedBy: actorId,
      updatedAt: DateTime.now(),
    );
    _emit();
  }

  void simulateRemoteUpdate() {
    if (_tasks.isEmpty) {
      addTask('Collaborator kickoff task', actorId: collaboratorId);
      return;
    }
    final task = _tasks[_random.nextInt(_tasks.length)];
    toggleStatus(task, actorId: collaboratorId);
  }

  String exportTasksForSharing() {
    if (_tasks.isEmpty) return '';

    final buffer = StringBuffer()
      ..writeln('Realtime Data Sharing')
      ..writeln('Owner: $ownerId')
      ..writeln('Collaborator: $collaboratorId')
      ..writeln('')
      ..writeln('Open this link in your favorite email/messenger to join:')
      ..writeln('mailto:$ownerId?subject=Task%20Board%20Invite')
      ..writeln('')
      ..writeln('Current tasks:');

    for (final task in _tasks) {
      final status = task.isDone ? 'Done' : 'Active';
      buffer.writeln('• ${task.title} ($status) – last updated by ${task.lastUpdatedBy}');
    }

    return buffer.toString();
  }

  void _emit() {
    _controller.add(List.unmodifiable(_tasks));
  }

  void dispose() {
    _controller.close();
  }
}
