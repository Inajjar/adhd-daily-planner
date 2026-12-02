import 'package:flutter/material.dart';

import '../../app/brand.dart';
import '../../state/app_state.dart';
import '../premium/premium_screen.dart';
import '../today/today_parts.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Text('Stats', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  'Small wins add up. Here they are.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Brand.inkSoft),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        value: '${appState.completedTasksToday}',
                        label: 'done today',
                        highlighted: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatTile(
                        value: '${appState.streak}',
                        label: 'day streak',
                        icon: Icons.local_fire_department_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StatTile(
                  value: '${appState.completedTasksThisWeek}',
                  label: 'tasks done in the last 7 days',
                ),
                const SizedBox(height: 28),
                const SectionTitle(title: 'Focus time'),
                if (appState.hasPremium) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          value: '${appState.focusMinutesToday}',
                          label: 'min today',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          value: '${appState.focusMinutesThisWeek}',
                          label: 'min this week',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatTile(
                    value: '${appState.productivityScore}',
                    label: 'today\'s momentum score, out of 100',
                  ),
                ] else
                  PremiumBanner(
                    onTap:
                        () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => PremiumScreen(appState: appState),
                          ),
                        ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    this.icon,
    this.highlighted = false,
  });

  final String value;
  final String label;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : Brand.ink;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: highlighted ? null : Colors.white,
        gradient: highlighted ? Brand.gradient : null,
        borderRadius: BorderRadius.circular(24),
        border: highlighted ? null : Border.all(color: Brand.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: Brand.display,
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                  height: 1,
                  color: fg,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 6),
                Icon(icon, color: const Color(0xFFFF8A3D), size: 28),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color:
                  highlighted
                      ? Colors.white.withValues(alpha: 0.85)
                      : Brand.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
