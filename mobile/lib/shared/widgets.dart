import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'l10n_ext.dart';

class RiskBadge extends StatelessWidget {
  const RiskBadge(this.risk, {super.key, this.large = false});

  final RiskLevel risk;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.risk(risk);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 10,
        vertical: large ? 8 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        context.l10n.risk(risk),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: large ? 18 : 13,
        ),
      ),
    );
  }
}

/// Horizontal bars with the model's probability for each class.
class ProbabilityBars extends StatelessWidget {
  const ProbabilityBars(this.prediction, {super.key});

  final Prediction prediction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final r in RiskLevel.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 110, child: Text(l10n.risk(r))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: prediction.probOf(r),
                      minHeight: 12,
                      color: AppColors.risk(r),
                      backgroundColor: AppColors.risk(r)
                          .withValues(alpha: 0.12),
                    ),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    '${(prediction.probOf(r) * 100).round()}%',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Diverging bar chart of SHAP contributions: right = pushes towards the
/// predicted class, left = pushes away from it.
class ContributionChart extends StatelessWidget {
  const ContributionChart(this.prediction, {super.key});

  final Prediction prediction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = prediction.explanation;
    if (items.isEmpty) return const SizedBox.shrink();
    final maxAbs = items.map((c) => c.contribution.abs()).reduce(math.max);
    final color = AppColors.risk(prediction.riskLevel);
    final muted = Theme.of(context).colorScheme.outline;
    return Column(
      children: [
        for (final c in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.feature(c.feature),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_fmt(c.value)} ${l10n.featureUnit(c.feature)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final half = box.maxWidth / 2;
                      final w = maxAbs == 0
                          ? 0.0
                          : half * c.contribution.abs() / maxAbs;
                      final positive = c.contribution >= 0;
                      return SizedBox(
                        height: 14,
                        child: Stack(
                          children: [
                            Positioned(
                              left: half - 0.5,
                              top: 0,
                              bottom: 0,
                              child: Container(width: 1, color: muted),
                            ),
                            Positioned(
                              left: positive ? half : half - w,
                              top: 2,
                              bottom: 2,
                              child: Container(
                                width: math.max(w, 2),
                                decoration: BoxDecoration(
                                  color: positive
                                      ? color
                                      : muted.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    c.contribution >= 0 ? l10n.raises : l10n.lowers,
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
}

class AlertList extends StatelessWidget {
  const AlertList(this.alerts, {super.key});

  final List<RiskAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final a in alerts)
          Card(
            color: a.isCritical
                ? scheme.errorContainer
                : const Color(0xFFFFF4E5),
            child: ListTile(
              leading: Icon(
                a.isCritical ? Icons.error : Icons.warning_amber_rounded,
                color: a.isCritical ? scheme.error : AppColors.mid,
              ),
              title: Text(
                context.l10n.alert(a.code),
                style: TextStyle(
                  color: a.isCritical ? scheme.onErrorContainer : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline,
          size: 18,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.disclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {super.key, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(ApiException.from(error).message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) Text(subtitle!, style: t.bodySmall),
        ],
      ),
    );
  }
}
