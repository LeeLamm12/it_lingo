import 'package:material_ui/material_ui.dart';

import '../config/const.dart';
import '../models/term.dart';

/// Mục hiển thị một thuật ngữ trong danh sách, nhận dữ liệu và callback qua constructor.
class TermTile extends StatelessWidget {
  final Term term;
  final VoidCallback onTap;

  const TermTile({
    super.key,
    required this.term,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final majorColor = AppColors.forMajor(term.major);
    final majorLabel = AppConst.majorLabels[term.major] ?? term.major;
    final initial = term.term.isNotEmpty ? term.term[0].toUpperCase() : '?';

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm / 2,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: majorColor.withValues(alpha: 0.15),
          foregroundColor: majorColor,
          child: Text(
            initial,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          term.term,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 2),
            Text(
              term.definition,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              majorLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: majorColor,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        isThreeLine: true,
        onTap: onTap,
      ),
    );
  }
}
