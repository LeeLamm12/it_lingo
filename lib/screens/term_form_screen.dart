import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';

/// Chuẩn hóa chuỗi tên gọi khác phân tách bằng dấu phẩy: trim và bỏ phần tử rỗng.
List<String> parseAliasesInput(String raw) => raw
    .split(',')
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toList();

/// Tạo đối tượng [Term] từ dữ liệu form.
/// Khi [existing] khác null sẽ dùng `copyWith` để giữ nguyên id, related,
/// isFavorite, wrongCount, correctStreak.
Term buildTermFromForm({
  Term? existing,
  required String term,
  required String definition,
  required String major,
  String example = '',
  String sourceUrl = '',
  String aliasesText = '',
  int? timestampMs,
}) {
  final cleanTerm = term.trim();
  final cleanDefinition = definition.trim();
  final cleanExample = example.trim();
  final cleanSourceUrl = sourceUrl.trim();
  final aliases = parseAliasesInput(aliasesText);

  if (existing != null) {
    return existing.copyWith(
      term: cleanTerm,
      definition: cleanDefinition,
      major: major,
      example: cleanExample,
      sourceUrl: cleanSourceUrl,
      aliases: aliases,
    );
  }

  return Term(
    id: 'user_${timestampMs ?? DateTime.now().millisecondsSinceEpoch}',
    term: cleanTerm,
    definition: cleanDefinition,
    major: major,
    example: cleanExample,
    sourceUrl: cleanSourceUrl,
    aliases: aliases,
  );
}

class TermFormScreen extends StatefulWidget {
  final Term? term;

  const TermFormScreen({super.key, this.term});

  @override
  State<TermFormScreen> createState() => _TermFormScreenState();
}

class _TermFormScreenState extends State<TermFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _termController;
  late final TextEditingController _definitionController;
  late final TextEditingController _exampleController;
  late final TextEditingController _sourceUrlController;
  late final TextEditingController _aliasesController;
  String? _selectedMajor;
  bool _saving = false;

  bool get _isEditing => widget.term != null;

  @override
  void initState() {
    super.initState();
    final t = widget.term;
    _termController = TextEditingController(text: t?.term ?? '');
    _definitionController = TextEditingController(text: t?.definition ?? '');
    _exampleController = TextEditingController(text: t?.example ?? '');
    _sourceUrlController = TextEditingController(text: t?.sourceUrl ?? '');
    _aliasesController =
        TextEditingController(text: t?.aliases.join(', ') ?? '');
    _selectedMajor = (t != null && AppConst.majorSet.contains(t.major))
        ? t.major
        : null;
  }

  @override
  void dispose() {
    _termController.dispose();
    _definitionController.dispose();
    _exampleController.dispose();
    _sourceUrlController.dispose();
    _aliasesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final major = _selectedMajor;
    if (major == null) return;

    final provider = context.read<TermProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final result = buildTermFromForm(
      existing: widget.term,
      term: _termController.text,
      definition: _definitionController.text,
      major: major,
      example: _exampleController.text,
      sourceUrl: _sourceUrlController.text,
      aliasesText: _aliasesController.text,
    );

    setState(() {
      _saving = true;
    });

    try {
      if (_isEditing) {
        await provider.update(result);
      } else {
        await provider.add(result);
      }
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Đã cập nhật "${result.term}"'
                : 'Đã thêm "${result.term}"',
          ),
        ),
      );
      navigator.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
      messenger.showSnackBar(
        SnackBar(content: Text('Không lưu được thuật ngữ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final previewMajor = _selectedMajor;
    final previewBg = previewMajor != null
        ? AppColors.majorContainer(previewMajor, brightness)
        : colorScheme.primaryContainer;
    final previewFg = previewMajor != null
        ? AppColors.onMajorContainer(previewMajor, brightness)
        : colorScheme.onPrimaryContainer;
    final previewIcon = previewMajor != null
        ? AppConst.iconForMajor(previewMajor)
        : Icons.menu_book_rounded;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Sửa thuật ngữ' : 'Thêm thuật ngữ'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: previewBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  previewIcon,
                  color: previewFg,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _termController,
                      decoration: const InputDecoration(
                        labelText: 'Thuật ngữ *',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập tên thuật ngữ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: AppConst.majorSet.contains(_selectedMajor)
                          ? _selectedMajor
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Chuyên ngành *',
                      ),
                      items: AppConst.majors
                          .map(
                            (major) => DropdownMenuItem(
                              value: major,
                              child: Row(
                                children: [
                                  Icon(
                                    AppConst.iconForMajor(major),
                                    size: 18,
                                    color: AppColors.onMajorContainer(
                                      major,
                                      brightness,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      AppConst.majorLabels[major] ?? major,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMajor = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || !AppConst.majors.contains(value)) {
                          return 'Vui lòng chọn chuyên ngành';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _definitionController,
                      decoration: const InputDecoration(
                        labelText: 'Định nghĩa *',
                        alignLabelWithHint: true,
                      ),
                      minLines: 3,
                      maxLines: 6,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Vui lòng nhập định nghĩa';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _exampleController,
                      decoration: const InputDecoration(
                        labelText: 'Ví dụ (tùy chọn)',
                        alignLabelWithHint: true,
                      ),
                      minLines: 2,
                      maxLines: 4,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _aliasesController,
                      decoration: const InputDecoration(
                        labelText: 'Tên gọi khác (tùy chọn)',
                        hintText:
                            'Cách nhau bằng dấu phẩy, vd: XSS, script injection',
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _sourceUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Nguồn tham khảo (tùy chọn)',
                        hintText: 'https://...',
                      ),
                      keyboardType: TextInputType.url,
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isNotEmpty && !text.startsWith('https://')) {
                          return 'Nguồn tham khảo phải bắt đầu bằng https://';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Lưu thay đổi' : 'Thêm thuật ngữ'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
