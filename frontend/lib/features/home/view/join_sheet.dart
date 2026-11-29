import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/rules.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../logic/providers.dart';
import 'nickname_form.dart';

Future<void> showJoinSheet(BuildContext context, {String? initialCode}) => showQsSheet<void>(
  context,
  builder: (_) => JoinSheet(initialCode: initialCode),
);

/// Null when the expedition can be joined.
String? notJoinableReason(SessionPreview p) {
  if (p.joinable) return null;
  final code = switch (p.state) {
    SessionPhase.finished => ApiErrorCode.sessionFinished,
    SessionPhase.closed => ApiErrorCode.sessionNotFound,
    _ when p.playerCount >= p.maxPlayers => ApiErrorCode.sessionFull,
    _ => ApiErrorCode.gameInProgress,
  };
  return ApiException(code).userMessage;
}

class JoinSheet extends ConsumerStatefulWidget {
  const JoinSheet({super.key, this.initialCode});

  final String? initialCode;

  @override
  ConsumerState<JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends ConsumerState<JoinSheet> {
  static const _debounceDelay = Duration(milliseconds: 250);

  final _nickname = TextEditingController();
  late final String _initial = Rules.normalizeCode(widget.initialCode ?? '');
  late String _code = _initial;
  Timer? _debounce;

  /// Identifies the latest lookup; answers to older ones are dropped.
  int _lookup = 0;
  bool _loading = false;
  bool _busy = false;
  SessionPreview? _preview;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    if (Rules.isValidCode(_code)) {
      _loading = true;
      _debounce = Timer(_debounceDelay, _load);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nickname.dispose();
    super.dispose();
  }

  void _onCode(String raw) {
    final code = Rules.normalizeCode(raw);
    if (code == _code) return;
    _debounce?.cancel();
    _lookup++;
    final complete = Rules.isValidCode(code);
    setState(() {
      _code = code;
      _preview = null;
      _error = null;
      _loading = complete;
    });
    if (complete) _debounce = Timer(_debounceDelay, _load);
  }

  Future<void> _load({bool rateLimitRetry = true}) async {
    final lookup = ++_lookup;
    final code = _code;
    setState(() {
      _loading = true;
      _error = null;
    });
    SessionPreview? preview;
    ApiException? error;
    try {
      preview = await ref.read(sessionControllerProvider.notifier).preview(code);
    } on ApiException catch (e) {
      error = e;
    } catch (_) {
      error = const ApiException(ApiErrorCode.unknown);
    }
    if (!mounted || lookup != _lookup) return;
    if (error?.code == ApiErrorCode.rateLimited && rateLimitRetry) {
      _debounce = Timer(
        error!.retryAfter ?? const Duration(seconds: 2),
        () => _load(rateLimitRetry: false),
      );
      return;
    }
    setState(() {
      _loading = false;
      _preview = preview;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    ref.listen(sessionControllerProvider, (_, session) {
      if (session != null) closeOwnSheet(context);
    });
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        QsSpace.screen,
        QsSpace.s,
        QsSpace.screen,
        QsSpace.screen,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('REJOINDRE UNE ÉQUIPE', style: text.titleLarge),
          const SizedBox(height: QsSpace.xs),
          Text(
            "Entre le code de l'expédition.",
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: QsSpace.l),
          AbsorbPointer(
            absorbing: _busy,
            child: QsCodeInput(
              initialValue: _initial,
              autofocus: !Rules.isValidCode(_initial),
              hasError: _error != null || (_preview != null && !_preview!.joinable),
              onChanged: _onCode,
            ),
          ),
          const SizedBox(height: QsSpace.l),
          ..._result(context),
        ],
      ),
    );
  }

  List<Widget> _result(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    if (_loading) {
      return [
        Semantics(
          liveRegion: true,
          child: Text(
            "Recherche de l'expédition…",
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: c.muted),
          ),
        ),
      ];
    }
    if (_error case final error?) {
      return [
        _Message(error.userMessage),
        if (!error.endsSession) ...[
          const SizedBox(height: QsSpace.m),
          QsSecondaryButton(
            label: 'Réessayer',
            icon: LucideIcons.rotateCcw,
            loading: false,
            onPressed: _load,
          ),
        ],
      ];
    }
    final preview = _preview;
    if (preview == null) return const [];
    final reason = notJoinableReason(preview);
    return [
      Text(
        'Expédition de ${preview.hostNickname} · ${preview.playerCount}/${preview.maxPlayers}',
        textAlign: TextAlign.center,
        style: text.titleMedium,
      ),
      const SizedBox(height: QsSpace.l),
      if (reason != null)
        _Message(reason)
      else
        NicknameForm(
          key: ValueKey(preview.code),
          controller: _nickname,
          autofocus: true,
          submitLabel: "Rejoindre l'équipe",
          submitIcon: LucideIcons.users,
          onBusyChanged: (busy) => setState(() => _busy = busy),
          onSubmit: (nickname) =>
              ref.read(sessionControllerProvider.notifier).join(_code, nickname),
          onSuccess: () => closeOwnSheet(context),
        ),
    ];
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.qs.beaconText),
    ),
  );
}
