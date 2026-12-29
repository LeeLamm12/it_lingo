import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/term_provider.dart';
import '../widgets/term_tile.dart';
import 'term_detail_screen.dart';

/// Các thuật ngữ của lần nhập, cập nhật theo dữ liệu hiện có.
class ImportedTermsScreen extends StatelessWidget {
  final List<String> ids;

  const ImportedTermsScreen({super.key, required this.ids});

  @override
  Widget build(BuildContext context) {
    final byId = {
      for (final term in context.watch<TermProvider>().terms) term.id: term,
    };
    final terms = [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Thuật ngữ vừa lưu')),
      body: terms.isEmpty
          ? const Center(child: Text('Không còn thuật ngữ để hiển thị.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: terms.length,
              itemBuilder: (context, index) {
                final term = terms[index];
                return TermTile(
                  term: term,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TermDetailScreen(term: term),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
