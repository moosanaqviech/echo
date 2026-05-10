import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';

class EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onTap;
  const EntryCard({super.key, required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('h:mm a').format(entry.createdAt).toLowerCase();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${time.toUpperCase()}  ·  ${entry.readMinutes} MIN READ',
                style: EchoType.monoLabel()),
            const SizedBox(height: 8),
            Text(entry.title,
                style: EchoType.serifDisplay(size: 20, w: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(
              entry.polishedBody,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: EchoType.serifBody(size: 15, color: EchoColors.inkSoft),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: entry.tags.map((t) => _Chip(t)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: EchoColors.chipBg,
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(label.toUpperCase(), style: EchoType.monoLabel(size: 10)),
      );
}