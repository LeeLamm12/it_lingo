import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/const.dart';
import '../models/term.dart';
import '../providers/term_provider.dart';
import '../services/graph_service.dart';
import 'term_detail_screen.dart';

class GraphScreen extends StatelessWidget {
  final String termId;

  const GraphScreen({super.key, required this.termId});

  @override
  Widget build(BuildContext context) {
    final terms = context.watch<TermProvider>().terms;
    final center = terms.where((term) => term.id == termId).firstOrNull;
    final related = center == null
        ? <Term>[]
        : selectRelatedTerms(center, terms);

    return Scaffold(
      appBar: AppBar(title: const Text('Bản đồ thuật ngữ')),
      body: center == null || related.isEmpty
          ? _GraphMessage(
              message: center == null
                  ? 'Thuật ngữ này không còn trong từ điển.'
                  : 'Chưa có thuật ngữ liên quan để hiển thị.',
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final scale = math.max(
                  1.0,
                  MediaQuery.textScalerOf(context).scale(14) / 14,
                );
                final nodeSize = Size(136 * scale, 70 * scale);
                final viewport = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                final layout = _GraphLayout.calculate(
                  related.length,
                  nodeSize,
                  viewport,
                );
                return _GraphViewport(
                  key: ValueKey((layout.size, viewport)),
                  center: center,
                  related: related,
                  layout: layout,
                  viewport: viewport,
                  nodeSize: nodeSize,
                );
              },
            ),
    );
  }
}

class _GraphMessage extends StatelessWidget {
  final String message;

  const _GraphMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppAssets.owlThink, height: 144, fit: BoxFit.contain),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Tính vị trí tâm nút. Tăng bán kính đến khi các hình chữ nhật không chạm nhau.
class _GraphLayout {
  final Size size;
  final Offset center;
  final List<Offset> nodes;

  const _GraphLayout(this.size, this.center, this.nodes);

  factory _GraphLayout.calculate(int count, Size nodeSize, Size viewport) {
    final directions = [
      Offset.zero,
      for (var i = 0; i < count; i++)
        Offset(
          math.cos(-math.pi / 2 + 2 * math.pi * i / count),
          math.sin(-math.pi / 2 + 2 * math.pi * i / count),
        ),
    ];
    var radius = 0.0;
    const gap = 16.0;
    for (var i = 0; i < directions.length; i++) {
      for (var j = i + 1; j < directions.length; j++) {
        final delta = directions[i] - directions[j];
        final x = delta.dx.abs();
        final y = delta.dy.abs();
        final horizontal = x < 0.0001
            ? double.infinity
            : (nodeSize.width + gap) / x;
        final vertical = y < 0.0001
            ? double.infinity
            : (nodeSize.height + gap) / y;
        radius = math.max(radius, math.min(horizontal, vertical));
      }
    }
    final offsets = directions.map((direction) => direction * radius).toList();
    var halfWidth = nodeSize.width / 2 + gap;
    var halfHeight = nodeSize.height / 2 + gap;
    for (final offset in offsets) {
      halfWidth = math.max(
        halfWidth,
        offset.dx.abs() + nodeSize.width / 2 + gap,
      );
      halfHeight = math.max(
        halfHeight,
        offset.dy.abs() + nodeSize.height / 2 + gap,
      );
    }
    final size = Size(
      math.max(viewport.width, halfWidth * 2),
      math.max(viewport.height, halfHeight * 2),
    );
    final center = Offset(size.width / 2, size.height / 2);
    return _GraphLayout(
      size,
      center,
      offsets.skip(1).map((offset) => center + offset).toList(),
    );
  }
}

class _GraphViewport extends StatefulWidget {
  final Term center;
  final List<Term> related;
  final _GraphLayout layout;
  final Size viewport;
  final Size nodeSize;

  const _GraphViewport({
    super.key,
    required this.center,
    required this.related,
    required this.layout,
    required this.viewport,
    required this.nodeSize,
  });

  @override
  State<_GraphViewport> createState() => _GraphViewportState();
}

class _GraphViewportState extends State<_GraphViewport> {
  late final ScrollController _horizontal;
  late final ScrollController _vertical;

  @override
  void initState() {
    super.initState();
    _horizontal = ScrollController(
      initialScrollOffset:
          (widget.layout.size.width - widget.viewport.width) / 2,
    );
    _vertical = ScrollController(
      initialScrollOffset:
          (widget.layout.size.height - widget.viewport.height) / 2,
    );
  }

  @override
  void dispose() {
    _horizontal.dispose();
    _vertical.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final lineColor = Theme.of(context).colorScheme.outline;

    Widget node(Term term, Offset position, {bool isCenter = false}) {
      return Positioned(
        left: position.dx - widget.nodeSize.width / 2,
        top: position.dy - widget.nodeSize.height / 2,
        width: widget.nodeSize.width,
        height: widget.nodeSize.height,
        child: _TermNode(
          term: term,
          isCenter: isCenter,
          onTap: isCenter
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TermDetailScreen(term: term),
                  ),
                ),
        ),
      );
    }

    return SingleChildScrollView(
      controller: _horizontal,
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: layout.size.width,
        height: widget.viewport.height,
        child: SingleChildScrollView(
          controller: _vertical,
          child: SizedBox(
            width: layout.size.width,
            height: layout.size.height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ConnectionsPainter(
                      layout.center,
                      layout.nodes,
                      lineColor,
                    ),
                  ),
                ),
                node(widget.center, layout.center, isCenter: true),
                for (var i = 0; i < widget.related.length; i++)
                  node(widget.related[i], layout.nodes[i]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TermNode extends StatelessWidget {
  final Term term;
  final bool isCenter;
  final VoidCallback? onTap;

  const _TermNode({
    required this.term,
    required this.isCenter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = AppColors.onMajorContainer(term.major, brightness);
    final radius = BorderRadius.circular(AppSpacing.cardRadius);

    return Material(
      color: Color.alphaBlend(
        AppColors.majorContainer(term.major, brightness),
        Theme.of(context).colorScheme.surface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: AppColors.forMajor(term.major),
          width: isCenter ? 2.5 : 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Center(
            child: Text(
              term.term,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.15,
                color: color,
                fontWeight: isCenter ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectionsPainter extends CustomPainter {
  final Offset center;
  final List<Offset> nodes;
  final Color color;

  const _ConnectionsPainter(this.center, this.nodes, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (final node in nodes) {
      canvas.drawLine(center, node, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectionsPainter oldDelegate) =>
      center != oldDelegate.center ||
      nodes != oldDelegate.nodes ||
      color != oldDelegate.color;
}
