import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/widgets/widgets.dart';
import '../../../data/api/api_error.dart';
import '../../../data/models/session.dart';
import '../../../data/models/settings.dart';
import '../../../logic/providers.dart';
import '../settings_draft.dart';
import 'setting_fields.dart';
import 'sheet_utils.dart';

/// Settings an older server may still describe but that the app no longer
/// offers: there is only one scoring mode ("Classement").
const hiddenSettingKeys = {'scoringMode', 'maxPoints'};

Future<void> showSettingsSheet(BuildContext context) =>
    showQsSheet<void>(context, builder: (_) => const SettingsSheet());

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(gameControllerProvider, (_, next) {
      if (next == null || next.phase != SessionPhase.lobby || !next.isHost) {
        closeOwnSheet(context);
      }
    });
    final schema = ref.watch(settingsSchemaProvider);
    final settings = ref.read(gameControllerProvider)?.settings ?? const Settings();
    if (schema.isLoading) return const _Placeholder();
    final data = schema.valueOrNull;
    if (data == null || schema.hasError) {
      return _Placeholder(onRetry: () => ref.invalidate(settingsSchemaProvider));
    }
    return _SettingsForm(schema: data, settings: settings);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(QsSpace.screen),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l10n.settingsTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: QsSpace.l),
        Text(
          onRetry == null
              ? context.l10n.loadingSettings
              : const ApiException(ApiErrorCode.network).userMessage,
        ),
        if (onRetry != null) ...[
          const SizedBox(height: QsSpace.l),
          QsSecondaryButton(
            label: context.l10n.retry,
            icon: LucideIcons.rotateCcw,
            loading: false,
            onPressed: onRetry,
          ),
        ],
      ],
    ),
  );
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.schema, required this.settings});

  final SettingsSchema schema;
  final Settings settings;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late final SettingsDraft _draft = SettingsDraft(widget.schema, widget.settings);
  final _keys = <String, GlobalKey>{};
  bool _saving = false;
  bool _canRetry = false;
  String? _errorField;
  String? _generalError;

  void _clearErrors() {
    _errorField = null;
    _generalError = null;
    _canRetry = false;
  }

  Future<void> _save() async {
    if (_saving || !_draft.isValid) return;
    final patch = _draft.patch();
    if (patch.isEmpty) return closeOwnSheet(context);
    final controller = ref.read(gameControllerProvider.notifier);
    FocusScope.of(context).unfocus();
    setState(() {
      _clearErrors();
      _saving = true;
    });
    ApiException? failure;
    try {
      await controller.updateSettings(patch);
    } on ApiException catch (e) {
      failure = e;
    } catch (_) {
      failure = const ApiException(ApiErrorCode.unknown);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure == null || failure.endsSession) return closeOwnSheet(context);
    _showFailure(failure);
    if (failure.code == ApiErrorCode.notHost || failure.code == ApiErrorCode.invalidState) {
      debugPrint('Settings: unexpected ${failure.code.wire} (requestId: ${failure.requestId})');
      try {
        await controller.refresh();
      } catch (_) {
        // The socket will bring the next snapshot.
      }
    }
  }

  void _showFailure(ApiException e) {
    final shown = widget.schema.settings.any((def) => def.key == e.field && _draft.isVisible(def));
    setState(() {
      if (e.code == ApiErrorCode.validationError && shown) {
        _errorField = e.field;
      } else {
        _generalError = e.userMessage;
        _canRetry = e.isTransient || e.code == ApiErrorCode.unknown;
      }
    });
    final field = _keys[_errorField]?.currentContext;
    if (field != null) {
      Scrollable.ensureVisible(
        field,
        alignment: 0.2,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.qs;
    final text = Theme.of(context).textTheme;
    final language = ref.watch(languageProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        final available = (media.size.height - media.viewInsets.bottom) * 0.85;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: constraints.hasBoundedHeight && constraints.maxHeight < available
                ? constraints.maxHeight
                : available,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: QsSpace.screen),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(context.l10n.settingsTitle, style: text.titleLarge),
                      const SizedBox(height: QsSpace.m),
                      Wrap(
                        spacing: QsSpace.s,
                        runSpacing: QsSpace.s,
                        children: [
                          for (final preset in widget.schema.presets)
                            ChoiceChip(
                              label: Text(
                                preset.label.of(language).isEmpty
                                    ? preset.id
                                    : preset.label.of(language),
                              ),
                              selected: _draft.preset?.id == preset.id,
                              showCheckmark: false,
                              selectedColor: c.forest,
                              backgroundColor: c.linen,
                              side: BorderSide(color: c.kraft, width: 1.5),
                              labelStyle: QsType.body(
                                14,
                                weight: 600,
                                color: _draft.preset?.id == preset.id ? c.linen : c.bark,
                              ),
                              tooltip: preset.description.of(language),
                              onSelected: _saving
                                  ? null
                                  : (_) => setState(() {
                                      _clearErrors();
                                      _draft.applyPreset(preset);
                                    }),
                            ),
                        ],
                      ),
                      const SizedBox(height: QsSpace.l),
                      AbsorbPointer(
                        absorbing: _saving,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final def in widget.schema.settings)
                              if (_draft.isVisible(def) && !hiddenSettingKeys.contains(def.key))
                                KeyedSubtree(
                                  key: _keys.putIfAbsent(def.key, GlobalKey.new),
                                  child: SettingField(
                                    def: def,
                                    value: _draft.value(def),
                                    language: language,
                                    error:
                                        _draft.error(def) ??
                                        (_errorField == def.key ? serverFieldMessage(def) : null),
                                    onChanged: (value) => setState(() {
                                      _clearErrors();
                                      _draft.set(def.key, value);
                                    }),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  QsSpace.screen,
                  QsSpace.m,
                  QsSpace.screen,
                  QsSpace.l,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_generalError case final message?) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(color: c.beaconText),
                        ),
                      ),
                      const SizedBox(height: QsSpace.s),
                    ],
                    QsPrimaryButton(
                      label: _canRetry ? context.l10n.retry : context.l10n.save,
                      loading: _saving,
                      onPressed: _draft.isValid ? _save : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
