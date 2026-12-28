import 'package:material_ui/material_ui.dart';

import '../config/const.dart';
import '../models/term.dart';

String termIconHeroTag(String id) => 'term-icon:$id';

/// Mục hiển thị một thuật ngữ dạng thẻ gọn, khoảng 5 thẻ mỗi màn hình ở cỡ chữ Vừa.
class TermTile extends StatelessWidget {
  final Term term;
  final VoidCallback onTap;
  final bool enableHero;

  const TermTile({
    super.key,
    required this.term,
    required this.onTap,
    this.enableHero = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final containerColor = AppColors.majorContainer(term.major, brightness);
    final foregroundColor = AppColors.onMajorContainer(term.major, brightness);
    final majorIcon = AppConst.iconForMajor(term.major);
    final icon = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(majorIcon, color: foregroundColor, size: 20),
    );

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 5,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (enableHero)
                Hero(tag: termIconHeroTag(term.id), child: icon)
              else
                icon,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            term.term,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        if (term.isFavorite) ...[
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(
                            Icons.favorite_rounded,
                            size: 18,
                            color: AppColors.favorite,
                            semanticLabel: 'Yêu thích',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      term.definition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        height: 1.3,
                        color: colorScheme.onSurface.withValues(alpha: 0.78),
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
