import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/widgets.dart';
import '../auth/validators.dart';

class NewMeasurementScreen extends ConsumerStatefulWidget {
  const NewMeasurementScreen({super.key});

  @override
  ConsumerState<NewMeasurementScreen> createState() =>
      _NewMeasurementScreenState();
}

class _NewMeasurementScreenState extends ConsumerState<NewMeasurementScreen> {
  final _form = GlobalKey<FormState>();
  final _sys = TextEditingController();
  final _dia = TextEditingController();
  final _sugar = TextEditingController();
  final _temp = TextEditingController();
  final _hr = TextEditingController();
  String _sugarUnit = 'mmol/L';
  String _tempUnit = 'C';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_sys, _dia, _sugar, _temp, _hr]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) =>
      double.parse(c.text.trim().replaceAll(',', '.'));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final m = await ref
          .read(measurementRepositoryProvider)
          .create(
            NewMeasurement(
              systolic: _num(_sys).round(),
              diastolic: _num(_dia).round(),
              bloodSugar: _num(_sugar),
              sugarUnit: _sugarUnit,
              bodyTemp: _num(_temp),
              tempUnit: _tempUnit,
              heartRate: _num(_hr).round(),
            ),
          );
      invalidateMeasurements(ref);
      if (mounted) context.pushReplacement('/measurements/${m.id}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(ApiException.from(e).message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sugarRange = _sugarUnit == 'mmol/L' ? (3.0, 25.0) : (54.0, 450.0);
    final tempRange = _tempUnit == 'C' ? (35.0, 41.5) : (95.0, 106.7);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newMeasurement)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      fieldKey: const Key('systolic'),
                      controller: _sys,
                      label: l10n.systolic,
                      suffix: 'mmHg',
                      validator: (v) => validateIntRange(v, 70, 200, l10n),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _NumberField(
                      fieldKey: const Key('diastolic'),
                      controller: _dia,
                      label: l10n.diastolic,
                      suffix: 'mmHg',
                      validator: (v) {
                        final base = validateIntRange(v, 40, 130, l10n);
                        if (base != null) return base;
                        final s = int.tryParse(_sys.text.trim());
                        return (s != null && int.parse(v!.trim()) >= s)
                            ? l10n.diastolicLower
                            : null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _NumberField(
                fieldKey: const Key('sugar'),
                controller: _sugar,
                label: l10n.bloodSugar,
                decimal: true,
                validator: (v) =>
                    validateDoubleRange(v, sugarRange.$1, sugarRange.$2, l10n),
                unitPicker: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'mmol/L', label: Text('mmol/L')),
                    ButtonSegment(value: 'mg/dL', label: Text('mg/dL')),
                  ],
                  selected: {_sugarUnit},
                  onSelectionChanged: (s) =>
                      setState(() => _sugarUnit = s.first),
                ),
              ),
              const SizedBox(height: 16),
              _NumberField(
                fieldKey: const Key('temp'),
                controller: _temp,
                label: l10n.bodyTemp,
                decimal: true,
                validator: (v) =>
                    validateDoubleRange(v, tempRange.$1, tempRange.$2, l10n),
                unitPicker: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'C', label: Text('°C')),
                    ButtonSegment(value: 'F', label: Text('°F')),
                  ],
                  selected: {_tempUnit},
                  onSelectionChanged: (s) =>
                      setState(() => _tempUnit = s.first),
                ),
              ),
              const SizedBox(height: 16),
              _NumberField(
                fieldKey: const Key('heartRate'),
                controller: _hr,
                label: l10n.heartRate,
                suffix: l10n.bpmUnit,
                validator: (v) => validateIntRange(v, 40, 180, l10n),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('assess'),
                onPressed: _busy ? null : _submit,
                icon: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.analytics_outlined),
                label: Text(l10n.assess),
              ),
              const SizedBox(height: 16),
              const Disclaimer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.validator,
    this.suffix,
    this.decimal = false,
    this.unitPicker,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final bool decimal;
  final Widget? unitPicker;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: validator,
    );
    if (unitPicker == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [field, const SizedBox(height: 8), unitPicker!],
    );
  }
}
