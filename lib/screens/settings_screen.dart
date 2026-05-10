import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/entry.dart';
import '../services/entries_repository.dart';
import '../services/export_service.dart';
import '../services/preferences_service.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? _language;
  bool _loading = true;
  bool _exporting = false;

  static const _languages = [
    (null, 'Auto-detect'),
    ('en', 'English'),
    ('hi', 'Hindi'),
    ('es', 'Spanish'),
    ('fr', 'French'),
    ('de', 'German'),
    ('ar', 'Arabic'),
    ('zh', 'Chinese'),
    ('ja', 'Japanese'),
    ('pt', 'Portuguese'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lang = await PreferencesService().getPreferredLanguage();
    if (mounted) setState(() {
      _language = lang;
      _loading = false;
    });
  }

  Future<void> _setLanguage(String? code) async {
    await PreferencesService().setPreferredLanguage(code);
    if (mounted) setState(() => _language = code);
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      final entries = await EntriesRepository().watch().first;
      if (entries.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: EchoColors.ink,
            content: Text("Nothing to export yet.",
                style: EchoType.serifBody(size: 14, color: EchoColors.paper)),
          ),
        );
        return;
      }
      await ExportService().exportAsText(entries);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: EchoColors.ink,
          content: Text("Export failed.",
              style: EchoType.serifBody(size: 14, color: EchoColors.paper)),
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EchoColors.paper,
        title: Text('Sign out?',
            style: EchoType.serifDisplay(size: 22, w: FontWeight.w500)),
        content: Text(
          "Your entries will stay safe in the cloud. Signing back in on this device starts a new local session.",
          style: EchoType.serifBody(size: 15, color: EchoColors.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('CANCEL',
                style: EchoType.monoLabel(size: 11, color: EchoColors.inkSoft)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('SIGN OUT',
                style: EchoType.monoLabel(size: 11, color: EchoColors.ochreDeep)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.popUntil(context, (r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(
                child: SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(EchoColors.ochre),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text('← back',
                            style: EchoType.monoLabel(
                                size: 13, color: EchoColors.ink)),
                      ),
                      Text('SETTINGS', style: EchoType.monoLabel()),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // Language section
                  Text('LANGUAGE', style: EchoType.monoLabel()),
                  const SizedBox(height: 12),
                  Text(
                    "Echo will transcribe your voice in this language. Auto-detect works, but a hint helps with similar-sounding scripts.",
                    style: EchoType.serifBody(size: 14, color: EchoColors.inkSoft),
                  ),
                  const SizedBox(height: 16),
                  ..._languages.map((entry) {
                    final code = entry.$1;
                    final label = entry.$2;
                    final selected = code == _language;
                    return InkWell(
                      onTap: () => _setLanguage(code),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: EchoColors.rule),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(label,
                                  style: EchoType.serifBody(size: 16)),
                            ),
                            if (selected)
                              Text('●',
                                  style: TextStyle(
                                      color: EchoColors.ochre, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 48),

                  // Export
                  Text('YOUR ENTRIES', style: EchoType.monoLabel()),
                  const SizedBox(height: 12),
                  Text(
                    "Your entries are yours. Download all of them as plain text, anytime.",
                    style: EchoType.serifBody(size: 14, color: EchoColors.inkSoft),
                  ),
                  const SizedBox(height: 16),
                  _SettingsButton(
                    label: _exporting ? 'EXPORTING…' : 'EXPORT AS TEXT',
                    onTap: _exporting ? null : _export,
                  ),

                ],
              ),
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _SettingsButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: disabled ? EchoColors.rule : EchoColors.ink),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Center(
          child: Text(label,
              style: EchoType.monoLabel(
                  size: 11,
                  color: disabled ? EchoColors.inkFaint : EchoColors.ink)),
        ),
      ),
    );
  }
}