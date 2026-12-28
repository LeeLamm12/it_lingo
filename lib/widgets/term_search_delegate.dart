import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../screens/term_detail_screen.dart';
import '../services/search_service.dart';
import 'term_tile.dart';

/// Giao diện tìm kiếm tức thì bằng [SearchDelegate] (F5).
/// Đọc danh sách trực tiếp từ [TermProvider] khi build để tự cập nhật
/// nếu thuật ngữ vừa được sửa hoặc xóa ở trang chi tiết.
class TermSearchDelegate extends SearchDelegate<Term?> {
  TermSearchDelegate() : super(searchFieldLabel: 'Tìm thuật ngữ...');

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        tooltip: 'Xóa từ khóa',
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: 'Quay lại',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildMatches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches(context);

  Widget _buildMatches(BuildContext context) {
    final allTerms = context.watch<TermProvider>().terms;
    final matches = filterTermsByQuery(allTerms, query);

    if (matches.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Text(
            'Không tìm thấy thuật ngữ phù hợp',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm / 2),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final term = matches[index];
        return TermTile(
          term: term,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TermDetailScreen(term: term),
              ),
            );
          },
        );
      },
    );
  }
}
