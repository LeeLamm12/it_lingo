import 'package:material_ui/material_ui.dart';

import '../config/const.dart';
import 'progress_ring.dart';

/// Phần chào và tiến độ học trên Trang chủ.
class HomeStudyHeader extends StatelessWidget {
  final int streak;
  final int todayCount;

  const HomeStudyHeader({
    super.key,
    required this.streak,
    required this.todayCount,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (todayCount / AppConst.dailyGoalQuestions).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF173F70), Color(0xFF2565A5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AppAssets.owlHello,
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Text(
                  'Xin chào! Học một chút mỗi ngày nhé.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Chuỗi học: $streak ngày',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, _) => ProgressRing(
                      progress: value,
                      color: Colors.white,
                      trackColor: const Color(0xFF7297BE),
                      size: 48,
                      strokeWidth: 5,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      '$todayCount/${AppConst.dailyGoalQuestions} câu hôm nay',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
