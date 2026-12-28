import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/settings_provider.dart';

/// Màn hình cài đặt: đổi chuyên ngành ưu tiên (F1), chế độ sáng/tối và cỡ chữ (F7).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _updateSetting(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lưu được cài đặt: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chuyên ngành ưu tiên',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trang chủ sẽ mặc định lọc theo ngành này.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...AppConst.majors.map((major) {
                    final selected = settings.selectedMajor == major;
                    final color = AppColors.forMajor(major);
                    final label = AppConst.majorLabels[major] ?? major;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selected ? color : null,
                      ),
                      title: Text(label),
                      onTap: () {
                        if (selected) return;
                        _updateSetting(
                          () => context.read<SettingsProvider>().setMajor(major),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giao diện',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _themeChip(
                        settings: settings,
                        mode: ThemeMode.system,
                        label: 'Theo hệ thống',
                        icon: Icons.brightness_auto,
                      ),
                      _themeChip(
                        settings: settings,
                        mode: ThemeMode.light,
                        label: 'Sáng',
                        icon: Icons.light_mode,
                      ),
                      _themeChip(
                        settings: settings,
                        mode: ThemeMode.dark,
                        label: 'Tối',
                        icon: Icons.dark_mode,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cỡ chữ',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: SettingsProvider.fontScalePresets.map((scale) {
                      final label =
                          SettingsProvider.fontScaleLabels[scale] ?? '$scale';
                      final selected = settings.fontScale == scale;
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) {
                          if (selected) return;
                          _updateSetting(
                            () => context
                                .read<SettingsProvider>()
                                .setFontScale(scale),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Xem trước: Phishing là hình thức lừa đảo trực tuyến '
                    'nhằm đánh cắp thông tin nhạy cảm.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeChip({
    required SettingsProvider settings,
    required ThemeMode mode,
    required String label,
    required IconData icon,
  }) {
    final selected = settings.themeMode == mode;
    return ChoiceChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        if (selected) return;
        _updateSetting(
          () => context.read<SettingsProvider>().setThemeMode(mode),
        );
      },
    );
  }
}
