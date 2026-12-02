import 'package:flutter/material.dart';

import '../../app/brand.dart';

import '../../state/app_state.dart';
import '../../services/tutorial_service.dart';
import '../premium/premium_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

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
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 24),
                _Group(
                  title: 'Reminders',
                  rows: [
                    _Row(
                      icon: Icons.notifications_none_rounded,
                      title: 'Daily reminder',
                      value:
                          appState.notificationsEnabled
                              ? _formatTime(context, appState.notificationTime)
                              : 'Off',
                      onTap: () => _editNotifications(context),
                    ),
                  ],
                ),
                _Group(
                  title: 'Subscription',
                  rows: [
                    _Row(
                      icon: Icons.auto_awesome_rounded,
                      title: 'Tidyhead Premium',
                      value: appState.hasPremium ? 'Active' : 'Try it free',
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => PremiumScreen(appState: appState),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                _Group(
                  title: 'Your data',
                  rows: [
                    _Row(
                      icon: Icons.cloud_done_outlined,
                      title: 'Private backup',
                      subtitle: appState.syncErrorMessage,
                      value:
                          appState.isAnonymousAuthenticated &&
                                  appState.syncErrorMessage == null
                              ? 'On'
                              : 'Off',
                    ),
                  ],
                ),
                _Group(
                  title: 'Help',
                  rows: [
                    _Row(
                      icon: Icons.replay_rounded,
                      title: 'Replay the intro',
                      onTap: appState.resetOnboarding,
                    ),
                    _Row(
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'Show tips again',
                      onTap: () async {
                        await TutorialService.resetAllTutorials();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Tips will show again.'),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTime(BuildContext context, String hhmm) {
    final parts = hhmm.split(':');
    final time = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30,
    );
    return time.format(context);
  }

  Future<void> _editNotifications(BuildContext context) async {
    final parts = appState.notificationTime.split(':');
    var enabled = appState.notificationsEnabled;
    var time = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 8,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30,
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Daily reminder'),
                      subtitle: const Text('A gentle nudge to plan your day.'),
                      value: enabled,
                      onChanged:
                          (value) => setSheetState(() => enabled = value),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      enabled: enabled,
                      title: const Text('Time'),
                      trailing: Text(time.format(sheetContext)),
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: sheetContext,
                          initialTime: time,
                        );
                        if (picked != null) {
                          setSheetState(() => time = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (saved != true) {
      return;
    }
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    await appState.updateNotifications(
      mode: enabled ? 'Gentle' : 'Off',
      time: '$hh:$mm',
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Brand.inkSoft,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Brand.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 62),
                  rows[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Brand.tint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: Brand.indigo),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Brand.ink,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                ],
              ),
            ),
            if (value != null)
              Text(
                value!,
                style: const TextStyle(fontSize: 15, color: Brand.inkSoft),
              ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFFB4B8D3)),
            ],
          ],
        ),
      ),
    );
  }
}
