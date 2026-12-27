import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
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

    final majorColor = AppColors.forMajor(currentTerm.major);
    final majorLabel =
        AppConst.majorLabels[currentTerm.major] ?? currentTerm.major;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTerm.term),
        actions: [
          IconButton(
            tooltip: currentTerm.isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
            icon: Icon(
              currentTerm.isFavorite ? Icons.favorite : Icons.favorite_border,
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
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, currentTerm),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            currentTerm.term,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(
                majorLabel,
                style: TextStyle(
                  color: majorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: majorColor.withValues(alpha: 0.12),
              side: BorderSide.none,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _SectionCard(
            title: 'Định nghĩa',
            child: Text(
              currentTerm.definition,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (currentTerm.example.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Ví dụ',
              child: Text(
                currentTerm.example,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
          if (currentTerm.aliases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Tên gọi khác',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: currentTerm.aliases
                    .map((alias) => Chip(label: Text(alias)))
                    .toList(),
              ),
            ),
          ],
          if (relatedNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Thuật ngữ liên quan',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: relatedNames
                    .map((name) => Chip(label: Text(name)))
                    .toList(),
              ),
            ),
          ],
          if (currentTerm.sourceUrl.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Nguồn tham khảo',
              child: SelectableText(
                currentTerm.sourceUrl,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}
