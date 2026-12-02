import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/brand.dart';

import '../../models/planning_insight.dart';
import '../../models/task_item.dart';
import '../../services/notification_service.dart';
import '../../state/app_state.dart';
import '../../widgets/coach_mark_overlay.dart';
import '../premium/premium_screen.dart';
import 'today_parts.dart';
import '../../widgets/tutorial_wrapper.dart';

final GlobalKey _progressCardKey = GlobalKey(debugLabel: 'today-progress');
final GlobalKey _dailyPlanKey = GlobalKey(debugLabel: 'today-daily-plan');
final GlobalKey _brainDumpKey = GlobalKey(debugLabel: 'today-brain-dump');
final GlobalKey _overwhelmedKey = GlobalKey(debugLabel: 'today-overwhelmed');
final GlobalKey _energyMatchingKey = GlobalKey(debugLabel: 'today-energy');
final GlobalKey _firstTaskKey = GlobalKey(debugLabel: 'today-first-task');
final GlobalKey _fabKey = GlobalKey(debugLabel: 'today-fab');

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final tasks = appState.todayTasks;
        final openTasks = tasks.where((task) => !task.isCompleted).toList();
        final hasPlan =
            appState.hasDailyAiPlan && appState.dailyFocusTasks.isNotEmpty;
        final nextTask =
            openTasks.isEmpty
                ? null
                : (hasPlan ? appState.dailyFocusTasks.first : openTasks.first);

        Widget taskRow(TaskItem task, int index) {
          return KeyedSubtree(
            key: index == 0 ? _firstTaskKey : null,
            child: Dismissible(
              key: ValueKey(task.id),
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE7E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete_outline),
              ),
              onDismissed: (_) => appState.deleteTask(task.id),
              child: TaskCard(
                task: task,
                onToggle: () => appState.toggleTask(task),
                onStart: () => _openFocusMode(context, task),
                onEdit: () => _openEditTask(context, task),
              ),
            ),
          );
        }

        return TutorialWrapper(
          tutorialId: 'today_home',
          steps: _tutorialSteps(appState),
          child: Scaffold(
            floatingActionButton: FloatingActionButton(
              key: _fabKey,
              heroTag: null,
              tooltip: 'Add task',
              onPressed: () => _openAddTask(context),
              child: const Icon(Icons.add_rounded, size: 28),
            ),
            body: ListView(
              padding: const EdgeInsets.only(bottom: 110),
              children: [
                TodayHeader(appState: appState, progressKey: _progressCardKey),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (tasks.isEmpty)
                        EmptyTodayCard(
                          onBrainDump: () => _openBrainDump(context),
                          onAdd: () => _openAddTask(context),
                        )
                      else if (nextTask == null)
                        AllDoneCard(onAdd: () => _openAddTask(context))
                      else
                        NextStepCard(
                          key: ValueKey('next-${nextTask.id}'),
                          appState: appState,
                          task: nextTask,
                          onStart: (task) => _openFocusMode(context, task),
                        ),
                      const SizedBox(height: 28),
                      if (hasPlan)
                        FocusPlanSection(
                          markerKey: _dailyPlanKey,
                          appState: appState,
                          taskBuilder: taskRow,
                        )
                      else if (tasks.isNotEmpty) ...[
                        SectionTitle(
                          title: 'Your list',
                          subtitle:
                              '${openTasks.length} to do · swipe left to delete',
                        ),
                        for (final entry in tasks.asMap().entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: taskRow(entry.value, entry.key),
                          ),
                      ],
                      const SizedBox(height: 18),
                      const SectionTitle(title: 'When it\'s too much'),
                      TodayTools(
                        locked: !appState.hasOverwhelmDetector,
                        brainDumpKey: _brainDumpKey,
                        overwhelmedKey: _overwhelmedKey,
                        onBrainDump: () => _openBrainDump(context),
                        onOverwhelmed: () => _openOverwhelmed(context),
                        onEmergency: () => _openEmergencyMode(context),
                      ),
                      const SizedBox(height: 24),
                      if (appState.hasEnergyMatching)
                        EnergyCard(key: _energyMatchingKey, appState: appState),
                      if (appState.hasAutoRescheduler &&
                          openTasks.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        PlanTomorrowCard(appState: appState),
                      ],
                      if (!appState.hasPremium) ...[
                        const SizedBox(height: 14),
                        PremiumBanner(onTap: () => _openPremium(context)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<CoachMarkStep> _tutorialSteps(AppState appState) {
    return <CoachMarkStep>[
      CoachMarkStep(
        targetKey: _progressCardKey,
        title: 'Progress',
        description: 'See what is done.',
      ),
      if (appState.hasDailyAiPlan && appState.dailyFocusTasks.isNotEmpty)
        CoachMarkStep(
          targetKey: _dailyPlanKey,
          title: 'Focus',
          description: 'See your top tasks.',
        ),
      CoachMarkStep(
        targetKey: _brainDumpKey,
        title: 'Brain Dump',
        description: 'Clear your head fast.',
      ),
      CoachMarkStep(
        targetKey: _overwhelmedKey,
        title: 'Overwhelmed',
        description: 'Get one next step.',
      ),
      if (appState.hasEnergyMatching)
        CoachMarkStep(
          targetKey: _energyMatchingKey,
          title: 'Energy',
          description: 'Match tasks to energy.',
        ),
      CoachMarkStep(
        targetKey: _firstTaskKey,
        title: 'Tasks',
        description: 'Tap to edit or start.',
      ),
      CoachMarkStep(
        targetKey: _fabKey,
        title: 'Add',
        description: 'Add a task fast.',
      ),
    ];
  }

  Future<void> _openAddTask(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskEditorSheet(appState: appState),
    );
  }

  Future<void> _openEditTask(BuildContext context, TaskItem task) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskEditorSheet(appState: appState, task: task),
    );
  }

  Future<void> _openBrainDump(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => BrainDumpScreen(appState: appState)),
    );
  }

  Future<void> _openPremium(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PremiumScreen(appState: appState)),
    );
  }

  Future<void> _openOverwhelmed(BuildContext context) async {
    if (!appState.hasOverwhelmDetector) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => PremiumScreen(appState: appState)),
      );
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => OverwhelmedScreen(appState: appState)),
    );
  }

  Future<void> _openFocusMode(BuildContext context, TaskItem task) async {
    appState.markFocus(task);
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FocusModeScreen(task: task, appState: appState),
      ),
    );
  }

  Future<void> _openEmergencyMode(BuildContext context) async {
    if (!appState.hasAdhdEmergencyMode) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => PremiumScreen(appState: appState)),
      );
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EmergencyModeScreen(appState: appState),
      ),
    );
  }
}

