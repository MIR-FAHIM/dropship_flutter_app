import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../api_providers/json_api.dart';
import '../home_dropshipper/view/home_card.dart';
import '../products_dropshipper/view/widgets/product_parts.dart';
import 'bangla.dart';

/// A list that loads its next page near the end of [scroll].
class PagedRows<T> {
  PagedRows({
    required this.fetch,
    required this.page,
    required this.parse,
    required this.idOf,
    required this.failed,
  }) {
    scroll.addListener(() {
      if (scroll.position.extentAfter < 900 && problem.isEmpty) {
        unawaited(loadMore());
      }
    });
  }

  final Future<ApiReply> Function(int page) fetch;

  /// The {data, last_page, total} part of an answer.
  final Map<String, dynamic> Function(ApiReply reply) page;
  final T Function(Map<String, dynamic> row) parse;
  final int Function(T item) idOf;

  /// Shown when the server gives no reason.
  final String failed;

  final items = <T>[].obs;
  final total = 0.obs;
  final loading = true.obs;
  final loadingMore = false.obs;
  final problem = ''.obs;
  final scroll = ScrollController();

  int _page = 0;
  int _lastPage = 1;

  bool get hasMore => _page < _lastPage;

  /// Goes up with every new list, so a late answer to an old one is dropped.
  int _request = 0;
  bool _closed = false;

  void dispose() {
    _closed = true;
    scroll.dispose();
  }

  /// [quiet] keeps the rows on screen until the new ones are here. [toTop]
  /// false: the page stays where it is, for a list below other things.
  Future<void> load({bool quiet = false, bool toTop = true}) async {
    _request++;
    loadingMore.value = false;
    if (!quiet || items.isEmpty) {
      loading.value = true;
      if (toTop && scroll.hasClients) scroll.jumpTo(0);
    }
    await _get(1);
  }

  Future<void> loadMore() async {
    if (loading.value || loadingMore.value || !hasMore) return;
    loadingMore.value = true;
    await _get(_page + 1);
  }

  /// Newer rows and changes, without moving or emptying what is on the screen.
  /// A problem stays quiet: the next time may work.
  Future<void> refreshTop() async {
    if (loading.value || loadingMore.value) return;
    final request = _request;
    final reply = await fetch(1);
    if (_closed || request != _request || loadingMore.value || !reply.ok) {
      return;
    }
    final data = page(reply);
    final rows = asRows(data).map(parse).toList();
    total.value = asNumber(data['total']).toInt();
    problem.value = '';
    if (_page <= 1) {
      _page = 1;
      _lastPage = asNumber(data['last_page'] ?? 1).toInt();
      items.value = rows;
      return;
    }
    final fresh = {for (final row in rows) idOf(row)};
    items.value = [
      ...rows,
      ...items.where((item) => !fresh.contains(idOf(item))),
    ];
  }

  Future<void> _get(int wanted) async {
    final request = _request;
    final reply = await fetch(wanted);
    if (_closed || request != _request) return;
    loading.value = false;
    loadingMore.value = false;
    problem.value = reply.ok ? '' : reply.problem(failed);
    if (!reply.ok) {
      if (wanted == 1) items.clear();
      return;
    }
    final data = page(reply);
    _page = wanted;
    _lastPage = asNumber(data['last_page'] ?? 1).toInt();
    total.value = asNumber(data['total']).toInt();
    final rows = asRows(data).map(parse);
    if (wanted == 1) {
      items.value = rows.toList();
    } else {
      // A new row moves the others: show each only once.
      final shown = {for (final item in items) idOf(item)};
      items.addAll(rows.where((item) => shown.add(idOf(item))));
    }
  }
}

/// The rows, or why there are none, and what comes after the last one.
class PagedSliver<T> extends StatelessWidget {
  const PagedSliver(
    this.rows, {
    super.key,
    required this.empty,
    required this.builder,
  });

  final PagedRows<T> rows;
  final Widget Function() empty;
  final Widget Function(T item) builder;

  @override
  Widget build(BuildContext context) => Obx(() {
    final items = rows.items.toList();
    final loadingMore = rows.loadingMore.value;
    final problem = rows.problem.value;
    if (rows.loading.value) {
      return const SliverToBoxAdapter(child: HomeLoadingRows(height: 90));
    }
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: problem.isEmpty
            ? empty()
            : ProductMessage(problem, onRetry: rows.load),
      );
    }
    return SliverList.builder(
      itemCount: items.length + 1,
      itemBuilder: (_, index) {
        if (index < items.length) return builder(items[index]);
        if (loadingMore) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return problem.isEmpty
            ? const SizedBox(height: 10)
            : Center(child: HomeSmallButton('আরও দেখুন', onTap: rows.loadMore));
      },
    );
  });
}
