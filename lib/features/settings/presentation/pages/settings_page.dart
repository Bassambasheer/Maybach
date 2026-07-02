import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_event.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is SettingsLoaded) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: state.settings.isDarkMode,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(ToggleDarkMode());
                  },
                ),
                SwitchListTile(
                  title: const Text('Use Mock Location'),
                  subtitle: const Text('For testing on simulator'),
                  value: state.settings.useMockLocation,
                  onChanged: (value) {
                    context.read<SettingsBloc>().add(ToggleMockLocation());
                  },
                ),
              ],
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
