import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n_ext.dart';

/// Read-only text field that opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.initial,
    this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime first;
  final DateTime last;
  final DateTime? initial;
  final String? Function(DateTime?)? validator;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return FormField<DateTime>(
      initialValue: value,
      validator: validator,
      builder: (state) => InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            firstDate: first,
            lastDate: last,
            initialDate: value ?? initial ?? last,
          );
          if (picked != null) {
            state.didChange(picked);
            onChanged(picked);
          }
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: state.errorText,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(
            value == null
                ? context.l10n.pickDate
                : DateFormat.yMMMd(locale).format(value!),
          ),
        ),
      ),
    );
  }
}
