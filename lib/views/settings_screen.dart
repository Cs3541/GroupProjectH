import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/app_settings.dart';
import '../presenters/auth_presenter.dart';
import '../presenters/settings_presenter.dart';
import 'login_screen.dart';

final _authPresenter = AuthPresenter();

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final presenter = SettingsPresenter.instance;

    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        final s = presenter.settings;
        final theme = Theme.of(context);
        final colorLocked = s.colorblindMode.overridesPalette;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [

              const _SectionHeader('Workout logging'),
              SwitchListTile(
                secondary: const Icon(Icons.bolt),
                title: const Text('Simple logging'),
                subtitle: Text(
                  s.simpleLogging
                      ? 'Showing only the essentials during workouts.'
                      : 'Showing all fields (reps, weight, notes, and more).',
                ),
                value: s.simpleLogging,
                onChanged: presenter.setSimpleLogging,
              ),

              const _SectionHeader('Font'),
              for (final family in kFontOptions)
                ListTile(
                  title: Text(
                    family == 'Default' ? 'Default' : family,
                    style: applyFont(family, theme.textTheme).titleMedium,
                  ),
                  subtitle: Text(
                    'The quick brown fox jumps over the lazy dog',
                    style: applyFont(family, theme.textTheme).bodySmall,
                  ),
                  trailing: s.fontFamily == family
                      ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                      : const Icon(Icons.circle_outlined),
                  onTap: () => presenter.setFont(family),
                ),

              const _SectionHeader('Text size'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text('A', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: Slider(
                        value: s.textScale,
                        min: 0.8,
                        max: 1.6,
                        divisions: 8,
                        label: '${(s.textScale * 100).round()}%',
                        onChanged: presenter.setTextScale,
                      ),
                    ),
                    const Text('A', style: TextStyle(fontSize: 26)),
                  ],
                ),
              ),

              const _SectionHeader('Theme color'),
              if (colorLocked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Theme color is set by your colorblind mode below. '
                    'Switch to "Standard colors" or "High contrast" to pick your own.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Opacity(
                  opacity: colorLocked ? 0.4 : 1,
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final color in kThemeColorOptions)
                        _ColorSwatch(
                          color: color,
                          selected: s.seedColorValue == color.toARGB32(),
                          enabled: !colorLocked,
                          onTap: () => presenter.setSeedColor(color.toARGB32()),
                        ),
                    ],
                  ),
                ),
              ),

              const _SectionHeader('Colorblindness'),
              for (final mode in ColorblindMode.values)
                ListTile(
                  leading: Icon(
                    s.colorblindMode == mode
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: s.colorblindMode == mode
                        ? theme.colorScheme.primary
                        : null,
                  ),
                  title: Text(mode.label),
                  subtitle: Text(mode.description),
                  onTap: () => presenter.setColorblindMode(mode),
                ),


              const _SectionHeader('Account'),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(_authPresenter.getCurrentUserEmail() ?? 'Signed in'),
                subtitle: const Text('Signed in'),
              ),
              ListTile(
                leading: Icon(Icons.logout, color: theme.colorScheme.error),
                title: Text(
                  'Sign out',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => _confirmSignOut(context),
              ),

              const SizedBox(height: 16),
              Center(
                child: TextButton.icon(
                  onPressed: presenter.reset,
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset to defaults'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to log in again to use the app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _authPresenter.logout();

    if (!context.mounted) return;

    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Theme color',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              width: selected ? 3 : 1,
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.black26,
            ),
          ),

          child: selected
              ? const Icon(Icons.check, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}