import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/models/session.dart';

class TeamList extends StatefulWidget {
  const TeamList({
    super.key,
    required this.players,
    required this.hostId,
    required this.myId,
    required this.onKick,
  });

  final List<Player> players;
  final String hostId;
  final String myId;

  /// Null when this phone is not the guide.
  final ValueChanged<Player>? onKick;

  @override
  State<TeamList> createState() => _TeamListState();
}

class _TeamListState extends State<TeamList> {
  /// Those already here when the screen opened do not animate.
  late final Set<String> _initial = {for (final p in widget.players) p.id};

  @override
  void initState() {
    super.initState();
    _initial;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final player in widget.players)
        _Entrance(
          key: ValueKey(player.id),
          animate: !_initial.contains(player.id),
          child: _row(player),
        ),
    ],
  );

  Widget _row(Player player) {
    final kick = widget.onKick;
    final canKick = kick != null && player.id != widget.myId;
    return QsPlayerRow(
      name: player.nickname,
      isHost: player.id == widget.hostId,
      connected: player.connected,
      isMe: player.id == widget.myId,
      onLongPress: canKick
          ? () {
              QsHaptics.medium();
              kick(player);
            }
          : null,
      trailing: canKick
          ? IconButton(
              constraints: const BoxConstraints.tightFor(
                width: QsSpace.minTap,
                height: QsSpace.minTap,
              ),
              tooltip: context.l10n.kickTooltip(player.nickname),
              icon: Icon(LucideIcons.userMinus, size: 20, color: context.qs.muted),
              onPressed: () => kick(player),
            )
          : null,
    );
  }
}

class _Entrance extends StatelessWidget {
  const _Entrance({super.key, required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate || MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 16 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}
