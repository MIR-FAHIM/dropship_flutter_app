import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../common/bangla.dart';
import '../controller/home_dropshipper_controller.dart';
import '../model/reseller_journey.dart';

// Road geometry. Stations zig-zag between two rows.
const _step = 150.0;
const _pad = 78.0;
const _topY = 112.0;
const _bottomY = 214.0;
const _height = 316.0;
final _width = _pad * 2 + _step * (journeyStations.length - 1);

Offset _point(int index) =>
    Offset(_pad + index * _step, index.isEven ? _bottomY : _topY);

/// The road between two stations; [t] is 0..1 from [index] to the next.
Offset _roadPoint(int index, double t) {
  final a = _point(index);
  if (index >= journeyStations.length - 1) return a;
  final b = _point(index + 1);
  final mid = (a.dx + b.dx) / 2;
  final u = 1 - t;
  final p0 = u * u * u, p1 = 3 * u * u * t, p2 = 3 * u * t * t, p3 = t * t * t;
  return Offset(
    p0 * a.dx + p1 * mid + p2 * mid + p3 * b.dx,
    p0 * a.dy + p1 * a.dy + p2 * b.dy + p3 * b.dy,
  );
}

/// A game-style road: stations open at a number of delivered orders.
class ResellerJourneyCard extends GetView<HomeDropshipperController> {
  const ResellerJourneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF052E2B)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Obx(() {
        final progress = controller.progress;
        final loading = controller.journeyLoading.value;
        final chosen = controller.station.value ?? progress.suggested;
        final news = controller.newStation.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(progress, loading: loading),
            if (news != null)
              Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                decoration: BoxDecoration(
                  color: AppColors.golden.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.golden.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '🎉 নতুন স্টেশন আনলক! ${news.title}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => controller.newStation.value = null,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.golden,
                      ),
                      child: const Text('ঠিক আছে'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            _Road(
              // A new start position once the number has arrived.
              key: ValueKey('road-$loading-${progress.position}'),
              progress: progress,
              chosen: chosen,
              showRider: !loading,
              onSelect: (index) => controller.station.value = index,
            ),
            const SizedBox(height: 10),
            _StationDetails(
              station: journeyStations[chosen],
              index: chosen,
              progress: progress,
              onOpen: controller.root.open,
            ),
            if (controller.journeyFailed.value)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'ডেলিভারির সংখ্যা আনা যায়নি, কিছুক্ষণ পর আবার দেখুন।',
                  style: TextStyle(
                    color: AppColors.redTextColor,
                    fontSize: 12.5,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'শুধু সম্পূর্ণ ডেলিভারি হওয়া অর্ডার গণনা হয়। ☕ রেস্ট ও লার্ন '
              'স্টপগুলো সবসময় খোলা। পার্টনারশিপ, VIP প্যানেল ও ট্যুরের মতো '
              'পুরস্কার আনলক হলে আমাদের টিম আপনার সাথে যোগাযোগ করবে।',
              style: TextStyle(
                color: AppColors.homeTextColor3,
                fontSize: 11.5,
                height: 1.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.progress, {required this.loading});

  final JourneyProgress progress;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(
      color: AppColors.homeTextColor2,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🏅 রিসেলার জার্নি',
          style: TextStyle(
            color: AppColors.golden,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            text: 'লেভেল ${banglaDigits(progress.done)} ',
            children: [
              TextSpan(
                text:
                    '/ ${banglaDigits(JourneyProgress.milestones.length)} '
                    '· ${progress.current.short}',
                style: TextStyle(
                  color: AppColors.homeTextColor3,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            height: 1.4,
          ),
        ),
        Text(
          'প্রতিটি সফল ডেলিভারি আপনাকে পরের স্টেশনের দিকে এগিয়ে নেয়।',
          style: small.copyWith(fontWeight: FontWeight.w400, height: 1.5),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(
              'মোট ডেলিভারি ${loading ? '…' : banglaNumber(progress.delivered)}',
              style: small,
            ),
            if (!loading)
              Text(
                progress.next == null
                    ? 'জার্নি সম্পূর্ণ! 🏆'
                    : 'পরের স্টেশন: আর ${banglaNumber(progress.left)}টি',
                style: small.copyWith(color: AppColors.golden),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: math.max(0.02, progress.total),
            minHeight: 9,
            semanticsLabel: 'পুরো জার্নির অগ্রগতি',
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            color: AppColors.greenTextColor,
          ),
        ),
      ],
    );
  }
}

class _Road extends StatefulWidget {
  const _Road({
    super.key,
    required this.progress,
    required this.chosen,
    required this.showRider,
    required this.onSelect,
  });

  final JourneyProgress progress;
  final int chosen;
  final bool showRider;
  final ValueChanged<int> onSelect;

  @override
  State<_Road> createState() => _RoadState();
}

class _RoadState extends State<_Road> {
  final _scroll = ScrollController();

  // A bit past the station, so the rider never hides it or its label.
  Offset get _rider => _roadPoint(
    widget.progress.position,
    math.max(widget.progress.fraction, 0.3),
  );

  @override
  void initState() {
    super.initState();
    // Start with the rider in view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      _scroll.jumpTo(
        (_rider.dx - position.viewportDimension / 2).clamp(
          0,
          position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rider = _rider;
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _width,
        height: _height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _RoadPainter(widget.progress.total)),
            ),
            for (var i = 0; i < journeyStations.length; i++) ..._station(i),
            if (widget.showRider && widget.progress.next != null)
              Positioned(
                left: rider.dx - 30,
                top: rider.dy - 46,
                width: 60,
                child: IgnorePointer(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'আপনি',
                          style: TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Text('🛵', style: TextStyle(fontSize: 26)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _station(int index) {
    final station = journeyStations[index];
    final state = widget.progress.stateOf(index);
    final point = _point(index);
    final selected = index == widget.chosen;
    final locked = state == StationState.locked;
    const teal = Color(0xFF5EEAD4);
    const size = 56.0;

    final (fill, border, icon) = switch (state) {
      StationState.done => (station.color, Colors.white, Colors.white),
      StationState.next => (
        const Color(0xFF0F172A),
        AppColors.golden,
        AppColors.golden,
      ),
      StationState.locked => (
        const Color(0xFF1E293B),
        const Color(0xFF475569),
        const Color(0xFF64748B),
      ),
      StationState.rest => (const Color(0xFF042F2E), teal, teal),
    };
    final stateText = switch (state) {
      StationState.done => 'আনলক হয়েছে',
      StationState.next => 'পরের স্টেশন',
      StationState.locked => 'লক করা',
      StationState.rest => 'রেস্ট ও লার্ন, সবসময় খোলা',
    };
    final top = index.isOdd;

    return [
      Positioned(
        left: point.dx - 68,
        width: 136,
        top: top ? null : point.dy + size / 2 + 10,
        bottom: top ? _height - point.dy + size / 2 + 10 : null,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: Column(
              children: [
                Text(
                  station.rest
                      ? '☕ রেস্ট ও লার্ন'
                      : station.at == 0
                      ? 'শুরু'
                      : '${banglaNumber(station.at)} অর্ডার',
                  style: TextStyle(
                    color: station.rest
                        ? teal
                        : locked
                        ? const Color(0xFF64748B)
                        : AppColors.golden,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  station.short,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: locked ? AppColors.homeTextColor3 : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: point.dx - size / 2,
        top: point.dy - size / 2,
        child: Semantics(
          button: true,
          selected: selected,
          label: '${station.title} — $stateText',
          child: GestureDetector(
            onTap: () => widget.onSelect(index),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fill,
                    border: Border.all(
                      color: selected ? AppColors.golden : border,
                      width: selected ? 5 : 3.5,
                    ),
                    boxShadow: [
                      if (!locked)
                        BoxShadow(
                          color: border.withValues(alpha: 0.4),
                          blurRadius: 16,
                        ),
                    ],
                  ),
                  child: Icon(station.icon, color: icon, size: 26),
                ),
                if (state == StationState.done || locked)
                  Positioned(
                    right: -3,
                    top: -3,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: locked
                          ? const Color(0xFF334155)
                          : const Color(0xFF10B981),
                      child: Icon(
                        locked ? Icons.lock_rounded : Icons.check_rounded,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter(this.done);

  /// 0..1 of the road already travelled.
  final double done;

  @override
  void paint(Canvas canvas, Size size) {
    // Himalaya behind the Nepal station.
    final nepal = journeyStations.indexWhere((s) => s.id == 'nepal');
    canvas.save();
    canvas.translate(_point(nepal).dx - 150, _height - 120);
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(0, 120),
        Offset(70, 30),
        Offset(110, 75),
        Offset(160, 0),
        Offset(230, 90),
        Offset(270, 55),
        Offset(310, 120),
      ], true),
      Paint()..color = const Color(0x59A78BFA),
    );
    canvas.drawPath(
      Path()..addPolygon(const [
        Offset(160, 0),
        Offset(180, 28),
        Offset(168, 24),
        Offset(160, 36),
        Offset(150, 22),
        Offset(140, 26),
      ], true),
      Paint()..color = const Color(0x59FFFFFF),
    );
    canvas.restore();

    final road = Path()..moveTo(_point(0).dx, _point(0).dy);
    for (var i = 1; i < journeyStations.length; i++) {
      final a = _point(i - 1), b = _point(i);
      final mid = (a.dx + b.dx) / 2;
      road.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    canvas.drawPath(road, line(const Color(0xFF0F172A), 36));
    canvas.drawPath(road, line(const Color(0xFF334155), 28));

    final metric = road.computeMetrics().first;
    if (done > 0) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * done),
        line(Colors.white, 28)
          ..shader = const LinearGradient(
            colors: [Color(0xD934D399), Color(0xD9A3E635), Color(0xD9FBBF24)],
            stops: [0, 0.6, 1],
          ).createShader(Offset.zero & size),
      );
    }
    final dash = line(const Color(0xBFFFFFFF), 2.4)..strokeCap = StrokeCap.butt;
    for (double at = 0; at < metric.length; at += 24) {
      canvas.drawPath(metric.extractPath(at, at + 12), dash);
    }

    final end = _point(journeyStations.length - 1);
    TextPainter(
        text: const TextSpan(text: '🏁', style: TextStyle(fontSize: 24)),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(end.dx + 34, end.dy - 14));
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.done != done;
}

class _StationDetails extends StatelessWidget {
  const _StationDetails({
    required this.station,
    required this.index,
    required this.progress,
    required this.onOpen,
  });

  final JourneyStation station;
  final int index;
  final JourneyProgress progress;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final state = progress.stateOf(index);
    final done = state == StationState.done;
    const teal = Color(0xFF5EEAD4);
    final accent = station.rest ? teal : AppColors.golden;
    final (badge, badgeColor) = station.rest
        ? ('সবসময় খোলা', teal)
        : done
        ? ('✓ আনলক হয়েছে', AppColors.greenTextColor)
        : ('🔒 লক করা', AppColors.homeTextColor2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (station.rest ? teal : Colors.white).withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: state == StationState.locked
                      ? const Color(0xFF334155)
                      : station.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(station.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.rest
                          ? 'রেস্ট ও লার্ন স্টপ'
                          : 'স্টেশন · ${station.at == 0 ? 'শুরু' : '${banglaNumber(station.at)} অর্ডার'}',
                      style: TextStyle(
                        color: station.rest ? teal : AppColors.homeTextColor3,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      station.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      badge,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            station.meaning,
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            station.rest ? 'এখন যা করবেন' : 'যা পাবেন',
            style: TextStyle(
              color: accent,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          for (final task in station.tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onOpen(task.path),
                  child: Padding(
                    padding: const EdgeInsets.all(11),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.arrow_circle_right_outlined,
                          color: teal,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                ),
                              ),
                              if (task.hint case final String hint)
                                Text(
                                  hint,
                                  style: TextStyle(
                                    color: AppColors.homeTextColor3,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          for (final benefit in station.benefits)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 17,
                    color: done
                        ? AppColors.greenTextColor
                        : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      benefit,
                      style: TextStyle(
                        color: done ? Colors.white : AppColors.homeTextColor2,
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (!station.rest && !done) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress.towards(index),
                minHeight: 7,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                color: AppColors.golden,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'আর ${banglaNumber(math.max(0, station.at - progress.delivered))}টি '
              'সফল ডেলিভারি হলে আনলক হবে',
              style: TextStyle(
                color: AppColors.golden,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
