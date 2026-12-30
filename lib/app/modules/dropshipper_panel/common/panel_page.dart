import 'package:flutter/material.dart';

/// A page of the panel: slivers with the usual sides, pulled down to refresh.
class PanelPage extends StatelessWidget {
  const PanelPage({
    super.key,
    required this.name,
    required this.onRefresh,
    required this.slivers,
    this.scroll,
  });

  final String name;
  final Future<void> Function() onRefresh;
  final List<Widget> slivers;
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: CustomScrollView(
      key: PageStorageKey(name),
      controller: scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        for (final sliver in slivers)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: sliver,
          ),
      ],
    ),
  );
}
