import 'package:dvld/core/theming/theme_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class CustomPopupMenuButton extends StatelessWidget {
  const CustomPopupMenuButton({super.key, required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'Change Theme') {
          context.read<ThemeCubit>().toggleTheme();
        }
      },
      itemBuilder: (context) {
        return [
          PopupMenuItem<String>(
            value: 'settings',
            child: Row(
              children: [
                Icon(
                  Icons.settings,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 8),
                Text('Settings'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'notifications',
            child: Row(
              children: [
                Icon(
                  Icons.notifications,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 8),
                Text('Notifications'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'profile',
            child: Row(
              children: [
                Icon(
                  Icons.person_pin_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 8),
                Text('Profile'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'logout',
            child: Row(
              children: [
                Icon(
                  Icons.logout,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 8),
                Text('Logout'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'Change Theme',
            child: Row(
              children: [
                Icon(
                  Icons.color_lens_outlined,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 8),
                Text('Dark'),
                SizedBox(width: 8),
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeMode) {
                    return Switch(
                      value: themeMode == ThemeMode.light,
                      onChanged: (isLight) {
                        context.read<ThemeCubit>().setThemeMode(
                          isLight ? ThemeMode.light : ThemeMode.dark,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(width: 8),
                const Text('Light'),
              ],
            ),
          ),
        ];
      },
    );
  }
}
