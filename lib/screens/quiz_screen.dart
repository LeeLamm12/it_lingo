import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/settings_provider.dart';
import '../providers/term_provider.dart';
import '../services/quiz_service.dart';
import 'progress_screen.dart';

/// Màn hình luyện tập trắc nghiệm (B1, B2).
/// - Chỉ sinh câu hỏi trong ngành ưu tiên sau khi [TermProvider] tải xong.
/// - Đổi ngành ưu tiên trong Cài đặt sẽ tự sinh lại bộ câu hỏi mới.
/// - Mỗi câu chỉ được ghi nhận kết quả một lần.
class QuizScreen extends StatefulWidget {
  final VoidCallback? onHome;

  const QuizScreen({super.key, this.onHome});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _initialized = false;
  String? _lastMajor;
  int _lastTermsCount = 0;

  List<QuizQuestion> _questions = const [];
  final Set<String> _recordedTermIds = {};
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _isAnswered = false;
  bool _finished = false;
  bool _saving = false;
  int _correctCount = 0;

  void _resetSessionState() {
    _recordedTermIds.clear();
    _currentIndex = 0;
    _selectedIndex = null;
    _isAnswered = false;
    _finished = false;
    _correctCount = 0;
  }

  void _startNewQuiz() {
    final termProvider = context.read<TermProvider>();
    final preferredMajor = context.read<SettingsProvider>().selectedMajor;
    setState(() {
      _initialized = true;
      _lastMajor = preferredMajor;
      _lastTermsCount = termProvider.terms.length;
      _questions = generateQuiz(
        termProvider.terms,
        preferredMajor: preferredMajor,
      );
      _resetSessionState();
    });
  }