class TaskEditorSheet extends StatefulWidget {
  const TaskEditorSheet({super.key, required this.appState, this.task});

  final AppState appState;
  final TaskItem? task;

  @override
  State<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<TaskEditorSheet> {
  late final TextEditingController _titleController;
  late int _duration;
  late bool _completed;
  List<String> _microSteps = const <String>[];
  bool _isGeneratingMicroSteps = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _duration = widget.task?.durationMinutes ?? 10;
    _completed = widget.task?.isCompleted ?? false;
    if (widget.task != null && widget.appState.hasMicroStepGenerator) {
      _loadMicroSteps(widget.task!.title);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEdit ? 'Edit Task' : 'Add Task',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Title',
              filled: true,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          if (_isEdit && widget.appState.hasMicroStepGenerator) ...[
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed:
                  _isGeneratingMicroSteps
                      ? null
                      : () => _loadMicroSteps(
                        _titleController.text.trim().isEmpty
                            ? widget.task!.title
                            : _titleController.text.trim(),
                      ),
              child:
                  _isGeneratingMicroSteps
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Text('Generate Micro-Steps'),
            ),
            if (_microSteps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: const Color(0xFFF8F8FF),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Micro-Step Generator',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ..._microSteps.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('${entry.key + 1}. ${entry.value}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ] else if (_isEdit) ...[
            const SizedBox(height: 16),
            _PremiumLockRow(
              title: 'Micro-Steps',
              subtitle: 'Premium',
              onPressed: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => PremiumScreen(appState: widget.appState),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _duration,
            decoration: const InputDecoration(
              labelText: 'Duration',
              filled: true,
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
            items:
                const <int>[5, 10, 15, 30, 60]
                    .map(
                      (value) => DropdownMenuItem<int>(
                        value: value,
                        child: Text('$value min'),
                      ),
                    )
                    .toList(),
            onChanged: (value) => setState(() => _duration = value ?? 10),
          ),
          if (_isEdit) ...[
            const SizedBox(height: 16),
            SwitchListTile(
              value: _completed,
              contentPadding: EdgeInsets.zero,
              title: const Text('Completed'),
              onChanged: (value) => setState(() => _completed = value),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(_isEdit ? 'Cancel' : 'Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(_isEdit ? 'Save' : 'Save'),
                ),
              ),
            ],
          ),
          if (_isEdit) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  widget.appState.deleteTask(widget.task!.id);
                  Navigator.of(context).pop();
                },
                child: const Text('Delete'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      return;
    }

    if (_isEdit) {
      widget.appState.updateTask(
        taskId: widget.task!.id,
        title: title,
        durationMinutes: _duration,
        completed: _completed,
      );
    } else {
      widget.appState.addTask(title: title, durationMinutes: _duration);
    }
    Navigator.of(context).pop();
  }

  Future<void> _loadMicroSteps(String title) async {
    setState(() => _isGeneratingMicroSteps = true);
    final steps = await widget.appState.generateMicroStepsWithAi(title);
    if (!mounted) {
      return;
    }
    setState(() {
      _microSteps = steps;
      _isGeneratingMicroSteps = false;
    });
  }
}

class BrainDumpScreen extends StatefulWidget {
  const BrainDumpScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<BrainDumpScreen> createState() => _BrainDumpScreenState();
}

class _BrainDumpScreenState extends State<BrainDumpScreen> {
  final TextEditingController _controller = TextEditingController();
  List<TaskItem> _generatedTasks = const <TaskItem>[];
  PlanningInsight? _planningInsight;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.appState.brainDumpText;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Brain Dump')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.appState.hasPremium
                    ? 'Unlimited brain dumps'
                    : 'Free plan: 1 use per day',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Write everything you need to do...',
                  filled: true,
                  border: OutlineInputBorder(borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isGenerating ? null : _generate,
                child:
                    _isGenerating
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Text('Generate'),
              ),
              if (!widget.appState.canUseBrainDumpToday &&
                  !widget.appState.hasPremium) ...[
                const SizedBox(height: 12),
                const Text('Limit reached today.'),
              ],
              if (!widget.appState.hasAiPrioritySuggestions) ...[
                const SizedBox(height: 12),
                _PremiumLockRow(
                  title: 'AI Suggestions',
                  subtitle: 'Premium',
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder:
                            (_) => PremiumScreen(appState: widget.appState),
                      ),
                    );
                  },
                ),
              ],
              if (_generatedTasks.isNotEmpty) ...[
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      if (_planningInsight != null &&
                          widget.appState.hasAiPrioritySuggestions)
                        _PlanningInsightCard(insight: _planningInsight!),
                      ..._generatedTasks.map((task) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(task.title),
                          subtitle: Text('${task.durationMinutes} min'),
                        );
                      }),
                    ],
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () {
                    widget.appState.addTasksToToday(_generatedTasks);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Add To Today'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generate() async {
    final allowed = await widget.appState.registerBrainDumpUse();
    if (!allowed) {
      setState(() {});
      return;
    }
    setState(() => _isGenerating = true);
    final generatedTasks = widget.appState.generatePlanFromBrainDump(
      _controller.text,
    );
    final planningInsight =
        widget.appState.hasAiPrioritySuggestions
            ? await widget.appState.generatePlanningInsightWithAi(
              _controller.text,
            )
            : null;
    if (!mounted) {
      return;
    }
    setState(() {
      _generatedTasks = generatedTasks;
      _planningInsight = planningInsight;
      _isGenerating = false;
    });
  }
}

