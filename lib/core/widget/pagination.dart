import 'package:flutter/material.dart';

class Pagination<T> extends StatefulWidget {
  final List<T> items;
  final int stepSize;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  const Pagination ({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.stepSize = 10,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 24),
    this.spacing = 12,
  });

  @override
  State<Pagination<T>> createState() => _PaginationState<T>();
}

class _PaginationState<T> extends State<Pagination<T>> {
  final ScrollController _scrollController = ScrollController();
  late int _visibleLimit;
  bool _isExpanding = false;

  static const Color _primaryGreen = Color(0xFF1F3A2E);
  static const Color _textMuted = Color(0xFF6B726E);

  @override
  void initState() {
    super.initState();
    _visibleLimit = widget.stepSize;
    _scrollController.addListener(_onScroll);
  }



  @override
  void didUpdateWidget(covariant Pagination<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != oldWidget.items.length) {
      if (_visibleLimit < widget.stepSize) {
        _visibleLimit = widget.stepSize;
      }
      _isExpanding = false;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || _isExpanding) return;
    if (_visibleLimit >= widget.items.length) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= maxScroll - 120) {
      _expandNextTen();
    }
  }

  Future<void> _expandNextTen() async {
    if (_isExpanding || _visibleLimit >= widget.items.length) return;
    setState(() => _isExpanding = true);

    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;

    setState(() {
      _visibleLimit = (_visibleLimit + widget.stepSize).clamp(
        0,
        widget.items.length,
      );
      _isExpanding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleCount = _visibleLimit.clamp(0, widget.items.length);
    final hasMore = visibleCount < widget.items.length;

    return ListView.builder(
      controller: _scrollController,
      padding: widget.padding,
      itemCount: visibleCount + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= visibleCount) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: _isExpanding
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: _primaryGreen,
                      ),
                    )
                  : Text(
                      '$visibleCount / ${widget.items.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
                      ),
                    ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(
            bottom: index < visibleCount - 1 ? widget.spacing : 0,
          ),
          child: widget.itemBuilder(context, widget.items[index], index),
        );
      },
    );
  }
}