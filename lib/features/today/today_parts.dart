import 'package:flutter/material.dart';

import '../../app/brand.dart';
import '../../models/planning_insight.dart';
import '../../models/task_item.dart';
import '../../state/app_state.dart';
import '../../widgets/thread_progress.dart';

typedef TaskAction = void Function(TaskItem task);

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String energyLabel(TaskEnergy energy) => switch (energy) {
  TaskEnergy.low => 'Low',
  TaskEnergy.medium => 'Medium',
  TaskEnergy.high => 'High',
};

/// Gradient header with the date, streak and the thread progress.
class TodayHeader extends StatelessWidget {
  const TodayHeader({super.key, required this.appState, this.progressKey});

  final AppState appState;
  final Key? progressKey;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final total = appState.totalTasksToday;
    final done = appState.completedTasksToday;
    final minutesLeft = appState.todayTasks
        .where((task) => !task.isCompleted)
        .fold<int>(0, (sum, task) => sum + task.durationMinutes);
    final summary =
        total == 0
            ? 'Nothing planned yet'
            : done == total
            ? 'All $total done. Day untangled.'
            : '$done of $total done · $minutesLeft min left';
    final streak = appState.streak;

    return Container(
      decoration: const BoxDecoration(
        gradient: Brand.gradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_weekdays[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (streak > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            streak == 1 ? '1 day' : '$streak days',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Today',
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 14),
              ThreadProgress(
                key: progressKey,
                progress: total == 0 ? 0 : done / total,
              ),
              const SizedBox(height: 8),
              Text(
                summary,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one thing to do now: a big card with a single Start button.
class NextStepCard extends StatefulWidget {
  const NextStepCard({
    super.key,
    required this.appState,
    required this.task,
    required this.onStart,
  });

  final AppState appState;
  final TaskItem task;
  final TaskAction onStart;

  @override
  State<NextStepCard> createState() => _NextStepCardState();
}

class _NextStepCardState extends State<NextStepCard> {
  ReminderSuggestion? _nudge;

  @override
  void initState() {
    super.initState();
    _loadNudge();
  }

  Future<void> _loadNudge() async {
    if (!widget.appState.hasSmartReminders) {
      return;
    }
    final nudge = await widget.appState.generateSmartReminderWithAi();
    if (mounted) {
      setState(() => _nudge = nudge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    // Only show the nudge when it talks about this same task.
    final candidate =
        widget.appState.hasSmartReminders
            ? (_nudge ?? widget.appState.smartReminderFallback)
            : null;
    final nudge =
        candidate != null && candidate.message.contains(task.title)
            ? candidate
            : null;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.softShadow,
      ),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Up next',
            style: TextStyle(
              color: Brand.indigo,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(task.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              _Meta(
                icon: Icons.schedule_rounded,
                label: '${task.durationMinutes} min',
              ),
              const SizedBox(width: 16),
              _Meta(
                icon: Icons.battery_5_bar_rounded,
                label: '${energyLabel(task.energy)} energy',
              ),
            ],
          ),
          if (nudge != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Brand.tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 18,
                    color: Brand.indigo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      nudge.message,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: Brand.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => widget.onStart(task),
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: const Text('Start focus'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: Brand.inkSoft),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Brand.inkSoft,
          ),
        ),
      ],
    );
  }
}

/// Shown instead of the next step when every task is done.
class AllDoneCard extends StatelessWidget {
  const AllDoneCard({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.softShadow,
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Day untangled.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Everything on today\'s list is done. Add one more thing or enjoy the break.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a task'),
          ),
        ],
      ),
    );
  }
}

class EmptyTodayCard extends StatelessWidget {
  const EmptyTodayCard({
    super.key,
    required this.onBrainDump,
    required this.onAdd,
  });

  final VoidCallback onBrainDump;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: Brand.softShadow,
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Clear head, empty list.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Dump what\'s on your mind and get a short plan back.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onBrainDump,
              child: const Text('Start a brain dump'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onAdd,
              child: const Text('Add one task'),
            ),
          ),
        ],
      ),
    );
  }
}

