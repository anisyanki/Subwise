import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../src/csv_io.dart';
import '../src/l10n.dart';
import '../src/money.dart';
import '../src/state.dart';
import '../src/theme.dart';

class SettingsPage extends StatelessWidget {
  final AppState state;
  const SettingsPage({super.key, required this.state});

  Future<void> _exportCsv(BuildContext context) async {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/subwise_export.csv');
    await f.writeAsString(CsvIO.export(state.subs));
    await SharePlus.instance.share(ShareParams(
      files: [XFile(f.path)],
      subject: 'Subwise export',
    ));
  }

  Future<void> _importCsv(BuildContext context) async {
    final s = L10n.of(context);
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;
      final bytes = picked.files.first.bytes;
      if (bytes == null) return;
      final text = String.fromCharCodes(bytes);
      final imported = CsvIO.importCsv(text, nowMs: DateTime.now().millisecondsSinceEpoch);
      await state.importSubs(imported);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${s.t('importOk')}: ${imported.length}')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${s.t('importFail')}: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = L10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('tabSettings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.payments_outlined, color: SubwiseTheme.midnight),
                title: Text(s.t('defaultCurrency'), style: SubwiseTheme.text(context, s.t('defaultCurrency'), weight: FontWeight.w600, size: 14)),
                trailing: DropdownButton<String>(
                  value: kCurrencies.containsKey(state.defaultCurrency) ? state.defaultCurrency : 'USD',
                  underline: const SizedBox.shrink(),
                  items: kCurrencies.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => state.setDefaultCurrency(v ?? 'USD'),
                ),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.language_rounded, color: SubwiseTheme.midnight),
                title: Text(s.t('language'), style: SubwiseTheme.text(context, s.t('language'), weight: FontWeight.w600, size: 14)),
                trailing: DropdownButton<String>(
                  value: state.localeCode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(value: '', child: Text(s.t('systemDefault'))),
                    const DropdownMenuItem(value: 'en', child: Text('English')),
                    const DropdownMenuItem(value: 'ar', child: Text('العربية')),
                    const DropdownMenuItem(value: 'fr', child: Text('Français')),
                  ],
                  onChanged: (v) => state.setLocaleCode(v ?? ''),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_outlined, color: SubwiseTheme.midnight),
              title: Text(s.t('notifications'), style: SubwiseTheme.text(context, s.t('notifications'), weight: FontWeight.w600, size: 14)),
              subtitle: Text(
                state.exactAlarms ? s.t('exactAlarmsOn') : s.t('exactAlarmsOff'),
                style: SubwiseTheme.text(context, 'x', size: 12,
                    color: state.exactAlarms ? SubwiseTheme.good : SubwiseTheme.warn),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.upload_file_rounded, color: SubwiseTheme.midnight),
                title: Text(s.t('exportCsv'), style: SubwiseTheme.text(context, s.t('exportCsv'), weight: FontWeight.w600, size: 14)),
                onTap: () => _exportCsv(context),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(Icons.download_rounded, color: SubwiseTheme.midnight),
                title: Text(s.t('importCsv'), style: SubwiseTheme.text(context, s.t('importCsv'), weight: FontWeight.w600, size: 14)),
                subtitle: Text(s.t('csvHint'), maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: SubwiseTheme.text(context, 'x', size: 11, color: SubwiseTheme.inkSoft)),
                onTap: () => _importCsv(context),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.lock_outline_rounded, size: 18, color: SubwiseTheme.midnight),
                  const SizedBox(width: 8),
                  Text(s.t('privacyTitle'),
                      style: SubwiseTheme.text(context, s.t('privacyTitle'), size: 14, weight: FontWeight.w700)),
                ]),
                const SizedBox(height: 8),
                Text(s.t('privacyBody'),
                    style: SubwiseTheme.text(context, s.t('privacyBody'), size: 13, color: SubwiseTheme.inkSoft, height: 1.5)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('${s.t('version')} 0.1.0',
                style: SubwiseTheme.text(context, '0.1.0', size: 12, color: SubwiseTheme.inkSoft)),
          ),
        ],
      ),
    );
  }
}