class OverwhelmedScreen extends StatefulWidget {
  const OverwhelmedScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<OverwhelmedScreen> createState() => _OverwhelmedScreenState();
}

class _OverwhelmedScreenState extends State<OverwhelmedScreen> {
  OverwhelmRecommendation? _recommendation;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecommendation();
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final recommendation = _recommendation;
    final task = recommendation?.task;

    Future<void> start(TaskItem task) async {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => FocusModeScreen(task: task, appState: appState),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child:
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : recommendation == null || task == null
                  ? Center(
                    child: Text(
                      'Nothing open on your list. You can rest.',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Breathe.\nJust one thing.',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ignore everything else. ${recommendation.explanation}',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyLarge?.copyWith(color: Brand.inkSoft),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: Brand.softShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Do only this',
                              style: TextStyle(
                                color: Brand.indigo,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              task.title,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${recommendation.estimatedMinutes} min · ${_energyLabel(recommendation.energy)} energy',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 18),
                              child: Divider(height: 1),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: Brand.tint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.directions_walk_rounded,
                                    color: Brand.indigo,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your first tiny step',
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        recommendation.microStep,
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.titleLarge,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => start(task),
                          icon: const Icon(Icons.play_arrow_rounded, size: 26),
                          label: const Text('Start this task'),
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }

  Future<void> _loadRecommendation() async {
    final recommendation =
        await widget.appState.generateOverwhelmRecommendationWithAi();
    if (!mounted) {
      return;
    }
    setState(() {
      _recommendation = recommendation;
      _isLoading = false;
    });
  }
}

class _PlanningInsightCard extends StatelessWidget {
  const _PlanningInsightCard({required this.insight});

  final PlanningInsight insight;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: const Color(0xFFF4F5FF),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI Priority Suggestions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _PriorityGroup(
              title: 'High',
              tasks:
                  insight.tasks
                      .where((task) => task.priority == PriorityLevel.high)
                      .toList(),
            ),
            const SizedBox(height: 8),
            _PriorityGroup(
              title: 'Medium',
              tasks:
                  insight.tasks
                      .where((task) => task.priority == PriorityLevel.medium)
                      .toList(),
            ),
            const SizedBox(height: 8),
            _PriorityGroup(
              title: 'Low',
              tasks:
                  insight.tasks
                      .where((task) => task.priority == PriorityLevel.low)
                      .toList(),
            ),
            const SizedBox(height: 12),
            Text(
              insight.suggestion,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumLockRow extends StatelessWidget {
  const _PremiumLockRow({
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE4F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF667085)),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onPressed,
            icon: const Icon(Icons.lock_outline),
            color: const Color(0xFF667085),
            visualDensity: VisualDensity.compact,
            tooltip: 'Open Premium',
          ),
        ],
      ),
    );
  }
}

