import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'qs_avatar.dart';

class QsScoreRow extends StatelessWidget {
  const QsScoreRow({
    super.key,
    required this.rank,
    required this.name,
    required this.value,
    this.detail,
    this.highlight = false,
  });

  final int rank;
  final String name;
  final String value;
  final String? detail;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: QsSpace.m, vertical: QsSpace.s),
      decoration: BoxDecoration(
        color: highlight ? c.beacon.withValues(alpha: 0.14) : c.linen,
        borderRadius: BorderRadius.circular(QsRadii.small),
        border: Border.all(color: highlight ? c.beacon : c.kraft, width: highlight ? 1.5 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: QsType.display(22, weight: 800, color: highlight ? c.beaconText : c.muted),
            ),
          ),
          const SizedBox(width: QsSpace.s),
          QsAvatar(name: name, size: 34),
          const SizedBox(width: QsSpace.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                if (detail != null) Text(detail!, style: text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: QsSpace.s),
          Text(
            value.toUpperCase(),
            style: QsType.display(22, weight: 800, color: highlight ? c.beaconText : c.bark),
          ),
        ],
      ),
    );
  }
}
