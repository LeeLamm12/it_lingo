import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/settings_provider.dart';

/// Màn hình chọn chuyên ngành lần đầu (F1).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? _selectedMajor;
  bool _isSaving = false;

  static const Map<String, String> _majorDescriptions = {
    AppConst.majorSecurity: 'Tấn công, phòng thủ, mật mã và lỗ hổng bảo mật',
    AppConst.majorProgramming: 'Thuật toán, cấu trúc dữ liệu và kỹ thuật lập trình',
    AppConst.majorNetwork: 'Giao thức mạng, định tuyến và truyền thông',
  };

  Future<void> _confirmSelection() async {
    final major = _selectedMajor;
    if (major == null || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await context.read<SettingsProvider>().setMajor(major);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không lưu được chuyên ngành: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isLight = brightness == Brightness.light;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                children: [
                  Center(
                    child: Image.asset(
                      AppAssets.owlHello,
                      height: 148,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppConst.appName,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Chọn chuyên ngành bạn muốn ưu tiên học trước. '
                    'Bạn vẫn có thể xem thuật ngữ của các ngành khác.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.78),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...AppConst.majors.map((major) {
                    final isSelected = _selectedMajor == major;
                    final baseColor = AppColors.forMajor(major);
                    final cardBg = baseColor.withValues(
                      alpha: isSelected
                          ? (isLight ? 0.22 : 0.30)
                          : (isLight ? 0.12 : 0.18),
                    );
                    final iconBg = baseColor.withValues(
                      alpha: isLight ? 0.22 : 0.30,
                    );
                    final foregroundColor =
                        AppColors.onMajorContainer(major, brightness);
                    final label = AppConst.majorLabels[major] ?? major;
                    final description = _majorDescriptions[major] ?? '';

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      color: cardBg,
                      elevation: isLight ? (isSelected ? 2 : 1) : 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        side: BorderSide(
                          color: isSelected
                              ? foregroundColor
                              : baseColor.withValues(alpha: 0.28),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _isSaving
                            ? null
                            : () {
                                setState(() {
                                  _selectedMajor = major;
                                });
                              },
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.iconBoxRadius,
                                  ),
                                ),
                                child: Icon(
                                  AppConst.iconForMajor(major),
                                  color: foregroundColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      label,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: foregroundColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      description,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurface
                                            .withValues(alpha: 0.80),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.chevron_right_rounded,
                                color: foregroundColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isLight ? AppColors.primary : colorScheme.primary,
                    foregroundColor:
                        isLight ? Colors.white : colorScheme.onPrimary,
                  ),
                  onPressed: (_selectedMajor == null || _isSaving)
                      ? null
                      : _confirmSelection,
                  child: _isSaving
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color:
                                isLight ? Colors.white : colorScheme.onPrimary,
                          ),
                        )
                      : const Text('Bắt đầu'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
