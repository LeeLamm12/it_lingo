import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../screens/term_detail_screen.dart';
import '../services/search_service.dart';
import 'entrance_motion.dart';
import 'term_tile.dart';

/// Giao diện tìm kiếm tức thì bằng [SearchDelegate] (F5).
/// Đọc danh sách trực tiếp từ [TermProvider] khi build để tự cập nhật
/// nếu thuật ngữ vừa được sửa hoặc xóa ở trang chi tiết.
class TermSearchDelegate extends SearchDelegate<Term?> {
  TermSearchDelegate() : super(searchFieldLabel: 'Tìm thuật ngữ...');

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      ),
      textTheme: theme.textTheme.copyWith(
        titleLarge: theme.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        tooltip: 'Xóa từ khóa',
        icon: const Icon(Icons.clear_rounded),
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
      icon: const Icon(Icons.arrow_back_rounded),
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
      return _buildScrollableEmpty(
        context,
        message: 'Không tìm thấy thuật ngữ phù hợp',
      );
    }

    if (query.trim().isEmpty) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Image.asset(
                  AppAssets.owlSearch,
                  height: 44,
                  width: 44,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Tìm kiếm nhanh',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: EntranceMotion(
              builder: (context, animation) => ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                itemCount: matches.length,
                itemBuilder: (context, index) => EntranceItem(
                  key: ValueKey(matches[index].id),
                  animation: animation,
                  index: index,
                  child: _buildTermTile(context, matches[index]),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: matches.length,
      itemBuilder: (context, index) => _buildTermTile(context, matches[index]),
    );
  }

  Widget _buildTermTile(BuildContext context, Term term) {
    return TermTile(
      term: term,
      enableHero: true,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TermDetailScreen(term: term, animateIcon: true),
          ),
        );
      },
    );
  }

  Widget _buildScrollableEmpty(
    BuildContext context, {
    required String message,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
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
                  AppAssets.owlSearch,
                  height: 136,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
