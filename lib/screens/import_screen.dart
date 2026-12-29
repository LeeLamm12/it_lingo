import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/api_service.dart';
import 'imported_terms_screen.dart';

/// Tải, chọn và lưu bổ sung thuật ngữ từ nguồn trực tuyến.
class ImportScreen extends StatefulWidget {
  final ApiService? apiService;

  const ImportScreen({super.key, this.apiService});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  late final ApiService _api;
  late Future<List<Term>> _terms;
  final Set<String> _selected = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ApiService();
    _terms = _load();
  }

  Future<List<Term>> _load() async {
    final terms = await _api.fetchTerms();
    if (!mounted) return terms;
    final existing = context
        .read<TermProvider>()
        .terms
        .map((t) => t.id)
        .toSet();
    setState(() {
      _selected
        ..clear()
        ..addAll(terms.where((t) => !existing.contains(t.id)).map((t) => t.id));
    });
    return terms;
  }

  @override
  void dispose() {
    if (widget.apiService == null) _api.close();
    super.dispose();
  }

  void _retry() {
    final next = _load();
    setState(() {
      _terms = next;
    });
  }

  Future<void> _save(List<Term> terms) async {
    if (_saving || terms.isEmpty) return;
    final provider = context.read<TermProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final ids = await provider.saveDownloadedTermIds(terms);
      if (!mounted) return;
      setState(() => _selected.removeAll(terms.map((t) => t.id)));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Đã lưu ${ids.length} thuật ngữ mới.'),
            duration: const Duration(seconds: 4),
            persist: false,
            action: ids.isEmpty
                ? null
                : SnackBarAction(
                    label: 'Xem',
                    onPressed: () {
                      if (!navigator.mounted) return;
                      navigator.push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ImportedTermsScreen(ids: List.unmodifiable(ids)),
                        ),
                      );
                    },
                  ),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Không lưu được thuật ngữ. Vui lòng thử lại.'),
          persist: false,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showTerm(Term term) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(term.term, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Định nghĩa',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(term.definition),
              const SizedBox(height: AppSpacing.md),
              Text('Ví dụ', style: Theme.of(context).textTheme.titleMedium),
              Text(term.example.isEmpty ? 'Chưa có ví dụ' : term.example),
              const SizedBox(height: AppSpacing.md),
              Text('Nguồn', style: Theme.of(context).textTheme.titleMedium),
              SelectableText(
                term.sourceUrl.isEmpty ? 'Chưa có nguồn' : term.sourceUrl,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nhập thuật ngữ')),
      body: FutureBuilder<List<Term>>(
        future: _terms,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return _message(
              error is ApiServiceException
                  ? error.message
                  : 'Không tải được thuật ngữ. Vui lòng thử lại.',
              retry: true,
            );
          }
          final terms = snapshot.data ?? const <Term>[];
          if (terms.isEmpty) return _message('Chưa có thuật ngữ để nhập.');
          final existing = context
              .watch<TermProvider>()
              .terms
              .map((t) => t.id)
              .toSet();
          final available = terms
              .where((t) => !existing.contains(t.id))
              .toList();
          final chosen = available
              .where((t) => _selected.contains(t.id))
              .toList();
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: terms.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${available.length} thuật ngữ mới',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              TextButton(
                                onPressed: _saving || available.isEmpty
                                    ? null
                                    : () {
                                        setState(
                                          () => _selected.addAll(
                                            available.map((t) => t.id),
                                          ),
                                        );
                                      },
                                child: const Text('Chọn tất cả'),
                              ),
                              TextButton(
                                onPressed: _saving || chosen.isEmpty
                                    ? null
                                    : () {
                                        setState(() => _selected.clear());
                                      },
                                child: const Text('Bỏ chọn'),
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                    final term = terms[index - 1];
                    final saved = existing.contains(term.id);
                    return Card(
                      child: InkWell(
                        onTap: () => _showTerm(term),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          child: Row(
                            children: [
                              Checkbox(
                                value: !saved && _selected.contains(term.id),
                                onChanged: saved || _saving
                                    ? null
                                    : (value) {
                                        setState(() {
                                          if (value == true) {
                                            _selected.add(term.id);
                                          } else {
                                            _selected.remove(term.id);
                                          }
                                        });
                                      },
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      term.term,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      AppConst.majorLabels[term.major] ??
                                          term.major,
                                    ),
                                    if (saved) const Text('Đã có'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving || chosen.isEmpty
                          ? null
                          : () => _save(chosen),
                      child: Text(
                        _saving
                            ? 'Đang lưu...'
                            : 'Lưu ${chosen.length} mục đã chọn',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _message(String message, {bool retry = false}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            if (retry)
              TextButton(onPressed: _retry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}
