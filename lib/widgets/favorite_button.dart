import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../config/const.dart';

/// Nút yêu thích chỉ nảy khi được bấm.
class FavoriteButton extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final String? tooltip;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.tooltip,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  int _press = 0;

  @override
  Widget build(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    return IconButton(
      tooltip:
          widget.tooltip ?? (widget.isFavorite ? 'Bỏ yêu thích' : 'Yêu thích'),
      onPressed: () {
        if (!disabled) setState(() => _press++);
        widget.onPressed();
      },
      icon: TweenAnimationBuilder<double>(
        key: ValueKey(_press),
        tween: Tween(begin: 0, end: 1),
        duration: disabled || _press == 0
            ? Duration.zero
            : const Duration(milliseconds: 240),
        child: Icon(
          widget.isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          color: widget.isFavorite ? AppColors.favorite : null,
        ),
        builder: (context, value, child) => Transform.scale(
          scale:
              1 +
              (disabled || _press == 0 ? 0 : 0.22 * math.sin(value * math.pi)),
          child: child,
        ),
      ),
    );
  }
}
