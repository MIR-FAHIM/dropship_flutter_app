import 'package:flutter/widgets.dart';

/// Goes around what is inside a page that remembers its scroll place with a
/// [PageStorageKey]. Without it, every row, text box and fold-out inside reads
/// and overwrites the page's own saved place.
class PageContents extends StatelessWidget {
  const PageContents({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      PageStorage(bucket: PageStorageBucket(), child: child);
}
