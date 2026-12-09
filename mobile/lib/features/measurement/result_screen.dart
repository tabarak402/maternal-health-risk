import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/widgets.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(measurementProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.result)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          e,
          onRetry: () => ref.invalidate(measurementProvider(id)),
        ),
        data: (m) => _ResultBody(m),
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody(this.m);

  final Measurement m;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = m.prediction!;
    final color = AppColors.risk(p.riskLevel);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: color.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  switch (p.riskLevel) {
                    RiskLevel.low => Icons.check_circle_rounded,
                    RiskLevel.mid => Icons.error_outline_rounded,
                    RiskLevel.high => Icons.warning_rounded,
                  },
                  color: color,
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.risk(p.riskLevel),
                  key: const Key('riskLevel'),
                  style: t.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(DateFormat.yMMMd(locale).add_Hm().format(m.measuredAt)),
                const SizedBox(height: 4),
                Text(
                  '${m.systolic}/${m.diastolic} mmHg · ${m.bloodSugarMmol.toStringAsFixed(1)} '
                  'mmol/L · ${m.bodyTempC.toStringAsFixed(1)} °C · ${m.heartRate} ${l10n.bpmUnit}',
                  textAlign: TextAlign.center,
                  style: t.bodySmall,
                ),
              ],
            ),
          ),
        ),
        if (p.alerts.isNotEmpty) ...[
          SectionTitle(l10n.alerts),
          AlertList(p.alerts),
        ],
        SectionTitle(l10n.probabilities),
        ProbabilityBars(p),
        if (p.explanation.isNotEmpty) ...[
          SectionTitle(
            l10n.whyTitle,
            subtitle: l10n.whySubtitle(l10n.risk(p.riskLevel)),
          ),
          ContributionChart(p),
        ],
        const SizedBox(height: 24),
        const Disclaimer(),
        const SizedBox(height: 8),
        Text(
          l10n.modelInfo(p.modelName.toUpperCase(), p.modelVersion),
          style: t.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
