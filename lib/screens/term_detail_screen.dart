import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import 'graph_screen.dart';
import 'term_form_screen.dart';

/// Màn hình chi tiết thuật ngữ (F3, F4, F6).
class TermDetailScreen extends StatelessWidget {
  final Term term;

  const TermDetailScreen({
    super.key,
    required this.term,
  });

  Future<void> _confirmDelete(BuildContext context, Term currentTerm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa thuật ngữ'),
        content: Text('Bạn có chắc muốn xóa "${currentTerm.term}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = context.read<TermProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await provider.remove(currentTerm);
      messenger.showSnackBar(
        SnackBar(content: Text('Đã xóa "${currentTerm.term}"')),
      );
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Không xóa được: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allTerms = context.watch<TermProvider>().terms;
    // Đọc bản mới nhất theo id để tự cập nhật ngay sau khi sửa.
    final currentTerm =
        allTerms.where((item) => item.id == term.id).firstOrNull ?? term;
    final termNameById = <String, String>{
      for (final item in allTerms) item.id: item.term,
    };

    // Tra tên thuật ngữ liên quan từ TermProvider; bỏ qua id không tồn tại.
    final relatedNames = <String>[];
    for (final id in currentTerm.related) {
      final name = termNameById[id];
      if (name != null) {
        relatedNames.add(name);
      }
    }

    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final majorContainer =
        AppColors.majorContainer(currentTerm.major, brightness);
    final onMajorContainer =
        AppColors.onMajorContainer(currentTerm.major, brightness);
    final majorLabel =
        AppConst.majorLabels[currentTerm.major] ?? currentTerm.major;
    final majorIcon = AppConst.iconForMajor(currentTerm.major);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTerm.term),
        actions: [
          IconButton(
            tooltip: currentTerm.isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
            icon: Icon(
              currentTerm.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: currentTerm.isFavorite ? AppColors.favorite : null,
            ),
            onPressed: () {
              context.read<TermProvider>().update(
                    currentTerm.copyWith(isFavorite: !currentTerm.isFavorite),
                  );
            },
          ),
          IconButton(
            tooltip: 'Sửa',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TermFormScreen(term: currentTerm),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Xóa',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, currentTerm),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: majorContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      majorIcon,
                      color: onMajorContainer,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    currentTerm.term,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: majorContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(majorIcon, size: 16, color: onMajorContainer),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            majorLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: onMajorContainer,
                              fontWeight: FontWeight.w700,
                            ),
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
          _SectionCard(
            icon: Icons.menu_book_rounded,
            title: 'Định nghĩa',
            child: Text(
              currentTerm.definition,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          if (currentTerm.example.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              icon: Icons.lightbulb_outline_rounded,
              title: 'Ví dụ',
              child: Text(
                currentTerm.example,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
          if (currentTerm.aliases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              icon: Icons.label_outline_rounded,
              title: 'Tên gọi khác',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: currentTerm.aliases
                    .map(
                      (alias) => Chip(
                        label: Text(alias),
                        backgroundColor:
                            colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          if (relatedNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              icon: Icons.link_rounded,
              title: 'Thuật ngữ liên quan',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: relatedNames
                    .map(
                      (name) => Chip(
                        label: Text(
                          name,
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: colorScheme.primaryContainer,
                        side: BorderSide.none,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Tooltip(
            message: 'Mở bản đồ các thuật ngữ liên quan',
            child: OutlinedButton.icon(
              icon: const Icon(Icons.account_tree_outlined),
              label: const Text('Xem bản đồ thuật ngữ'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GraphScreen(termId: currentTerm.id),
                  ),
                );
              },
            ),
          ),
          if (currentTerm.sourceUrl.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              icon: Icons.public_rounded,
              title: 'Nguồn tham khảo',
              child: SelectableText(
                currentTerm.sourceUrl,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            color: colorScheme.primaryContainer.withValues(alpha: 0.65),
            child: Row(
              children: [
                Icon(icon, size: 18, color: colorScheme.onPrimaryContainer),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: child,
          ),
        ],
      ),
    );
  }
}