class _PriorityGroup extends StatelessWidget {
  const _PriorityGroup({required this.title, required this.tasks});

  final String title;
  final List<PrioritizedTask> tasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        if (tasks.isEmpty)
          const Text('No tasks')
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '${task.title} • ${task.durationMinutes} min • ${_energyLabel(task.energy)} energy',
              ),
            ),
          ),
      ],
    );
  }
}

String _energyLabel(TaskEnergy energy) {
  switch (energy) {
    case TaskEnergy.low:
      return 'Low';
    case TaskEnergy.medium:
      return 'Medium';
    case TaskEnergy.high:
      return 'High';
  }
}

class EmergencyModeScreen extends StatelessWidget {
  const EmergencyModeScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final task = appState.emergencyTask;

    return Scaffold(
      appBar: AppBar(title: const Text('ADHD Emergency Mode')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child:
              task == null
                  ? const Center(child: Text('No task available right now.'))
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Everything feels impossible.',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      const Text('Ignore everything else.'),
                      const SizedBox(height: 24),
                      Card(
                        color: const Color(0xFFFFF7E8),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text('${task.durationMinutes} min'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'One step only',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        appState.emergencyStep,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () async {
                          appState.markFocus(task);
                          await Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              fullscreenDialog: true,
                              builder:
                                  (_) => FocusModeScreen(
                                    task: task,
                                    appState: appState,
                                  ),
                            ),
                          );
                        },
                        child: const Text('Start This Only'),
                      ),
                      const SizedBox(height: 12),
                      Text('Next step: ${appState.emergencyNextStep}'),
                    ],
                  ),
        ),
      ),
    );
  }
}

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({
    super.key,
    required this.task,
    required this.appState,
  });

  final TaskItem task;
  final AppState appState;

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> {
  Timer? _timer;
  late final DateTime _startedAt;
  late int _remainingSeconds;
  bool _isPaused = false;
  bool _isFinished = false;

  // The countdown is derived from the wall clock, not from counting ticks:
  // iOS suspends Dart timers in the background, so a tick counter would
  // freeze while the user is away from the app.
  DateTime? _endsAt;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _remainingSeconds = widget.task.durationMinutes * 60;
    _resumeCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (!_isFinished) {
      NotificationService.instance.cancelFocusEnd();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = widget.task.durationMinutes * 60;
    final progress =
        totalSeconds == 0 ? 0.0 : 1 - (_remainingSeconds / totalSeconds);

    Future<void> exit() async {
      final shouldExit = await _confirmExit(context);
      if (shouldExit && context.mounted) {
        widget.appState.clearFocus();
        Navigator.of(context).pop();
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) => exit(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(gradient: Brand.gradient),
            child: SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child:
                    _isFinished
                        ? const _FocusDone(key: ValueKey('done'))
                        : Padding(
                          key: const ValueKey('timer'),
                          padding: const EdgeInsets.fromLTRB(16, 8, 24, 24),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  onPressed: exit,
                                  tooltip: 'Exit focus',
                                  color: Colors.white,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 28,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Text(
                                  widget.task.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(color: Colors.white),
                                ),
                              ),
                              const SizedBox(height: 36),
                              SizedBox(
                                width: 290,
                                height: 290,
                                child: CustomPaint(
                                  painter: _RingPainter(progress: progress),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _formatTime(_remainingSeconds),
                                          style: const TextStyle(
                                            fontFamily: Brand.display,
                                            fontSize: 72,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -2,
                                            color: Colors.white,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          _isPaused
                                              ? 'Paused'
                                              : 'of ${widget.task.durationMinutes} min',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white.withValues(
                                              alpha: 0.8,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                'Just this. Nothing else right now.',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                              const Spacer(),
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: _togglePause,
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: BorderSide(
                                            color: Colors.white.withValues(
                                              alpha: 0.5,
                                            ),
                                            width: 1.5,
                                          ),
                                          minimumSize: const Size(0, 56),
                                        ),
                                        child: Text(
                                          _isPaused ? 'Resume' : 'Pause',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 2,
                                      child: FilledButton.icon(
                                        onPressed: _completeSession,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Brand.indigo,
                                        ),
                                        icon: const Icon(Icons.check_rounded),
                                        label: const Text('Done'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _resumeCountdown() {
    _endsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    NotificationService.instance.scheduleFocusEnd(
      endsAt: _endsAt!,
      taskTitle: widget.task.title,
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final endsAt = _endsAt;
    if (_isPaused || endsAt == null || !mounted) {
      return;
    }
    final remaining = endsAt.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      setState(() => _remainingSeconds = 0);
      _completeSession();
      return;
    }
    if (remaining != _remainingSeconds) {
      setState(() => _remainingSeconds = remaining);
    }
  }

  void _togglePause() {
    if (_isPaused) {
      setState(() => _isPaused = false);
      _resumeCountdown();
    } else {
      _tick();
      _timer?.cancel();
      _endsAt = null;
      NotificationService.instance.cancelFocusEnd();
      setState(() => _isPaused = true);
    }
  }

  void _completeSession() {
    if (_isFinished) {
      return;
    }
    _isFinished = true;
    _timer?.cancel();
    final finishedEarly = _remainingSeconds > 0;
    if (finishedEarly) {
      NotificationService.instance.cancelFocusEnd();
    }
    final elapsedSeconds =
        (widget.task.durationMinutes * 60) - _remainingSeconds;
    widget.appState.completeFocusSession(
      task: widget.task,
      startTime: _startedAt,
      elapsedSeconds: elapsedSeconds,
    );
    // A short "done" moment before going back to Today.
    setState(() {});
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  Future<bool> _confirmExit(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Exit focus mode?'),
                content: const Text('This session will not be saved.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Stay'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Exit'),
                  ),
                ],
              ),
        ) ??
        false;
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Offset.zero & size;
    final ring = rect.deflate(stroke / 2);
    canvas.drawArc(
      ring,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _FocusDone extends StatelessWidget {
  const _FocusDone({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder:
            (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 72,
                color: Brand.violet,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'One thing done.',
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
