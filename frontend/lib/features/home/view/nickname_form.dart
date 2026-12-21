import 'package:flutter/material.dart';

import '../../../core/rules.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';

/// "Maya" → "Maya 2", "Maya 2" → "Maya 3", never above [Rules.nicknameMax].
String suggestNickname(String taken) {
  var base = taken.trim();
  var number = 2;
  final match = RegExp(r'^(.+) (\d{1,3})$').firstMatch(base);
  if (match != null) {
    base = match.group(1)!;
    number = int.parse(match.group(2)!) + 1;
  }
  final suffix = ' $number';
  // Cut on graphemes so that a composed character is never split.
  final kept = StringBuffer();
  var length = suffix.runes.length;
  for (final char in base.characters) {
    length += char.runes.length;
    if (length > Rules.nicknameMax) break;
    kept.write(char);
  }
  final stem = kept.toString().trimRight();
  return stem.isEmpty ? suffix.trim() : '$stem$suffix';
}

/// Closes the sheet containing [context], and nothing else: the router may
/// already have removed it, or something may sit above it.
void closeOwnSheet(BuildContext context) {
  if (!context.mounted) return;
  final route = ModalRoute.of(context);
  if (route == null || !route.isActive) return;
  final navigator = Navigator.of(context);
  if (route.isCurrent) {
    navigator.pop();
  } else {
    navigator.removeRoute(route);
  }
}

/// Nickname field, submit button and every error of "create" and "join".
class NicknameForm extends StatefulWidget {
  const NicknameForm({
    super.key,
    required this.controller,
    required this.submitLabel,
    required this.submitIcon,
    required this.onSubmit,
    this.onBusyChanged,
    this.onSuccess,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String submitLabel;
  final IconData submitIcon;

  /// Throws [ApiException].
  final Future<void> Function(String nickname) onSubmit;
  final ValueChanged<bool>? onBusyChanged;
  final VoidCallback? onSuccess;
  final bool autofocus;

  @override
  State<NicknameForm> createState() => _NicknameFormState();
}

class _NicknameFormState extends State<NicknameForm> {
  bool _busy = false;
  bool _submitted = false;
  bool _canRetry = false;
  String? _fieldError;
  String? _suggestion;
  String? _generalError;

  void _setBusy(bool value) {
    setState(() => _busy = value);
    widget.onBusyChanged?.call(value);
  }

  void _onChanged(String value) => setState(() {
    final error = Rules.nicknameError(value);
    final tooLong = value.trim().runes.length > Rules.nicknameMax;
    _fieldError = _submitted || tooLong ? error : null;
    _suggestion = null;
    _generalError = null;
    _canRetry = false;
  });

  Future<void> _submit() async {
    if (_busy) return;
    final nickname = widget.controller.text.trim();
    final error = Rules.nicknameError(nickname);
    _submitted = true;
    setState(() {
      _fieldError = error;
      _suggestion = null;
      _generalError = null;
      _canRetry = false;
    });
    if (error != null) return;
    FocusScope.of(context).unfocus();
    _setBusy(true);
    ApiException? failure;
    try {
      await widget.onSubmit(nickname);
    } on ApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const ApiException(ApiErrorCode.unknown);
    }
    if (!mounted) return;
    _setBusy(false);
    if (failure == null) {
      widget.onSuccess?.call();
    } else {
      setState(() => _showFailure(failure!, nickname));
    }
  }

  void _showFailure(ApiException e, String nickname) {
    switch (e.code) {
      case ApiErrorCode.nicknameTaken:
        _fieldError = e.userMessage;
        _suggestion = suggestNickname(nickname);
      case ApiErrorCode.validationError when e.field == 'nickname':
        _fieldError = e.userMessage;
      default:
        _generalError = e.userMessage;
        _canRetry = e.isTransient || e.code == ApiErrorCode.unknown;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.controller,
          enabled: !_busy,
          autofocus: widget.autofocus,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.go,
          autocorrect: false,
          onChanged: _onChanged,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: context.l10n.nicknameLabel,
            errorText: _fieldError,
            errorMaxLines: 2,
          ),
        ),
        if (_suggestion case final suggestion?)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(QsSpace.minTap, QsSpace.minTap),
                foregroundColor: c.forest,
              ),
              onPressed: () {
                widget.controller.text = suggestion;
                _onChanged(suggestion);
              },
              child: Text(context.l10n.trySuggestion(suggestion)),
            ),
          ),
        if (_generalError case final message?) ...[
          const SizedBox(height: QsSpace.m),
          Semantics(
            liveRegion: true,
            child: Text(message, style: TextStyle(color: c.beaconText)),
          ),
        ],
        const SizedBox(height: QsSpace.l),
        QsPrimaryButton(
          label: _canRetry ? context.l10n.retry : widget.submitLabel,
          icon: widget.submitIcon,
          loading: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}
