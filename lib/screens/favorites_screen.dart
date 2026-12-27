import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../providers/term_provider.dart';
import '../widgets/term_tile.dart';
import 'term_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context
        .watch<TermProvider>()
        .terms
        .where((term) => term.isFavorite)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Yêu thích')),
      body: favorites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 48),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'Chưa có thuật ngữ yêu thích',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final term = favorites[index];
                return Dismissible(
                  key: ValueKey(term.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    color: AppColors.error,
                    child: const Icon(
                      Icons.heart_broken_outlined,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) {
                    final provider = context.read<TermProvider>();
                    final messenger = ScaffoldMessenger.of(context);
                    provider.update(term.copyWith(isFavorite: false));
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            'Đã bỏ "${term.term}" khỏi yêu thích',
                          ),
                          duration: const Duration(seconds: 4),
                          persist: false,
                          action: SnackBarAction(
                            label: 'Hoàn tác',
                            onPressed: () {
                              provider.update(term.copyWith(isFavorite: true));
                            },
                          ),
                        ),
                      );
                  },
                  child: TermTile(
                    term: term,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TermDetailScreen(term: term),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
