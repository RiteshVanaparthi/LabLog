import 'package:flutter/material.dart';

import '../experiments/viewmodels/experiment_view_model.dart';
import '../experiments/screens/experiment_list_screen.dart';
import '../experiments/screens/experiment_form_screen.dart';
import '../settings/settings_screen.dart';
import '../../shared/widgets/experiment_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.vm});
  final ExperimentViewModel vm;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/brand/lablog-mark.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('LabLog', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings and export',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen(vm: vm)),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              'YOUR ENGINEERING NOTEBOOK',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                letterSpacing: 1.3,
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Good work starts\nwith a clear record.',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700, height: 1.1),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ExperimentFormScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('New experiment'),
              ),
            ),
            const SizedBox(height: 18),
            if (vm.loading) const LinearProgressIndicator(),
            if (vm.error.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(vm.error),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: _CountCard(
                    label: 'Total',
                    value: vm.items.length,
                    icon: Icons.science_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CountCard(
                    label: 'Ongoing',
                    value: vm.ongoingCount,
                    icon: Icons.timelapse,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CountCard(
                    label: 'Done',
                    value: vm.completedCount,
                    icon: Icons.check_circle_outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recently updated',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExperimentListScreen(vm: vm),
                    ),
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
            if (vm.items.isEmpty && !vm.loading)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: 38,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 10),
                      const Text('Your notebook is ready'),
                      const Text(
                        'Create your first experiment to get started.',
                      ),
                    ],
                  ),
                ),
              ),
            ...vm.items
                .take(4)
                .map((e) => ExperimentTile(experiment: e, onChanged: vm.load)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_list_outlined),
            label: 'Experiments',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
        onDestinationSelected: (i) {
          if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ExperimentListScreen(vm: vm)),
            );
          }
          if (i == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen(vm: vm)),
            );
          }
        },
      ),
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final int value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    ),
  );
}
