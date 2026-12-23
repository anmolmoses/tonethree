import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/variations.dart';
import '../theme.dart';

class VariationTabs extends StatefulWidget {
  const VariationTabs({required this.variations, super.key});

  final Variations variations;

  @override
  State<VariationTabs> createState() => _VariationTabsState();
}

class _VariationTabsState extends State<VariationTabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const labels = ['Natural', 'Personal', 'Viral'];
    final text = widget.variations.valueAt(_index);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<int>(
          segments: [
            for (var i = 0; i < labels.length; i++)
              ButtonSegment(value: i, label: Text(labels[i])),
          ],
          selected: {_index},
          onSelectionChanged: (value) => setState(() => _index = value.first),
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? toneThreeSurfaceHigh
                  : toneThreeBackground,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          constraints: const BoxConstraints(minHeight: 150),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: toneThreeSurfaceHigh,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: toneThreeBorder),
          ),
          child: SelectableText(text, style: const TextStyle(height: 1.55)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Copied')));
                  }
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    SharePlus.instance.share(ShareParams(text: text)),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
