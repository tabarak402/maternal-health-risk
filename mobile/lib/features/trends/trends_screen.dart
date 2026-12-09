import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/widgets.dart';

final _rangeProvider = NotifierProvider<_Range, int>(_Range.new);

class _Range extends Notifier<int> {
  @override
  int build() => 90;

  void set(int days) => state = days;
}

class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final days = ref.watch(_rangeProvider);
    final stats = ref.watch(statsProvider(days));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabTrends)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: [
              for (final d in [30, 90, 180])
                ButtonSegment(value: d, label: Text(l10n.days(d))),
            ],
            selected: {days},
            onSelectionChanged: (s) =>
                ref.read(_rangeProvider.notifier).set(s.first),
          ),
          stats.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => ErrorView(
              e,
              onRetry: () => ref.invalidate(statsProvider(days)),
            ),
            data: (s) => s.points.length < 2
                ? Padding(
                    padding: const EdgeInsets.all(48),
                    child: Text(
                      l10n.notEnoughData,
                      textAlign: TextAlign.center,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(l10n.bpChartTitle, subtitle: 'mmHg'),
                      SizedBox(height: 240, child: _BpChart(s.points)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        children: [
                          _Legend(AppColors.high, l10n.systolic),
                          _Legend(const Color(0xFF264653), l10n.diastolic),
                          _Legend(AppColors.mid, '140 / 90'),
                        ],
                      ),
                      SectionTitle(l10n.riskChartTitle),
                      SizedBox(height: 200, child: _RiskChart(s.points)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 14, height: 3, color: color),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

FlGridData _grid(BuildContext context, double interval) => FlGridData(
  drawVerticalLine: false,
  horizontalInterval: interval,
  getDrawingHorizontalLine: (_) => FlLine(
    color: Theme.of(context).colorScheme.outlineVariant,
    strokeWidth: 0.6,
  ),
);

double _x(DateTime d, DateTime origin) => d.difference(origin).inHours / 24;

FlTitlesData _titles(
  BuildContext context,
  DateTime origin,
  double maxX, {
  required double leftInterval,
  String Function(double)? left,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final interval = maxX <= 0 ? 1.0 : (maxX / 4).ceilToDouble();
  return FlTitlesData(
    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 40,
        interval: leftInterval,
        getTitlesWidget: (v, meta) => SideTitleWidget(
          meta: meta,
          child: Text(
            left?.call(v) ?? v.toInt().toString(),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: interval,
        reservedSize: 28,
        getTitlesWidget: (v, meta) => SideTitleWidget(
          meta: meta,
          child: Text(
            DateFormat.MMMd(locale)
                .format(origin.add(Duration(hours: (v * 24).round()))),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    ),
  );
}

class _BpChart extends StatelessWidget {
  const _BpChart(this.points);

  final List<StatsPoint> points;

  @override
  Widget build(BuildContext context) {
    final origin = points.first.measuredAt;
    final maxX = _x(points.last.measuredAt, origin);
    LineChartBarData line(Color c, int Function(StatsPoint) f) =>
        LineChartBarData(
          spots: [
            for (final p in points)
              FlSpot(_x(p.measuredAt, origin), f(p).toDouble()),
          ],
          color: c,
          barWidth: 2.5,
          isCurved: true,
          preventCurveOverShooting: true,
          dotData: FlDotData(
            getDotPainter: (spot, _, _, _) =>
                FlDotCirclePainter(radius: 2.5, color: c, strokeWidth: 0),
          ),
        );
    return LineChart(
      LineChartData(
        minY: 40,
        maxY: 180,
        minX: 0,
        maxX: maxX,
        gridData: _grid(context, 20),
        borderData: FlBorderData(show: false),
        titlesData: _titles(context, origin, maxX, leftInterval: 20),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 140,
              color: AppColors.mid,
              dashArray: [6, 4],
              strokeWidth: 1.2,
            ),
            HorizontalLine(
              y: 90,
              color: AppColors.mid,
              dashArray: [6, 4],
              strokeWidth: 1.2,
            ),
          ],
        ),
        lineBarsData: [
          line(AppColors.high, (p) => p.systolic),
          line(const Color(0xFF264653), (p) => p.diastolic),
        ],
      ),
    );
  }
}

class _RiskChart extends StatelessWidget {
  const _RiskChart(this.points);

  final List<StatsPoint> points;

  @override
  Widget build(BuildContext context) {
    final pts = points.where((p) => p.probHigh != null).toList();
    final origin = pts.first.measuredAt;
    final maxX = _x(pts.last.measuredAt, origin);
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 1,
        minX: 0,
        maxX: maxX,
        gridData: _grid(context, 0.25),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          context,
          origin,
          maxX,
          leftInterval: 0.25,
          left: (v) => '${(v * 100).round()}%',
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final p in pts)
                FlSpot(_x(p.measuredAt, origin), p.probHigh!),
            ],
            color: AppColors.high,
            barWidth: 2,
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.high.withValues(alpha: 0.12),
            ),
            dotData: FlDotData(
              getDotPainter: (spot, _, _, i) => FlDotCirclePainter(
                radius: 3.5,
                color: AppColors.risk(pts[i].riskLevel ?? RiskLevel.low),
                strokeWidth: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
