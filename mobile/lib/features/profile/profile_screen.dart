import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../shared/l10n_ext.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) _snack(ApiException.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _downloadReport() => _run(() async {
    final lang = Localizations.localeOf(context).languageCode;
    final bytes = await ref
        .read(measurementRepositoryProvider)
        .pdfReport(lang: lang);
    final file = XFile.fromData(
      Uint8List.fromList(bytes),
      mimeType: 'application/pdf',
      name: 'pregnancy-risk-report.pdf',
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        fileNameOverrides: ['pregnancy-risk-report.pdf'],
      ),
    );
  });

  Future<void> _import() => _run(() async {
    final l10n = context.l10n;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final result = await ref
        .read(measurementRepositoryProvider)
        .import(bytes, file.name);
    invalidateMeasurements(ref);
    _snack(
      [
        l10n.importDone(result.imported),
        if (result.errors.isNotEmpty) l10n.importErrors(result.errors.length),
      ].join(' · '),
    );
  });

  Future<void> _editPregnancy(DateTime? current) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 44 * 7)),
      lastDate: now,
      initialDate: current ?? now.subtract(const Duration(days: 70)),
    );
    if (picked == null || !mounted) return;
    final saved = context.l10n.saved;
    await _run(() async {
      await ref
          .read(sessionProvider.notifier)
          .updateProfile(pregnancyStart: picked);
      _snack(saved);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).value;
    final locale = Localizations.localeOf(context);
    if (user == null) return const SizedBox.shrink();
    final fmt = DateFormat.yMMMd(locale.toLanguageTag());
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabProfile),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: CircleAvatar(
              child: Text(user.fullName.characters.first.toUpperCase()),
            ),
            title: Text(user.fullName),
            subtitle: Text(user.email),
          ),
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: Text(l10n.birthDate),
            subtitle: Text(
              '${fmt.format(user.birthDate)} · ${l10n.age} ${user.age}',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.pregnant_woman),
            title: Text(l10n.editPregnancy),
            subtitle: Text(
              user.pregnancyStart == null
                  ? l10n.noPregnancyDate
                  : '${fmt.format(user.pregnancyStart!)} · '
                        '${l10n.pregnancyWeek(user.pregnancyWeek ?? 0)}',
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: _busy ? null : () => _editPregnancy(user.pregnancyStart),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l10n.report),
            subtitle: Text(l10n.reportHint),
            onTap: _busy ? null : _downloadReport,
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: Text(l10n.importData),
            subtitle: Text(l10n.importHint),
            onTap: _busy ? null : _import,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'tr', label: Text('TR')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) =>
                  ref.read(localeProvider.notifier).set(Locale(s.first)),
            ),
          ),
          ExpansionTile(
            leading: const Icon(Icons.psychology_outlined),
            title: Text(l10n.about),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [Text(l10n.aboutText)],
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l10n.logout),
            onTap: () => ref.read(sessionProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
