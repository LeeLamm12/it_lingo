import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';

/// Màn hình chi tiết thuật ngữ (F3).
/// Mốc 31/12 chỉ hiển thị thông tin; chưa làm yêu thích, sửa, xóa, loa, mở link.
class TermDetailScreen extends StatelessWidget {
  final Term term;

  const TermDetailScreen({
    super.key,
    required this.term,
  });

  @override
  Widget build(BuildContext context) {
    final allTerms = context.watch<TermProvider>().terms;
    final termNameById = <String, String>{
      for (final item in allTerms) item.id: item.term,
    };

    // Tra tên thuật ngữ liên quan từ TermProvider; bỏ qua id không tồn tại.
    final relatedNames = <String>[];
    for (final id in term.related) {
      final name = termNameById[id];
      if (name != null) {
        relatedNames.add(name);
      }
    }

    final majorColor = AppColors.forMajor(term.major);
    final majorLabel = AppConst.majorLabels[term.major] ?? term.major;

    return Scaffold(
      appBar: AppBar(title: Text(term.term)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            term.term,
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
              term.definition,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (term.example.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Ví dụ',
              child: Text(
                term.example,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
          if (term.aliases.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Tên gọi khác',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: term.aliases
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
          if (term.sourceUrl.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            _SectionCard(
              title: 'Nguồn tham khảo',
              child: SelectableText(
                term.sourceUrl,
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
