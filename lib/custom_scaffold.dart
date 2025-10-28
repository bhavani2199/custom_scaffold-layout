import 'package:flutter/material.dart';

class CustomSliverScaffold extends StatelessWidget {
  final Widget appBar;
  final double appBarHeight;
  final Widget bodySliver;
  final bool fullscreen;

  const CustomSliverScaffold({
    super. key,
    required this.appBar,
    required this.appBarHeight,
    required this.bodySliver,
    this.fullscreen = false,
  });

  @override
  Widget build(BuildContext context) {
    // The pinned custom app bar
    final sliverAppBar = SliverPersistentHeader(
      pinned: true,
      delegate: _SliverAppBarDelegate(
        child: appBar,
        height: appBarHeight,
      ),
    );

    // The scrollable body
    Widget scrollView = CustomScrollView(
      slivers: [
        sliverAppBar,
        bodySliver
      ],
    );

    // If not fullscreen, avoid status bar using SafeArea
    if (!fullscreen) {
      scrollView = SafeArea(child: scrollView);
    }

    return Scaffold(
        body: scrollView,
        extendBodyBehindAppBar: fullscreen,
        backgroundColor: Colors.white,
      );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _SliverAppBarDelegate({required this.child, required this.height});

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(context, double shrinkOffset, bool overlapsContent) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(covariant _SliverAppBarDelegate oldDelegate) {
    return child != oldDelegate.child || height != oldDelegate.height;
  }
}
