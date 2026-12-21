import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../rules.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

class QsCodeInput extends StatefulWidget {
  const QsCodeInput({
    super.key,
    required this.onChanged,
    this.onCompleted,
    this.initialValue = '',
    this.autofocus = false,
    this.hasError = false,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final String initialValue;
  final bool autofocus;
  final bool hasError;

  @override
  State<QsCodeInput> createState() => _QsCodeInputState();
}

class _QsCodeInputState extends State<QsCodeInput> with SingleTickerProviderStateMixin {
  late final TextEditingController _ctrl = TextEditingController(
    text: Rules.normalizeCode(widget.initialValue),
  );
  final _focus = FocusNode();
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  )..repeat(reverse: true);
  String _last = '';

  @override
  void initState() {
    super.initState();
    _last = _ctrl.text;
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _blink.dispose();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _handleText(String raw) {
    final normalized = Rules.normalizeCode(raw);
    if (_ctrl.text != normalized) {
      _ctrl.value = TextEditingValue(
        text: normalized,
        selection: TextSelection.collapsed(offset: normalized.length),
      );
    }
    if (normalized == _last) return;
    _last = normalized;
    setState(() {});
    widget.onChanged(normalized);
    if (normalized.length == Rules.codeLength) {
      widget.onCompleted?.call(normalized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final code = _ctrl.text;
    final focused = _focus.hasFocus;

    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hidden interactive input handling paste, backspace, and keyboard.
          Opacity(
            opacity: 0.01,
            child: SizedBox(
              height: 58,
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                autofocus: widget.autofocus,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [LengthLimitingTextInputFormatter(Rules.codeLength * 2)],
                onChanged: _handleText,
              ),
            ),
          ),
          IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(Rules.codeLength, (i) {
                final char = i < code.length ? code[i] : '';
                final active =
                    focused &&
                    (i == code.length ||
                        (code.length == Rules.codeLength && i == Rules.codeLength - 1));
                final borderColor = widget.hasError
                    ? c.beaconText
                    : active
                    ? c.beacon
                    : c.kraft;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: i == 0 ? 0 : QsSpace.xs,
                      right: i == Rules.codeLength - 1 ? 0 : QsSpace.xs,
                    ),
                    child: Container(
                      height: 58,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.sand,
                        borderRadius: BorderRadius.circular(QsRadii.small),
                        border: Border.all(
                          color: borderColor,
                          width: active || widget.hasError ? 2 : 1.5,
                        ),
                      ),
                      child: char.isNotEmpty
                          ? Text(char, style: QsType.display(32, weight: 900, color: c.bark))
                          : active
                          ? FadeTransition(
                              opacity: _blink,
                              child: Container(width: 2.5, height: 24, color: c.beacon),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
