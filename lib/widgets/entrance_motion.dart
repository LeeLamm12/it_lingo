import 'package:material_ui/material_ui.dart';

/// Một lượt chuyển động chung cho các thẻ đầu danh sách.
class EntranceMotion extends StatefulWidget {
  final bool enabled;
  final Widget Function(BuildContext context, Animation<double> animation)
  builder;

  const EntranceMotion({super.key, this.enabled = true, required this.builder});

  @override
  State<EntranceMotion> createState() => _EntranceMotionState();
}

class _EntranceMotionState extends State<EntranceMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      _started = true;
    } else if (!_started) {
      _started = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollStartNotification>(
        onNotification: (_) {
          if (_controller.isAnimating) _controller.value = 1;
          return false;
        },
        child: widget.builder(context, _controller),
      );
}

/// Các thẻ ngoài nhóm đầu hiển thị ngay, kể cả khi cuộn nhanh.
class EntranceItem extends StatelessWidget {
  final Animation<double> animation;
  final int index;
  final Widget child;

  const EntranceItem({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (index < 0 || index > 5 || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final start = index * 0.09;
    final curve = Interval(start, start + 0.5, curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = curve.transform(animation.value);
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}
