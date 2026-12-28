import 'package:material_ui/material_ui.dart';

import '../config/const.dart';
import '../models/term.dart';

/// Mục hiển thị một thuật ngữ dạng thẻ bo góc, icon và màu theo ngành.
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
    final brightness = Theme.of(context).brightness;
    final containerColor = AppColors.majorContainer(term.major, brightness);
    final foregroundColor = AppColors.onMajorContainer(term.major, brightness);
    final majorLabel = AppConst.majorLabels[term.major] ?? term.major;
    final majorIcon = AppConst.iconForMajor(term.major);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
                ),
                child: Icon(
                  majorIcon,
                  color: foregroundColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            term.term,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        if (term.isFavorite)
                          const Padding(
                            padding: EdgeInsets.only(top: 2, right: 2),
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 18,
                              color: AppColors.favorite,
                              semanticLabel: 'Yêu thích',
                            ),
                          ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: colorScheme.onSurface.withValues(alpha: 0.45),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      term.definition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.78),
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: containerColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        majorLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: foregroundColor,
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
    );
  }
}
