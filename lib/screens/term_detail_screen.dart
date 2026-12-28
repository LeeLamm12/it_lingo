import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/source_url_service.dart';
import '../widgets/term_tile.dart';
import 'graph_screen.dart';
import 'term_form_screen.dart';

final termDetailRouteObserver = RouteObserver<ModalRoute<dynamic>>();

/// Màn hình chi tiết thuật ngữ.
class TermDetailScreen extends StatefulWidget {
  final Term term;
  final bool animateIcon;

  const TermDetailScreen({
    super.key,
    required this.term,
    this.animateIcon = false,
  });

  @override
  State<TermDetailScreen> createState() => _TermDetailScreenState();
}

class _TermDetailScreenState extends State<TermDetailScreen>
    with RouteAware, WidgetsBindingObserver {
  final _tts = FlutterTts();
  Future<void> _speechQueue = Future<void>.value();
  ModalRoute<dynamic>? _route;
  int _speechRequest = 0;
  bool _active = true;

  Term get term => widget.term;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) termDetailRouteObserver.unsubscribe(this);
      _route = route;
      if (route != null) termDetailRouteObserver.subscribe(this, route);
    }
  }

  // Xếp lệnh để stop và speak không chạy đan xen khi bấm liên tiếp.
  Future<void> _stopSpeech() {
    _speechRequest++;
    _speechQueue = _speechQueue.then((_) async {
      try {
        await _tts.stop();
      } catch (_) {
        // Có thể máy không có bộ đọc.
      }
    });
    return _speechQueue;
  }

  bool _canSpeak(int request) =>
      mounted && _active && request == _speechRequest;

  void _showMessage(String message) {
    if (!mounted || !_active) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _speak(String text) {
    final request = ++_speechRequest;
    _speechQueue = _speechQueue.then((_) async {
      if (!_canSpeak(request)) return;
      try {
        await _tts.stop();
        if (!_canSpeak(request)) return;
        final available = await _tts.isLanguageAvailable('en-US');
        if (!_canSpeak(request)) return;
        if (available != true) {
          _showMessage('Máy chưa có giọng en-US.');
          return;
        }
        final language = await _tts.setLanguage('en-US');
        if (!_canSpeak(request)) return;
        if (language == 0) throw StateError('Không đặt được giọng đọc.');
        final result = await _tts.speak(text);
        if (!_canSpeak(request)) return;
        if (result != 1) throw StateError('Không đọc được.');
      } catch (_) {
        if (_canSpeak(request)) _showMessage('Không đọc được thuật ngữ.');
      }
    });
  }

  @override
  void didPushNext() {
    _active = false;
    unawaited(_stopSpeech());
  }

  @override
  void didPopNext() => _active = true;

  @override
  void didPop() {
    if (_active) {
      _active = false;
      unawaited(_stopSpeech());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) unawaited(_stopSpeech());
  }

  @override
  void dispose() {
    termDetailRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    if (_active) unawaited(_stopSpeech());
    _active = false;
    super.dispose();
  }

  Future<void> _openSource(String source) async {
    final uri = parseSourceUrl(source);
    if (uri == null) {
      _showMessage('Nguồn phải là URL HTTPS hợp lệ.');
      return;
    }
    await _stopSpeech();
    if (!mounted || !_active) return;
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted) return;
      if (!opened) _showMessage('Không mở được trình duyệt.');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Không mở được trình duyệt.');
    }
  }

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
      messenger.showSnackBar(SnackBar(content: Text('Không xóa được: $e')));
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
    final majorContainer = AppColors.majorContainer(
      currentTerm.major,
      brightness,
    );
    final onMajorContainer = AppColors.onMajorContainer(
      currentTerm.major,
      brightness,
    );
    final majorLabel =
        AppConst.majorLabels[currentTerm.major] ?? currentTerm.major;
    final majorIcon = AppConst.iconForMajor(currentTerm.major);
    final icon = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: majorContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(majorIcon, color: onMajorContainer, size: 32),
    );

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
                  if (widget.animateIcon)
                    Hero(tag: termIconHeroTag(currentTerm.id), child: icon)
                  else
                    icon,
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    currentTerm.term,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _speak(currentTerm.term),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Đọc thuật ngữ'),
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
                        backgroundColor: colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.45),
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
          const SizedBox(height: AppSpacing.md),
          _SectionCard(
            icon: Icons.public_rounded,
            title: 'Nguồn tham khảo',
            child: currentTerm.sourceUrl.trim().isEmpty
                ? const Text('Chưa có nguồn')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentTerm.sourceUrl,
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton.icon(
                        onPressed: () => _openSource(currentTerm.sourceUrl),
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: const Text('Mở trong trình duyệt'),
                      ),
                    ],
                  ),
          ),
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
          Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
        ],
      ),
    );
  }
}
