import 'package:flutter/material.dart';

import '../../presenters/settings_presenter.dart';

/// Quick Simple/Detailed switch. Drop it into the active workout or log
/// workout screens (e.g. in the AppBar actions or at the top of the body).
class LoggingModeToggle extends StatelessWidget {
  const LoggingModeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final presenter = SettingsPresenter.instance;

    return ListenableBuilder(
      listenable: presenter,
      builder: (context, _) {
        return SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: true,
              icon: Icon(Icons.bolt),
              label: Text('Simple'),
            ),
            ButtonSegment(
              value: false,
              icon: Icon(Icons.tune),
              label: Text('Detailed'),
            ),
          ],
          selected: {presenter.isSimpleLogging},
          onSelectionChanged: (v) => presenter.setSimpleLogging(v.first),
        );
      },
    );
  }
}