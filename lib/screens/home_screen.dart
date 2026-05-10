import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/echo_observation.dart';
import '../models/entry.dart';
import '../services/entries_repository.dart';
import '../services/observations_repository.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/entry_card.dart';
import 'entry_screen.dart';
import 'recording_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<JournalEntry>>(
          stream: EntriesRepository().watch(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(EchoColors.ochre),
                  ),
                ),
              );
            }
            final entries = snap.data ?? const <JournalEntry>[];
            return Stack(
              children: [
                entries.isEmpty
                    ? const _EmptyState()
                    : _EntryList(entries: entries),
                const Positioned(
                  left: 0, right: 0, bottom: 28, child: _RecordCTA(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EntryList extends StatefulWidget {
  final List<JournalEntry> entries;
  const _EntryList({required this.entries});

  @override
  State<_EntryList> createState() => _EntryListState();
}

class _EntryListState extends State<_EntryList> {
  EchoObservation? _observation;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _maybeRefresh();
  }

  @override
  void didUpdateWidget(_EntryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If entry count changes meaningfully, re-check.
    if (oldWidget.entries.length != widget.entries.length) {
      _maybeRefresh();
    }
  }

  Future<void> _maybeRefresh() async {
    try {
      final obs =
          await ObservationsRepository().refreshIfNeeded(widget.entries);
      if (mounted) setState(() {
        _observation = obs;
        _checked = true;
      });
    } catch (_) {
      if (mounted) setState(() => _checked = true);
      // Silent fail — observation is non-critical.
    }
  }

  @override
  Widget build(BuildContext context) {
    final byDay = <String, List<JournalEntry>>{};
    for (final e in widget.entries) {
      final key = DateFormat('EEEE, MMMM d').format(e.createdAt).toUpperCase();
      byDay.putIfAbsent(key, () => []).add(e);
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          sliver:
              SliverToBoxAdapter(child: _Header(count: widget.entries.length)),
        ),
        if (_observation != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                _observation!.text,
                style: EchoType.serifItalic(size: 17, color: EchoColors.inkSoft),
              ),
            ),
          ),
        ...byDay.entries.expand((day) => [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: Text(day.key, style: EchoType.monoLabel()),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList.separated(
                  itemCount: day.value.length,
                  separatorBuilder: (_, __) =>
                      Container(height: 1, color: EchoColors.rule),
                  itemBuilder: (_, i) => EntryCard(
                    entry: day.value[i],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EntryScreen(entry: day.value[i]),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
        const SliverPadding(padding: EdgeInsets.only(bottom: 180)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(count: 0),
            const SizedBox(height: 80),
            Text(
              "Nothing yet.\nTap the button when you have a moment.",
              style: EchoType.serifItalic(size: 18),
            ),
          ],
        ),
      );
}

class _Header extends StatelessWidget {
  final int count;
  const _Header({required this.count});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('echo',
              style: EchoType.monoLabel(size: 14, color: EchoColors.ink)),
          Builder(builder: (context) {
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
              child: Row(
                children: [
                  Text('$count ${count == 1 ? "ENTRY" : "ENTRIES"}',
                      style: EchoType.monoLabel()),
                  const SizedBox(width: 16),
                  Text('SETTINGS',
                      style: EchoType.monoLabel(color: EchoColors.ink)),
                ],
              ),
            );
          }),
        ],
      );
}
class _RecordCTA extends StatelessWidget {
  const _RecordCTA();
  @override
  Widget build(BuildContext context) => Column(
        children: [
          GestureDetector(
            onTap: () async {
              final ok = await Permission.microphone.request();
              if (!ok.isGranted || !context.mounted) return;
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RecordingScreen()),
              );
            },
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: EchoColors.ochre,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text("WHAT'S ON YOUR MIND?", style: EchoType.monoLabel()),
        ],
      );
}