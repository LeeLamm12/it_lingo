import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/settings_provider.dart';
import '../providers/term_provider.dart';
import '../widgets/term_search_delegate.dart';
import '../widgets/term_tile.dart';
import 'favorites_screen.dart';
import 'term_detail_screen.dart';
import 'term_form_screen.dart';

/// Màn hình danh sách thuật ngữ, mặc định lọc theo chuyên ngành đã chọn (F3, F5).
/// Bộ lọc nằm trong state cục bộ nên đổi chip lọc không ghi đè ngành đã lưu.
/// Khi đổi ngành ưu tiên trong Cài đặt, bộ lọc mặc định tự cập nhật theo ngành mới.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // null nghĩa là hiển thị "Tất cả".
  String? _filterMajor;
  String? _lastSavedMajor;

  @override
  void initState() {
    super.initState();
    _lastSavedMajor = context.read<SettingsProvider>().selectedMajor;
    _filterMajor = _lastSavedMajor;
  }

  void _openDetail(Term term) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TermDetailScreen(term: term),
      ),
    );
  }

  void _openSearch() {
    showSearch<Term?>(
      context: context,
      delegate: TermSearchDelegate(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedMajor = context.watch<SettingsProvider>().selectedMajor;
    if (savedMajor != _lastSavedMajor) {
      _lastSavedMajor = savedMajor;
      _filterMajor = savedMajor;
    }

    final allTerms = context.watch<TermProvider>().terms;
    final filteredTerms = _filterMajor == null
        ? allTerms
        : allTerms.where((t) => t.major == _filterMajor).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang chủ'),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm',
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
          ),
          IconButton(
            tooltip: 'Yêu thích',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Thêm thuật ngữ',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TermFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: _filterMajor == null,
                    onSelected: (_) {
                      setState(() {
                        _filterMajor = null;
                      });
                    },
                  ),
                ),
                ...AppConst.majors.map((major) {
                  final label = AppConst.majorLabels[major] ?? major;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filterMajor == major,
                      onSelected: (_) {
                        setState(() {
                          _filterMajor = major;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: filteredTerms.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'Chưa có thuật ngữ',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm / 2,
                      bottom: AppSpacing.md,
                    ),
                    itemCount: filteredTerms.length,
                    itemBuilder: (context, index) {
                      final term = filteredTerms[index];
                      return TermTile(
                        term: term,
                        onTap: () => _openDetail(term),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
