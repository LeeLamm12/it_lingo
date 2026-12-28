import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/qr_service.dart';

/// Màn hình chọn tối đa 20 thuật ngữ hệ thống và tạo mã QR để chia sẻ (B7).
/// Tái sử dụng [isUserTermId] và [encodeTermsForQr] từ `qr_service.dart`.
class QrShareScreen extends StatefulWidget {
  const QrShareScreen({super.key});

  @override
  State<QrShareScreen> createState() => _QrShareScreenState();
}

class _QrShareScreenState extends State<QrShareScreen> {
  final Set<String> _selectedIds = {};
  String? _qrPayload;
  String? _errorMessage;

  void _toggleTerm(Term term, bool? checked) {
    if (isUserTermId(term.id)) return;

    setState(() {
      _errorMessage = null;
      if (checked == true) {
        if (_selectedIds.length < maxQrTerms) {
          _selectedIds.add(term.id);
        }
      } else {
        _selectedIds.remove(term.id);
      }
      _qrPayload = null;
    });
  }

  void _generateQr(List<Term> allTerms) {
    final selectedTerms =
        allTerms.where((t) => _selectedIds.contains(t.id)).toList();

    try {
      final payload = encodeTermsForQr(selectedTerms);
      setState(() {
        _qrPayload = payload;
        _errorMessage = null;
      });
    } on FormatException catch (e) {
      setState(() {
        _qrPayload = null;
        _errorMessage = e.message;
      });
    }
  }

  void _backToSelection() {
    setState(() {
      _qrPayload = null;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allTerms = context.watch<TermProvider>().terms;

    if (_qrPayload != null) {
      return _buildQrView(context, _qrPayload!);
    }

    return _buildSelectionView(context, allTerms);
  }

  Widget _buildQrView(BuildContext context, String payload) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final qrSize = (screenWidth - AppSpacing.lg * 4).clamp(180.0, 260.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Mã QR chia sẻ')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Text(
                    'Đưa mã này cho máy khác quét',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Đã đóng gói ${_selectedIds.length} thuật ngữ hệ thống.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.74),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Luôn nền trắng + viền trắng (quiet zone) để quét rõ kể cả chế độ tối.
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      border: Border.all(
                        color: AppColors.borderLight,
                        width: 1.5,
                      ),
                    ),
                    child: QrImageView(
                      data: payload,
                      size: qrSize,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            onPressed: _backToSelection,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Chọn lại thuật ngữ'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionView(BuildContext context, List<Term> allTerms) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final hasUserTerms = allTerms.any((t) => isUserTermId(t.id));
    final reachedLimit = _selectedIds.length >= maxQrTerms;

    // Loại bỏ id đã bị xóa khỏi lựa chọn nếu danh sách thay đổi.
    final existingIds = allTerms.map((t) => t.id).toSet();
    _selectedIds.removeWhere((id) => !existingIds.contains(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Chia sẻ QR')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Đã chọn ${_selectedIds.length}/$maxQrTerms thuật ngữ',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        if (_selectedIds.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectedIds.clear();
                                _errorMessage = null;
                              });
                            },
                            child: const Text('Bỏ chọn'),
                          ),
                      ],
                    ),
                    if (hasUserTerms) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Thuật ngữ tự thêm không thể chọn vì mã ID tạo riêng trên '
                        'từng máy, có thể trùng khi quét sang máy khác.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    if (_errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: allTerms.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'Chưa có thuật ngữ để chia sẻ',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    itemCount: allTerms.length,
                    itemBuilder: (context, index) {
                      final term = allTerms[index];
                      final isUserTerm = isUserTermId(term.id);
                      final isSelected = _selectedIds.contains(term.id);
                      final canToggle =
                          !isUserTerm && (isSelected || !reachedLimit);
                      final majorFg =
                          AppColors.onMajorContainer(term.major, brightness);
                      final majorLabel =
                          AppConst.majorLabels[term.major] ?? term.major;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 4,
                        ),
                        child: CheckboxListTile(
                          value: isSelected,
                          onChanged: canToggle
                              ? (checked) => _toggleTerm(term, checked)
                              : null,
                          secondary: Icon(
                            AppConst.iconForMajor(term.major),
                            color: isUserTerm
                                ? colorScheme.onSurface.withValues(alpha: 0.35)
                                : majorFg,
                          ),
                          title: Text(
                            term.term,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isUserTerm
                                  ? colorScheme.onSurface
                                      .withValues(alpha: 0.45)
                                  : colorScheme.onSurface,
                            ),
                          ),
                          subtitle: Text(
                            isUserTerm
                                ? 'Thuật ngữ tự thêm • Không chia sẻ qua QR '
                                    '(tránh trùng ID giữa hai máy)'
                                : majorLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isUserTerm
                                  ? colorScheme.onSurface
                                      .withValues(alpha: 0.55)
                                  : majorFg,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _selectedIds.isEmpty
                      ? null
                      : () => _generateQr(allTerms),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: const Text('Tạo mã QR'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
