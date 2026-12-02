import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'presenters/routine_presenter.dart';
import 'presenters/workout_presenter.dart';
import 'presenters/step_presenter.dart';
import 'widgets/weekly_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final workouts = WorkoutPresenter.instance;
  final routines = RoutinePresenter();
  final steps = StepPresenter.instance;

  @override
  void initState() {
    super.initState();
    steps.startTracking();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    final timeOfDay = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName;
    final email = user?.email;

    String? name;
    if (displayName != null && displayName.trim().isNotEmpty) {
      name = displayName.trim();
    } else if (email != null && email.contains('@')) {
      name = email.split('@').first;
    }

    return name == null ? '$timeOfDay!' : '$timeOfDay, $name!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Get Fit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: appColor,
      ),

      body: ListenableBuilder(
        listenable: Listenable.merge([
          workouts,
          steps,
          RoutinePresenter.changes,
        ]),
        builder: (context, _) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                    Text(
                      _greeting(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      _StatCard(
                        label: 'This week',
                        value: '${workouts.workoutsThisWeek}',
                      ),
                      _StatCard(
                        label: 'Total workouts',
                        value: '${workouts.workouts.length}',
                      ),
                      _StatCard(
                        label: 'Routines',
                        value: '${routines.getAllRoutines().length}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  WeeklyCalendar(workouts: workouts),

                  const SizedBox(height: 20),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.directions_walk, size: 28),
                              SizedBox(width: 8),
                              Text(
                                'Step Count',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Text(
                            '${steps.steps}',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Text(
                            'Steps',
                            style: TextStyle(fontSize: 14),
                          ),

                          if (steps.errorMessage != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              steps.errorMessage!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: () => widget.onNavigate(1),
                    icon: const Icon(Icons.fitness_center),
                    label: const Text('Log Workout'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: () => widget.onNavigate(2),
                    icon: const Icon(Icons.list_alt),
                    label: const Text('Routines'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: () => widget.onNavigate(3),
                    icon: const Icon(Icons.show_chart),
                    label: const Text('View Progress'),
                  ),
                ],
              );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
