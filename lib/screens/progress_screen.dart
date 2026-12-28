import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/settings_provider.dart';
import '../providers/term_provider.dart';
import '../services/streak_service.dart';
import '../widgets/progress_ring.dart';

/// Màn hình hiển thị chuỗi ngày học, mục tiêu hôm nay, biểu đồ 7 ngày
/// và tiến độ đã thuộc theo từng chuyên ngành (B3, B4).
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SettingsProvider>().refreshStreak();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final isLight = brightness == Brightness.light;

    final now = DateTime.now();
    final settings = context.watch<SettingsProvider>();
    // Chuẩn hóa ngay trong build để không bao giờ nháy số liệu hôm qua khi qua nửa đêm.
    final streakState = normalizeStreakState(settings.streakState, now);
    final bars = getLast7Days(streakState, now);

    final terms = context.watch<TermProvider>().terms;
    final majorProgressList = AppConst.majors
        .map((major) => computeMajorProgress(terms, major))
        .toList();

    final goal = AppConst.dailyGoalQuestions;
    final todayCount = streakState.todayCount;
    final todayRatio = (todayCount / goal).clamp(0.0, 1.0);
    final todayPercent = (todayRatio * 100).round();
    final maxBarCount = bars.fold<int>(
      goal,
      (prev, item) => math.max(prev, item.count),
    );
    final trackColor = isLight
        ? AppColors.softBackground.withValues(alpha: 0.75)
        : AppColors.primaryContainerDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Tiến độ')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 36,
                            color: streakState.streak > 0
                                ? const Color(0xFFF57C00)
                                : colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${streakState.streak}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                            ),
                          ),
                          Text(
                            'ngày liên tiếp',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.75,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedProgressRing(
                            progress: todayRatio,
                            color: todayCount >= goal
                                ? AppColors.success
                                : colorScheme.primary,
                            trackColor: trackColor,
                            size: 72,
                            strokeWidth: 8,
                            child: MediaQuery.withNoTextScaling(
                              child: Text(
                                '$todayPercent%',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$todayCount/$goal câu hôm nay',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Biểu đồ tiến trình 7 ngày',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Mục tiêu mỗi ngày: $goal câu',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _WeeklyBarChart(
                    bars: bars,
                    maxCount: maxBarCount,
                    goal: goal,
                    trackColor: trackColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tiến độ theo ngành',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tính là đã thuộc khi trả lời đúng liên tiếp từ 2 lần.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final maxWidth = constraints.maxWidth;
                      // Tự xuống hàng cho 7 chuyên ngành, không ép trên 1 Row gây tràn.
                      final textScale = MediaQuery.textScalerOf(context)
                          .scale(1);
                      final columns = maxWidth < 260 || textScale >= 1.25
                          ? 2
                          : 3;
                      const gap = AppSpacing.sm;
                      final itemWidth =
                          (maxWidth - gap * (columns - 1)) / columns;

                      return Wrap(
                        spacing: gap,
                        runSpacing: AppSpacing.md,
                        children: [
                          for (final progress in majorProgressList)
                            SizedBox(
                              width: itemWidth,
                              child: _MajorRingItem(
                                progress: progress,
                                trackColor: trackColor,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  final List<DailyBarData> bars;
  final int maxCount;
  final int goal;
  final Color trackColor;

  const _WeeklyBarChart({
    required this.bars,
    required this.maxCount,
    required this.goal,
    required this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const maxBarHeight = 112.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: bars.map((bar) {
        final ratio = maxCount == 0 ? 0.0 : (bar.count / maxCount);
        final barHeight = bar.count == 0
            ? 8.0
            : math.max(12.0, maxBarHeight * ratio.clamp(0.0, 1.0));
        final hitGoal = bar.count >= goal;
        final barColor = hitGoal
            ? AppColors.success
            : bar.isToday
            ? colorScheme.primary
            : (bar.count > 0
                  ? colorScheme.secondary.withValues(alpha: 0.8)
                  : trackColor);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MediaQuery.withNoTextScaling(
                  child: Text(
                    '${bar.count}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: bar.isToday || hitGoal
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: bar.count > 0
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: maxBarHeight,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: barHeight),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      builder: (context, height, _) => Container(
                        width: 24,
                        height: height,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(8),
                          border: bar.isToday && !hitGoal
                              ? Border.all(
                                  color: colorScheme.primary,
                                  width: 1.5,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                MediaQuery.withNoTextScaling(
                  child: Text(
                    bar.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: bar.isToday
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: bar.isToday
                          ? colorScheme.primary
                          : colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _MajorRingItem extends StatelessWidget {
  final MajorProgress progress;
  final Color trackColor;

  const _MajorRingItem({required this.progress, required this.trackColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final ringColor = AppColors.forMajor(progress.major);
    final textColor = AppColors.onMajorContainer(progress.major, brightness);
    final label = AppConst.majorShortLabels[progress.major] ?? progress.major;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedProgressRing(
          progress: progress.ratio,
          color: ringColor,
          trackColor: trackColor,
          size: 72,
          strokeWidth: 7,
          child: MediaQuery.withNoTextScaling(
            child: Text(
              '${progress.percent}%',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${progress.mastered}/${progress.total}',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.68),
          ),
        ),
      ],
    );
  }
}
