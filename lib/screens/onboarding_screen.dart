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

  IconData _iconForMajor(String major) {
    switch (major) {
      case AppConst.majorSecurity:
        return Icons.security;
      case AppConst.majorProgramming:
        return Icons.code;
      case AppConst.majorNetwork:
        return Icons.hub;
      default:
        return Icons.school;
    }
  }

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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.md),
              Text(
                'Chào mừng đến với ${AppConst.appName}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Chọn chuyên ngành bạn muốn ưu tiên học trước. '
                'Bạn vẫn có thể xem thuật ngữ của các ngành khác.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: ListView(
                  children: AppConst.majors.map((major) {
                    final isSelected = _selectedMajor == major;
                    final color = AppColors.forMajor(major);
                    final label = AppConst.majorLabels[major] ?? major;
                    final description = _majorDescriptions[major] ?? '';

                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                        side: BorderSide(
                          color: isSelected ? color : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(AppSpacing.md),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.15),
                          foregroundColor: color,
                          child: Icon(_iconForMajor(major)),
                        ),
                        title: Text(
                          label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(description),
                        ),
                        trailing: Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: isSelected ? color : null,
                        ),
                        onTap: _isSaving
                            ? null
                            : () {
                                setState(() {
                                  _selectedMajor = major;
                                });
                              },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: (_selectedMajor == null || _isSaving)
                    ? null
                    : _confirmSelection,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Bắt đầu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
