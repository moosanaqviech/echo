import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class EntryScreen extends StatelessWidget {
  final JournalEntry entry;
  const EntryScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('h:mm a').format(entry.createdAt).toLowerCase();
    final date = DateFormat('EEEE, MMMM d').format(entry.createdAt).toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text('← all entries',
                          style: EchoType.monoLabel(size: 13, color: EchoColors.ink)),
                    ),
                    Text(date, style: EchoType.monoLabel()),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Text('${time.toUpperCase()}  ·  ${entry.readMinutes} MIN READ',
                    style: EchoType.monoLabel()),
              ),
            ),
            if (entry.caveatLine != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                sliver: SliverToBoxAdapter(
                  child: Text('"${entry.caveatLine}"',
                      style: EchoType.caveat(size: 22, color: EchoColors.ochreDeep)),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              sliver: SliverToBoxAdapter(
                child: Text(entry.title,
                    style: EchoType.serifDisplay(size: 26, w: FontWeight.w500)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              sliver: SliverToBoxAdapter(
                child: Text(entry.polishedBody,
                    style: EchoType.serifBody(size: 17)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: 6,
                  children: entry.tags
                      .map((t) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: EchoColors.chipBg,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(t.toUpperCase(), style: EchoType.monoLabel(size: 10)),
                          ))
                      .toList(),
                ),
              ),
            ),
            if (entry.echoNoticed != null) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                sliver: SliverToBoxAdapter(
                  child: Container(height: 1, color: EchoColors.rule),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                sliver: SliverToBoxAdapter(
                  child: Text('ECHO NOTICED', style: EchoType.monoLabel()),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                sliver: SliverToBoxAdapter(
                  child: Text(entry.echoNoticed!,
                      style: EchoType.serifItalic(size: 16, color: EchoColors.inkSoft)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}