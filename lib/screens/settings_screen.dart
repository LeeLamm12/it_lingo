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
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final selectedScaleLabel =
        SettingsProvider.fontScaleLabels[settings.fontScale] ?? 'Vừa';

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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trang chủ sẽ mặc định lọc theo ngành này.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...AppConst.majors.map((major) {
                    final selected = settings.selectedMajor == major;
                    final containerColor =
                        AppColors.majorContainer(major, brightness);
                    final foregroundColor =
                        AppColors.onMajorContainer(major, brightness);
                    final label = AppConst.majorLabels[major] ?? major;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Material(
                        color: selected
                            ? containerColor.withValues(
                                alpha:
                                    brightness == Brightness.dark ? 0.30 : 0.20,
                              )
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.iconBoxRadius),
                          side: BorderSide(
                            color: selected
                                ? foregroundColor
                                : colorScheme.outlineVariant,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            if (selected) return;
                            _updateSetting(
                              () => context
                                  .read<SettingsProvider>()
                                  .setMajor(major),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: containerColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    AppConst.iconForMajor(major),
                                    color: foregroundColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? foregroundColor
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: selected
                                      ? foregroundColor
                                      : colorScheme.onSurface
                                          .withValues(alpha: 0.45),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _themeTile(
                            context: context,
                            settings: settings,
                            mode: ThemeMode.light,
                            label: 'Sáng',
                            icon: Icons.light_mode_rounded,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _themeTile(
                            context: context,
                            settings: settings,
                            mode: ThemeMode.system,
                            label: 'Hệ thống',
                            icon: Icons.brightness_auto_rounded,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _themeTile(
                            context: context,
                            settings: settings,
                            mode: ThemeMode.dark,
                            label: 'Tối',
                            icon: Icons.dark_mode_rounded,
                          ),
                        ),
                      ],
                    ),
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
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      for (var i = 0;
                          i < SettingsProvider.fontScalePresets.length;
                          i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _fontSizeTile(
                            context: context,
                            settings: settings,
                            scale: SettingsProvider.fontScalePresets[i],
                            displaySize: 14.0 + i * 4.0,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          colorScheme.primaryContainer.withValues(alpha: 0.65),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.iconBoxRadius),
                    ),
                    child: Text(
                      'Xem trước ($selectedScaleLabel): Phishing là hình thức '
                      'lừa đảo trực tuyến nhằm đánh cắp thông tin nhạy cảm.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _themeTile({
    required BuildContext context,
    required SettingsProvider settings,
    required ThemeMode mode,
    required String label,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = settings.themeMode == mode;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Giao diện $label',
      child: Material(
        color: selected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
          side: BorderSide(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
            width: selected ? 1.8 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (selected) return;
            _updateSetting(
              () => context.read<SettingsProvider>().setThemeMode(mode),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 14,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurface.withValues(alpha: 0.72),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fontSizeTile({
    required BuildContext context,
    required SettingsProvider settings,
    required double scale,
    required double displaySize,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = settings.fontScale == scale;
    final label = SettingsProvider.fontScaleLabels[scale] ?? '$scale';

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Cỡ chữ $label',
        child: Material(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
            side: BorderSide(
              color:
                  selected ? colorScheme.primary : colorScheme.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (selected) return;
              _updateSetting(
                () => context.read<SettingsProvider>().setFontScale(scale),
              );
            },
            child: SizedBox(
              height: 54,
              child: Center(
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    'A',
                    style: TextStyle(
                      fontFamily: AppConst.fontFamily,
                      fontSize: displaySize,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
