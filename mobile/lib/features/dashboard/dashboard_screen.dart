import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).value;
    final history = ref.watch(historyProvider);
    final stats = ref.watch(statsProvider(30));
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/measure'),
        icon: const Icon(Icons.add),
        label: Text(l10n.newMeasurement),
      ),
      body: RefreshIndicator(
        onRefresh: () async => invalidateMeasurements(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (user != null) ...[
              Text(
                l10n.hello(user.fullName.split(' ').first),
                style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                user.pregnancyWeek != null
                    ? l10n.pregnancyWeek(user.pregnancyWeek!)
                    : l10n.noPregnancyDate,
              ),
              if (user.pregnancyWeek != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (user.pregnancyWeek! / 40).clamp(0, 1),
                    minHeight: 8,
                  ),
                ),
              ],
            ],
            SectionTitle(l10n.latestAssessment),
            history.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  ErrorView(e, onRetry: () => invalidateMeasurements(ref)),
              data: (page) => page.items.isEmpty
                  ? _EmptyCard()
                  : _LatestCard(page.items.first),
            ),
            SectionTitle(l10n.last30Days),
            stats.when(
              loading: () => const SizedBox(height: 80),
              error: (e, _) => const SizedBox.shrink(),
              data: (s) => _RiskSummary(s),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.monitor_heart_outlined, size: 40),
            const SizedBox(height: 8),
            Text(
              l10n.noMeasurements,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l10n.noMeasurementsHint, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LatestCard extends StatelessWidget {
  const _LatestCard(this.m);

  final Measurement m;

  @override
  Widget build(BuildContext context) {
    final p = m.prediction;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/measurements/${m.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (p != null) RiskBadge(p.riskLevel, large: true),
                  const Spacer(),
                  Text(DateFormat.MMMd(locale).add_Hm().format(m.measuredAt)),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _Metric(
                    context.l10n.bpChartTitle,
                    '${m.systolic}/${m.diastolic}',
                    'mmHg',
                  ),
                  _Metric(
                    context.l10n.bloodSugar,
                    m.bloodSugarMmol.toStringAsFixed(1),
                    'mmol/L',
                  ),
                  _Metric(
                    context.l10n.bodyTemp,
                    m.bodyTempC.toStringAsFixed(1),
                    '°C',
                  ),
                  _Metric(
                    context.l10n.heartRate,
                    '${m.heartRate}',
                    context.l10n.bpmUnit,
                  ),
                ],
              ),
              if (p != null && p.alerts.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.mid,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(context.l10n.alert(p.alerts.first.code)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.unit);

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.bodySmall),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: value,
                style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ' $unit', style: t.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _RiskSummary extends StatelessWidget {
  const _RiskSummary(this.s);

  final Stats s;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = s.count == 0 ? 1 : s.count;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.measurementsCount(s.count)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    for (final r in RiskLevel.values)
                      if ((s.byRisk[r.name] ?? 0) > 0)
                        Expanded(
                          flex: s.byRisk[r.name]!,
                          child: Container(color: AppColors.risk(r)),
                        ),
                    if (s.count == 0)
                      Expanded(
                        child: Container(color: Theme.of(context).dividerColor),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: [
                for (final r in RiskLevel.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.risk(r),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${l10n.risk(r)}: ${s.byRisk[r.name] ?? 0} '
                        '(${((s.byRisk[r.name] ?? 0) * 100 / total).round()}%)',
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