  void _openProgress() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProgressScreen()),
    );
  }

  Future<void> _onSelectOption(int index) async {
    if (_isAnswered || _finished || _questions.isEmpty) return;

    final question = _questions[_currentIndex];
    if (!_recordedTermIds.add(question.term.id)) return;

    final isCorrect = index == question.correctIndex;
    final provider = context.read<TermProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _selectedIndex = index;
      _isAnswered = true;
      _saving = true;
      if (isCorrect) {
        _correctCount++;
      }
    });

    try {
      await provider.recordQuizAnswer(
        question.term,
        isCorrect: isCorrect,
        onRecorded: () => settingsProvider.recordStudyAnswer(),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Không lưu được kết quả học: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _onNext() {
    if (!_isAnswered || _finished || _saving) return;
    setState(() {
      if (_currentIndex + 1 < _questions.length) {
        _currentIndex++;
        _selectedIndex = null;
        _isAnswered = false;
      } else {
        _finished = true;
      }
    });
  }

  String _mascotForCurrentQuestion(QuizQuestion question) {
    if (!_isAnswered) return AppAssets.owlThink;
    final isCorrect = _selectedIndex == question.correctIndex;
    return isCorrect ? AppAssets.owlCelebrate : AppAssets.owlThink;
  }

  @override
  Widget build(BuildContext context) {
    final termProvider = context.watch<TermProvider>();
    final currentMajor = context.watch<SettingsProvider>().selectedMajor;

    if (!termProvider.isLoaded) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Học'),
          actions: [
            IconButton(
              tooltip: 'Tiến độ',
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: _openProgress,
            ),
          ],
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final shouldInit = !_initialized;
    final majorChanged = _initialized && currentMajor != _lastMajor;
    final termsChangedWhileEmpty =
        _initialized &&
        _questions.isEmpty &&
        termProvider.terms.length != _lastTermsCount;

    if (shouldInit || majorChanged || termsChangedWhileEmpty) {
      _initialized = true;
      _lastMajor = currentMajor;
      _lastTermsCount = termProvider.terms.length;
      _questions = generateQuiz(
        termProvider.terms,
        preferredMajor: currentMajor,
      );
      _resetSessionState();
    }

    if (_questions.isEmpty) {
      return _buildEmptyState(context, currentMajor);
    }

    if (_finished) {
      return _buildResultState(context);
    }

    return _buildQuestionState(context);
  }

  Widget _buildEmptyState(BuildContext context, String? major) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final majorLabel = major == null
        ? null
        : (AppConst.majorLabels[major] ?? major);
    final message = majorLabel == null
        ? 'Cần ít nhất 4 thuật ngữ khác nhau để bắt đầu bài luyện tập.'
        : 'Ngành $majorLabel chưa có đủ thuật ngữ để tạo bài luyện tập '
              '(cần có thuật ngữ thuộc ngành và tổng cộng ít nhất 4 định nghĩa '
              'khác nhau).';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Học'),
        actions: [
          IconButton(
            tooltip: 'Tiến độ',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: _openProgress,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppAssets.owlThink,
                    height: 144,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Chưa đủ dữ liệu luyện tập',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton(
                    onPressed: _startNewQuiz,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text('Kiểm tra lại', textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionState(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final isLight = brightness == Brightness.light;

    final question = _questions[_currentIndex];
    final total = _questions.length;
    final progress = (_currentIndex + 1) / total;
    final isLastQuestion = _currentIndex + 1 == total;
    final isCorrect = _isAnswered && _selectedIndex == question.correctIndex;
    final majorLabel =
        AppConst.majorLabels[question.term.major] ?? question.term.major;
    final majorBg = AppColors.majorContainer(question.term.major, brightness);
    final majorFg = AppColors.onMajorContainer(question.term.major, brightness);

    final feedbackAccent = isCorrect
        ? (isLight ? const Color(0xFF1E6A44) : const Color(0xFF8BE0B2))
        : (isLight ? const Color(0xFFB71C1C) : const Color(0xFFFFB4AB));
    final feedbackBg = (isCorrect ? AppColors.success : AppColors.error)
        .withValues(alpha: isLight ? 0.12 : 0.2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Học'),
        actions: [
          Center(
            child: Text(
              '${_currentIndex + 1}/$total',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tiến độ',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: _openProgress,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: isLight
                    ? AppColors.softBackground
                    : AppColors.primaryContainerDark,
                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Image.asset(
                        _mascotForCurrentQuestion(question),
                        key: ValueKey('${question.term.id}:$_isAnswered'),
                        height: 88,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: majorBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        majorLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: majorFg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${question.term.term} là gì?',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < question.options.length; i++) ...[
                    _QuizOptionTile(
                      key: ValueKey('${question.term.id}_$i'),
                      text: question.options[i],
                      isAnswered: _isAnswered,
                      isSelected: _selectedIndex == i,
                      isCorrectOption: i == question.correctIndex,
                      onTap: _isAnswered ? null : () => _onSelectOption(i),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (_isAnswered) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: feedbackBg,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.iconBoxRadius,
                        ),
                        border: Border.all(
                          color: feedbackAccent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.info_outline_rounded,
                            color: feedbackAccent,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              isCorrect
                                  ? 'Chính xác! Tiếp tục phát huy nhé.'
                                  : 'Chưa đúng. Đáp án đúng đã được đánh dấu '
                                        'màu xanh ở trên.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isAnswered && !_saving ? _onNext : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          isLastQuestion ? 'Xem kết quả' : 'Câu tiếp',
                          textAlign: TextAlign.center,
                        ),
                        const Icon(Icons.arrow_forward_rounded, size: 20),
                      ],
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

  Widget _buildResultState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final total = _questions.length;
    final wrongCount = total - _correctCount;
    final ratio = total == 0 ? 0.0 : _correctCount / total;
    final percent = (ratio * 100).round();
    final isHighScore = ratio >= 0.6;

    final mascotAsset = isHighScore
        ? AppAssets.owlCelebrate
        : AppAssets.owlThink;
    final title = isHighScore ? 'Làm tốt lắm!' : 'Cố lên nhé!';
    final subtitle = wrongCount == 0
        ? 'Bạn đã trả lời đúng toàn bộ câu hỏi trong lượt này.'
        : 'Bạn trả lời đúng $_correctCount/$total câu. '
              'Các câu sai sẽ được ưu tiên hỏi trước ở lượt sau.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kết quả'),
        actions: [
          IconButton(
            tooltip: 'Tiến độ',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: _openProgress,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    mascotAsset,
                    height: 152,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        children: [
                          Text(
                            '$_correctCount / $total câu đúng',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$percent%',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isHighScore
                                  ? AppColors.successText(theme.brightness)
                                  : colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startNewQuiz,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('Làm lại', textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed:
                          widget.onHome ??
                          () => Navigator.of(context).maybePop(),
                      child: const Text(
                        'Về trang chủ',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizOptionTile extends StatelessWidget {
  final String text;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  const _QuizOptionTile({
    super.key,
    required this.text,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;

    Color bgColor = isLight ? Colors.white : AppColors.cardDark;
    Color borderColor = isLight ? AppColors.borderLight : AppColors.borderDark;
    double borderWidth = 1.2;
    Color iconColor = colorScheme.onSurface.withValues(alpha: 0.45);
    IconData icon = Icons.radio_button_unchecked_rounded;
    double textOpacity = 1.0;

    if (isAnswered) {
      if (isCorrectOption) {
        bgColor = AppColors.success.withValues(alpha: isLight ? 0.14 : 0.22);
        borderColor = isLight ? AppColors.success : const Color(0xFF66D199);
        borderWidth = 2.0;
        iconColor = isLight ? const Color(0xFF1E6A44) : const Color(0xFF8BE0B2);
        icon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bgColor = AppColors.error.withValues(alpha: isLight ? 0.12 : 0.22);
        borderColor = isLight ? AppColors.error : const Color(0xFFEF7A72);
        borderWidth = 2.0;
        iconColor = isLight ? const Color(0xFFB71C1C) : const Color(0xFFFFB4AB);
        icon = Icons.cancel_rounded;
      } else {
        textOpacity = 0.65;
      }
    }

    final tile = Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: borderColor, width: borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm + 4),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: textOpacity),
                    fontWeight: (isAnswered && (isCorrectOption || isSelected))
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!isAnswered || !isSelected || isCorrectOption) return tile;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      child: tile,
      builder: (context, value, child) => Transform.translate(
        offset: Offset(6 * math.sin(value * math.pi * 6) * (1 - value), 0),
        child: child,
      ),
    );
  }
}
