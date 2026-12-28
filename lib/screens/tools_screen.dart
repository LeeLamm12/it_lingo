import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../config/const.dart';
import '../services/ocr_service.dart';
import 'paste_screen.dart';
import 'qr_scan_screen.dart';
import 'qr_share_screen.dart';

/// Tab Công cụ (B5, B6, B7): Dán đoạn văn, Quét chữ từ ảnh (OCR), Chia sẻ QR, Quét QR.
class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  bool _isRunningOcr = false;

  void _openPaste([String initialText = '']) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PasteScreen(initialText: initialText),
      ),
    );
  }

  void _openQrShare() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QrShareScreen(),
      ),
    );
  }

  void _openQrScan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QrScanScreen(),
      ),
    );
  }

  Future<void> _showOcrSourceSheet() async {
    if (_isRunningOcr) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quét chữ từ ảnh (OCR)',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Theme.of(sheetContext).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: const Text('Chụp ảnh mới'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('Chọn từ thư viện'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;
    await _runOcr(source);
  }

  Future<void> _runOcr(ImageSource source) async {
    if (_isRunningOcr) return;
    setState(() {
      _isRunningOcr = true;
    });

    final result = await recognizeTextFromImage(source);
    if (!mounted) return;

    setState(() {
      _isRunningOcr = false;
    });

    if (result.isSuccess) {
      _openPaste(result.text);
      return;
    }

    final message = result.message;
    if (message != null && message.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Công cụ')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                'Công cụ học nhanh',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Phân tích đoạn văn, quét chữ từ ảnh và chia sẻ thuật ngữ offline.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.74),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ToolCard(
                        icon: Icons.description_rounded,
                        title: 'Dán đoạn văn',
                        subtitle: 'Tô sáng thuật ngữ',
                        majorTint: AppConst.majorSecurity,
                        brightness: brightness,
                        enabled: !_isRunningOcr,
                        onTap: () => _openPaste(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: _ToolCard(
                        icon: Icons.document_scanner_rounded,
                        title: 'Quét chữ từ ảnh',
                        subtitle: 'Nhận diện văn bản',
                        majorTint: AppConst.majorProgramming,
                        brightness: brightness,
                        enabled: !_isRunningOcr,
                        onTap: _showOcrSourceSheet,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ToolCard(
                        icon: Icons.qr_code_2_rounded,
                        title: 'Chia sẻ QR',
                        subtitle: 'Tạo mã tối đa 20 từ',
                        majorTint: AppConst.majorNetwork,
                        brightness: brightness,
                        enabled: !_isRunningOcr,
                        onTap: _openQrShare,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: _ToolCard(
                        icon: Icons.qr_code_scanner_rounded,
                        title: 'Quét QR',
                        subtitle: 'Nhận bộ thuật ngữ',
                        majorTint: AppConst.majorNetwork,
                        brightness: brightness,
                        enabled: !_isRunningOcr,
                        onTap: _openQrScan,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Image.asset(
                  AppAssets.owlSearch,
                  height: 136,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
          if (_isRunningOcr)
            Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: colorScheme.scrim.withValues(alpha: 0.32),
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Đang nhận diện chữ...',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String majorTint;
  final Brightness brightness;
  final bool enabled;
  final VoidCallback onTap;

  const _ToolCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.majorTint,
    required this.brightness,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = brightness == Brightness.light;
    final bgColor = AppColors.forMajor(majorTint).withValues(
      alpha: isLight ? 0.14 : 0.22,
    );
    final fgColor = AppColors.onMajorContainer(majorTint, brightness);

    return Card(
      color: bgColor,
      elevation: isLight ? 1 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(
          color: AppColors.forMajor(majorTint).withValues(alpha: 0.28),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.forMajor(majorTint).withValues(
                    alpha: isLight ? 0.22 : 0.30,
                  ),
                  borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
                ),
                child: Icon(icon, color: fgColor, size: 26),
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: fgColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
