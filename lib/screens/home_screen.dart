import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/settings_provider.dart';
import '../providers/term_provider.dart';
import '../widgets/entrance_motion.dart';
import '../widgets/favorite_button.dart';
import '../widgets/home_study_header.dart';
import '../widgets/term_search_delegate.dart';
import '../widgets/term_tile.dart';
import 'favorites_screen.dart';
import 'import_screen.dart';
import 'term_detail_screen.dart';
import 'term_form_screen.dart';

/// Màn hình danh sách thuật ngữ, mặc định lọc theo chuyên ngành đã chọn (F3, F5).
/// Bộ lọc nằm trong state cục bộ nên đổi chip lọc không ghi đè ngành đã lưu.
/// Khi đổi ngành ưu tiên trong Cài đặt, bộ lọc mặc định tự cập nhật theo ngành mới.
class HomeScreen extends StatefulWidget {
  final bool animateEntrance;

  const HomeScreen({super.key, this.animateEntrance = true});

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
        builder: (_) => TermDetailScreen(term: term, animateIcon: true),
      ),
    );
  }

  void _openSearch() {
    showSearch<Term?>(context: context, delegate: TermSearchDelegate());
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final savedMajor = settings.selectedMajor;
    if (savedMajor != _lastSavedMajor) {
      _lastSavedMajor = savedMajor;
      _filterMajor = savedMajor;
    }

    final allTerms = context.watch<TermProvider>().terms;
    final filteredTerms = _filterMajor == null
        ? allTerms
        : allTerms.where((t) => t.major == _filterMajor).toList();

    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colorScheme = theme.colorScheme;
    final isAllSelected = _filterMajor == null;
    final isLight = brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppConst.appName,
          style: theme.appBarTheme.titleTextStyle?.copyWith(
            fontSize: 22,
            color: colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Nhập thuật ngữ online',
            icon: const Icon(Icons.cloud_download_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ImportScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Tìm kiếm',
            icon: const Icon(Icons.search_rounded),
            onPressed: _openSearch,
          ),
          FavoriteButton(
            tooltip: 'Yêu thích',
            isFavorite: false,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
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
            MaterialPageRoute(builder: (_) => const TermFormScreen()),
          );
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: EntranceMotion(
        enabled: widget.animateEntrance,
        builder: (context, animation) => CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: EntranceItem(
                animation: animation,
                index: 0,
                child: HomeStudyHeader(
                  streak: settings.streak,
                  todayCount: settings.todayCount,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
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
                        showCheckmark: false,
                        backgroundColor: isLight
                            ? AppColors.softBackground.withValues(alpha: 0.7)
                            : AppColors.primaryContainerDark.withValues(
                                alpha: 0.6,
                              ),
                        selectedColor: colorScheme.primary,
                        avatar: Icon(
                          Icons.apps_rounded,
                          size: 18,
                          color: isAllSelected
                              ? colorScheme.onPrimary
                              : colorScheme.primary,
                        ),
                        label: Text(
                          'Tất cả',
                          style: TextStyle(
                            color: isAllSelected
                                ? colorScheme.onPrimary
                                : colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        selected: isAllSelected,
                        side: BorderSide(
                          color: isAllSelected
                              ? colorScheme.primary
                              : colorScheme.primary.withValues(alpha: 0.25),
                          width: isAllSelected ? 1.6 : 1,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _filterMajor = null;
                          });
                        },
                      ),
                    ),
                    ...AppConst.majors.map((major) {
                      final label = AppConst.majorLabels[major] ?? major;
                      final selected = _filterMajor == major;
                      final containerColor = AppColors.majorContainer(
                        major,
                        brightness,
                      );
                      final foregroundColor = AppColors.onMajorContainer(
                        major,
                        brightness,
                      );
                      final baseColor = AppColors.forMajor(major);

                      // Chế độ sáng khi chọn dùng nền màu ngành đậm (WCAG > 6:1 với chữ trắng).
                      // Chế độ tối khi chọn tăng độ đậm nền và viền sáng nổi bật.
                      final chipBg = selected
                          ? (isLight
                                ? foregroundColor
                                : baseColor.withValues(alpha: 0.34))
                          : containerColor;
                      final chipFg = selected
                          ? (isLight ? Colors.white : foregroundColor)
                          : foregroundColor;
                      final chipBorder = selected
                          ? foregroundColor
                          : baseColor.withValues(alpha: 0.30);

                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          showCheckmark: false,
                          backgroundColor: containerColor,
                          selectedColor: chipBg,
                          avatar: Icon(
                            AppConst.iconForMajor(major),
                            size: 18,
                            color: chipFg,
                          ),
                          label: Text(
                            label,
                            style: TextStyle(
                              color: chipFg,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                          selected: selected,
                          side: BorderSide(
                            color: chipBorder,
                            width: selected ? 1.8 : 1,
                          ),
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
            ),
            if (filteredTerms.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppAssets.owlSearch,
                          height: 140,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Chưa có thuật ngữ',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: 88),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final term = filteredTerms[index];
                    return EntranceItem(
                      key: ValueKey(term.id),
                      animation: animation,
                      index: index + 1,
                      child: TermTile(
                        term: term,
                        enableHero: true,
                        onTap: () => _openDetail(term),
                      ),
                    );
                  }, childCount: filteredTerms.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
