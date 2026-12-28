import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/highlight_service.dart';
import '../services/ocr_service.dart';
import 'term_detail_screen.dart';

/// Màn hình dán đoạn văn/log, OCR và tô sáng thuật ngữ (B5, B6).
/// Tái sử dụng [highlightTerms] từ `highlight_service.dart`.
class PasteScreen extends StatefulWidget {
  final String initialText;

  const PasteScreen({
    super.key,
    this.initialText = '',
  });

  @override
  State<PasteScreen> createState() => _PasteScreenState();
}

class _PasteScreenState extends State<PasteScreen> {
  late final TextEditingController _textController;
  final List<TapGestureRecognizer> _recognizers = [];

  String _analyzedText = '';
  bool _hasAnalyzed = false;
  bool _isRunningOcr = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialText);
    if (widget.initialText.trim().isNotEmpty) {
      _analyzedText = widget.initialText;
      _hasAnalyzed = true;
    }
  }

  @override
  void dispose() {
    _clearRecognizers();
    _textController.dispose();
    super.dispose();
  }

  void _clearRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _pasteFromClipboard() async {
    if (_isRunningOcr) return;
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final pasted = data?.text ?? '';
    if (pasted.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Bộ nhớ tạm không có văn bản.')),
        );
      return;
    }

    setState(() {
      _textController.text = pasted;
      _analyzedText = pasted;
      _hasAnalyzed = true;
    });
  }

  void _analyzeText() {
    if (_isRunningOcr) return;
    final text = _textController.text;
    if (text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Vui lòng nhập hoặc dán đoạn văn trước.')),
        );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _analyzedText = text;
      _hasAnalyzed = true;
    });
  }

  void _clearText() {
    if (_isRunningOcr) return;
    _textController.clear();
    setState(() {
      _analyzedText = '';
      _hasAnalyzed = false;
    });
  }

  Future<void> _pickAndRunOcr() async {
    if (_isRunningOcr) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quét chữ từ ảnh (OCR)',
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Theme.of(sheetContext).colorScheme.primary,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: const Text('Chụp ảnh mới'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('Chọn từ thư viện'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;

    setState(() {
      _isRunningOcr = true;
    });

    final result = await recognizeTextFromImage(source);
    if (!mounted) return;

    setState(() {
      _isRunningOcr = false;
      if (result.isSuccess) {
        _textController.text = result.text;
        _analyzedText = result.text;
        _hasAnalyzed = true;
      }
    });

    if (!result.isSuccess && result.message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.message!)));
    }
  }

  void _openTermDetail(Term term) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TermDetailScreen(term: term),
      ),
    );
  }

  List<TextSpan> _buildHighlightedSpans(
    BuildContext context,
    List<HighlightSegment> segments,
  ) {
    _clearRecognizers();

    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final baseStyle = theme.textTheme.bodyLarge?.copyWith(
      height: 1.55,
      color: colorScheme.onSurface,
    );

    final spans = <TextSpan>[];
    for (final segment in segments) {
      final matchedTerm = segment.term;
      if (matchedTerm == null) {
        spans.add(TextSpan(text: segment.text, style: baseStyle));
        continue;
      }

      final recognizer = TapGestureRecognizer()
        ..onTap = () => _openTermDetail(matchedTerm);
      _recognizers.add(recognizer);

      final bgColor = AppColors.majorContainer(matchedTerm.major, brightness);
      final fgColor = AppColors.onMajorContainer(matchedTerm.major, brightness);

      spans.add(
        TextSpan(
          text: segment.text,
          recognizer: recognizer,
          style: baseStyle?.copyWith(
            backgroundColor: bgColor,
            color: fgColor,
            fontWeight: FontWeight.w800,
            decoration: TextDecoration.underline,
            decorationColor: fgColor,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final terms = context.watch<TermProvider>().terms;

    final segments = _hasAnalyzed
        ? highlightTerms(_analyzedText, terms)
        : const <HighlightSegment>[];
    final matchCount = segments.where((s) => s.isMatch).length;
    final matchedUniqueCount = segments
        .where((s) => s.term != null)
        .map((s) => s.term!.id)
        .toSet()
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dán đoạn văn & OCR')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _textController,
                    enabled: !_isRunningOcr,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Đoạn văn hoặc log cần phân tích',
                      hintText:
                          'Nhập, dán từ clipboard hoặc quét chữ từ ảnh...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_isRunningOcr) ...[
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            'Đang nhận diện chữ từ ảnh...',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isRunningOcr ? null : _pasteFromClipboard,
                        icon: const Icon(Icons.content_paste_rounded, size: 18),
                        label: const Text('Dán'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isRunningOcr ? null : _pickAndRunOcr,
                        icon: const Icon(
                          Icons.document_scanner_outlined,
                          size: 18,
                        ),
                        label: const Text('Quét ảnh'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isRunningOcr ? null : _clearText,
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        label: const Text('Xóa'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  FilledButton.icon(
                    onPressed: _isRunningOcr ? null : _analyzeText,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Tô sáng thuật ngữ'),
                  ),
                ],
              ),
            ),
          ),
          if (_hasAnalyzed) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matchCount > 0
                          ? 'Tìm thấy $matchedUniqueCount thuật ngữ ($matchCount lượt khớp)'
                          : 'Không tìm thấy thuật ngữ nào',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: matchCount > 0
                            ? colorScheme.primary
                            : colorScheme.onSurface.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      matchCount > 0
                          ? 'Chạm vào từ được tô sáng để xem chi tiết.'
                          : 'Hãy thử dán đoạn văn khác có chứa thuật ngữ CNTT.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text.rich(
                      TextSpan(
                        children: _buildHighlightedSpans(context, segments),
                      ),
                    ),
                  ],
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