/// One row of the task list.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onStart,
    required this.onEdit,
  });

  final TaskItem task;
  final VoidCallback onToggle;
  final VoidCallback onStart;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: task.isFocus ? Brand.indigo : Brand.line,
          width: task.isFocus ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: onToggle,
                tooltip: done ? 'Mark as not done' : 'Mark as done',
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child:
                      done
                          ? const Icon(
                            Icons.check_circle_rounded,
                            key: ValueKey('done'),
                            color: Brand.mint,
                            size: 28,
                          )
                          : const Icon(
                            Icons.radio_button_unchecked_rounded,
                            key: ValueKey('open'),
                            color: Color(0xFFB4B8D3),
                            size: 28,
                          ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: done ? Brand.inkSoft : Brand.ink,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: Brand.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${task.durationMinutes} min · ${energyLabel(task.energy)} energy',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Brand.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (!done)
                IconButton.filledTonal(
                  onPressed: onStart,
                  tooltip: 'Start focus',
                  style: IconButton.styleFrom(
                    backgroundColor: Brand.tint,
                    foregroundColor: Brand.indigo,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: Brand.indigo),
                const SizedBox(width: 6),
              ],
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// Brain dump / Overwhelmed / Emergency as one compact row of tiles.
class TodayTools extends StatelessWidget {
  const TodayTools({
    super.key,
    required this.locked,
    required this.onBrainDump,
    required this.onOverwhelmed,
    required this.onEmergency,
    this.brainDumpKey,
    this.overwhelmedKey,
  });

  final bool locked;
  final VoidCallback onBrainDump;
  final VoidCallback onOverwhelmed;
  final VoidCallback onEmergency;
  final Key? brainDumpKey;
  final Key? overwhelmedKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ToolTile(
            key: brainDumpKey,
            icon: Icons.edit_note_rounded,
            label: 'Brain dump',
            onTap: onBrainDump,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ToolTile(
            key: overwhelmedKey,
            icon: Icons.spa_rounded,
            label: 'Overwhelmed',
            locked: locked,
            onTap: onOverwhelmed,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ToolTile(
            icon: Icons.bolt_rounded,
            label: 'Emergency',
            locked: locked,
            onTap: onEmergency,
          ),
        ),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.locked = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Brand.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Brand.tint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Brand.indigo, size: 24),
                  ),
                  if (locked)
                    const Positioned(
                      right: -4,
                      top: -4,
                      child: CircleAvatar(
                        radius: 9,
                        backgroundColor: Brand.ink,
                        child: Icon(
                          Icons.lock_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Brand.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// AI daily plan: the top tasks first, the rest folded away.
class FocusPlanSection extends StatefulWidget {
  const FocusPlanSection({
    super.key,
    required this.appState,
    required this.taskBuilder,
    this.markerKey,
  });

  final AppState appState;
  final Widget Function(TaskItem task, int index) taskBuilder;
  final Key? markerKey;

  @override
  State<FocusPlanSection> createState() => _FocusPlanSectionState();
}

class _FocusPlanSectionState extends State<FocusPlanSection> {
  DailyPlanRecommendation? _plan;
  bool _showRest = false;
  String _planInputs = '';

  // Ask the AI again only when the tasks or the energy actually changed.
  String get _currentInputs {
    final state = widget.appState;
    return '${state.currentEnergy.name}|${state.todayTasks.map((t) => '${t.id}${t.isCompleted}').join(',')}';
  }

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  @override
  void didUpdateWidget(covariant FocusPlanSection old) {
    super.didUpdateWidget(old);
    if (_currentInputs != _planInputs) {
      _loadPlan();
    }
  }

  Future<void> _loadPlan() async {
    _planInputs = _currentInputs;
    final plan = await widget.appState.generateDailyPlanWithAi();
    if (mounted) {
      setState(() => _plan = plan);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallback = widget.appState.generateDailyPlanFallback();
    final plan = _plan ?? fallback;
    // Drop tasks completed or deleted since the plan was made.
    final open = {
      for (final task in widget.appState.todayTasks)
        if (!task.isCompleted) task.id: task,
    };
    var focus =
        plan.tasks.map((task) => open[task.id]).whereType<TaskItem>().toList();
    if (focus.isEmpty) {
      focus = fallback.tasks;
    }
    final focusIds = focus.map((task) => task.id).toSet();
    final rest =
        widget.appState.todayTasks
            .where((task) => !focusIds.contains(task.id))
            .toList();

    var index = 0;
    return Column(
      key: widget.markerKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'Focus for today',
          subtitle: plan.why,
          icon: Icons.auto_awesome_rounded,
        ),
        for (final task in focus)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: widget.taskBuilder(task, index++),
          ),
        if (rest.isNotEmpty) ...[
          TextButton.icon(
            onPressed: () => setState(() => _showRest = !_showRest),
            icon: Icon(
              _showRest
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
            ),
            label: Text(
              _showRest ? 'Hide the rest' : 'Everything else (${rest.length})',
            ),
          ),
          if (_showRest)
            for (final task in rest)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: widget.taskBuilder(task, index++),
              ),
        ],
      ],
    );
  }
}

class EnergyCard extends StatelessWidget {
  const EnergyCard({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final matched = appState.energyMatchedTasks.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Brand.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How\'s your energy?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Brand.mist,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                for (final energy in TaskEnergy.values)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => appState.setCurrentEnergy(energy),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              appState.currentEnergy == energy
                                  ? Brand.indigo
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          energyLabel(energy),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color:
                                appState.currentEnergy == energy
                                    ? Colors.white
                                    : Brand.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (matched.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Fits your energy right now',
              style: TextStyle(fontSize: 13, color: Brand.inkSoft),
            ),
            const SizedBox(height: 6),
            for (final task in matched)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Brand.mint,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Brand.ink,
                        ),
                      ),
                    ),
                    Text(
                      '${task.durationMinutes} min',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Brand.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class PlanTomorrowCard extends StatefulWidget {
  const PlanTomorrowCard({super.key, required this.appState});

  final AppState appState;

  @override
  State<PlanTomorrowCard> createState() => _PlanTomorrowCardState();
}

class _PlanTomorrowCardState extends State<PlanTomorrowCard> {
  bool _isApplying = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Brand.line),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Brand.tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.event_repeat_rounded, color: Brand.indigo),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Not today?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Move what\'s left to tomorrow, sorted for you.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _isApplying ? null : _apply,
            child: Text(_isApplying ? 'Moving…' : 'Move'),
          ),
        ],
      ),
    );
  }

  Future<void> _apply() async {
    setState(() => _isApplying = true);
    final plan = await widget.appState.applyAutoRescheduler();
    if (!mounted) {
      return;
    }
    setState(() => _isApplying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${plan.tomorrow.length} tasks moved to tomorrow, in priority order.',
        ),
      ),
    );
  }
}

/// One calm upsell for free users, instead of a stack of locked cards.
class PremiumBanner extends StatelessWidget {
  const PremiumBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            gradient: Brand.gradient,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let AI pick your next step',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daily focus plan, smart nudges and energy matching.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
