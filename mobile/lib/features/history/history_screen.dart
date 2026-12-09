import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/widgets.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final history = ref.watch(historyProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabHistory)),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(e, onRetry: () => ref.invalidate(historyProvider)),
        data: (page) => page.items.isEmpty
            ? Center(child: Text(l10n.noMeasurements))
            : RefreshIndicator(
                onRefresh: () async => invalidateMeasurements(ref),
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: page.items.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 16),
                  itemBuilder: (context, i) => _HistoryTile(page.items[i]),
                ),
              ),
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile(this.m);

  final Measurement m;

  Future<bool> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.deleteTitle),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = m.prediction;
    return Dismissible(
      key: ValueKey(m.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline),
      ),
      confirmDismiss: (_) => _confirm(context),
      onDismissed: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        final text = context.l10n.deleted;
        try {
          await ref.read(measurementRepositoryProvider).delete(m.id);
          messenger.showSnackBar(SnackBar(content: Text(text)));
        } catch (e) {
          messenger.showSnackBar(
            SnackBar(content: Text(ApiException.from(e).message)),
          );
        }
        invalidateMeasurements(ref);
      },
      child: ListTile(
        onTap: () => context.push('/measurements/${m.id}'),
        title: Text(
          '${m.systolic}/${m.diastolic} mmHg · ${m.heartRate} ${context.l10n.bpmUnit}',
        ),
        subtitle: Text(
          '${DateFormat.yMMMd(locale).add_Hm().format(m.measuredAt)} · '
          '${m.bloodSugarMmol.toStringAsFixed(1)} mmol/L · ${m.bodyTempC.toStringAsFixed(1)} °C',
        ),
        trailing: p == null ? null : RiskBadge(p.riskLevel),
      ),
    );
  }
}
