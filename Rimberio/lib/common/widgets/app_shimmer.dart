import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Animated grey placeholders shown while the real content is loading.
///
/// Every skeleton below already wraps itself, so a screen only needs to swap
/// its spinner for the skeleton that matches its own layout.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  static const Color baseColor = Color(0xFFE4E7EC);
  static const Color highlightColor = Color(0xFFF7F8FA);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: child,
    );
  }
}

/// A single grey block, the building piece of every skeleton.
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.radius = 8,
    this.isCircle = false,
    this.margin,
  });

  final double? width;
  final double? height;
  final double radius;
  final bool isCircle;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: AppShimmer.baseColor,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Paragraph placeholder, for texts like the privacy policy and about us.
class ShimmerLines extends StatelessWidget {
  const ShimmerLines({super.key, this.lines = 6, this.spacing = 12});

  final int lines;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(lines, (index) {
          // The last line of a paragraph is rarely full width
          final isLast = index == lines - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: spacing),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: isLast ? 0.45 : 1,
              child: const ShimmerBox(height: 12, radius: 4),
            ),
          );
        }),
      ),
    );
  }
}

/// Title plus paragraph blocks, matching the privacy policy items.
class ShimmerSections extends StatelessWidget {
  const ShimmerSections({super.key, this.sections = 4});

  final int sections;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: List.generate(
          sections,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerBox(width: 160, height: 16, radius: 4),
                const SizedBox(height: 16),
                const ShimmerBox(height: 12, radius: 4),
                const SizedBox(height: 8),
                const ShimmerBox(height: 12, radius: 4),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.6,
                  child: const ShimmerBox(height: 12, radius: 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Banner placeholder with its page dots, for the home slider.
class ShimmerBanner extends StatelessWidget {
  const ShimmerBanner({super.key, this.height = 160.25});

  final double height;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ShimmerBox(height: height, radius: 12),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              ShimmerBox(width: 30, height: 9, radius: 11),
              SizedBox(width: 4),
              ShimmerBox(width: 11, height: 10, radius: 14),
              SizedBox(width: 4),
              ShimmerBox(width: 11, height: 10, radius: 14),
            ],
          ),
        ],
      ),
    );
  }
}

/// Horizontal row of card placeholders, for the home page lists.
class ShimmerCardRow extends StatelessWidget {
  const ShimmerCardRow({
    super.key,
    required this.itemWidth,
    required this.itemHeight,
    this.count = 3,
    this.radius = 8,
  });

  final double itemWidth;
  final double itemHeight;
  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SizedBox(
        height: itemHeight + 24,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          itemBuilder: (context, index) => ShimmerBox(
            width: itemWidth,
            height: itemHeight,
            radius: radius,
            margin: const EdgeInsets.all(12),
          ),
        ),
      ),
    );
  }
}

/// Horizontal row of circles with a label, for the category items.
class ShimmerCircleRow extends StatelessWidget {
  const ShimmerCircleRow({
    super.key,
    this.count = 5,
    this.size = 63,
    this.spacing = 12,
  });

  final int count;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SizedBox(
        height: size + 46,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing),
            child: Column(
              children: [
                const SizedBox(height: 12),
                ShimmerBox(width: size, height: size, isCircle: true),
                const SizedBox(height: 10),
                ShimmerBox(width: size, height: 10, radius: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grid of card placeholders, for the offers and entities pages.
class ShimmerGrid extends StatelessWidget {
  const ShimmerGrid({
    super.key,
    required this.itemHeight,
    this.count = 4,
    this.crossAxisCount = 2,
    this.crossAxisSpacing = 8,
    this.mainAxisSpacing = 16,
    this.radius = 8,
  });

  final double itemHeight;
  final int count;
  final int crossAxisCount;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
          mainAxisExtent: itemHeight,
        ),
        itemCount: count,
        itemBuilder: (context, index) => ShimmerBox(radius: radius),
      ),
    );
  }
}

/// Vertical list of card placeholders, for the service providers page.
class ShimmerCardList extends StatelessWidget {
  const ShimmerCardList({
    super.key,
    required this.itemHeight,
    this.count = 4,
    this.radius = 8,
  });

  final double itemHeight;
  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: List.generate(
          count,
          (_) => ShimmerBox(
            height: itemHeight,
            radius: radius,
            margin: const EdgeInsets.all(8),
          ),
        ),
      ),
    );
  }
}
