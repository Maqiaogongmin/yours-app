import 'package:flutter/material.dart';
import 'package:yours/redesign/design_system/yours_design_system.dart';
import 'package:yours/redesign/localization/generated_language_registry.dart';
import 'package:yours/redesign/localization/locale_controller.dart';
import 'package:yours/redesign/localization/localization.dart';
import 'package:yours/redesign/theme/redesign_theme.dart';
import 'package:yours/redesign/theme/theme_mode_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    this.themeController,
    this.localeController,
  });

  final YoursThemeModeController? themeController;
  final YoursLocaleController? localeController;

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = themeController ?? yoursThemeModeController;
    final resolvedLocale = localeController ?? yoursLocaleController;
    return YoursPageScaffold(
      title: context.l10n.settingsTitle,
      child: AnimatedBuilder(
        animation: Listenable.merge([resolvedTheme, resolvedLocale]),
        builder: (context, _) {
          return YoursListGroup(
            children: [
              _AppearanceSettingRow(controller: resolvedTheme),
              YoursProfileRow(
                key: const ValueKey('settings-language'),
                icon: Icons.translate_rounded,
                title: context.l10n.language,
                trailingValue: _currentLocaleLabel(context, resolvedLocale),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _LanguagePage(controller: resolvedLocale),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _currentLocaleLabel(
    BuildContext context,
    YoursLocaleController controller,
  ) {
    final tag = controller.locale?.toLanguageTag();
    if (tag == null) {
      return context.l10n.languageSystem;
    }
    for (final language in yoursSupportedLanguages) {
      if (language.locale.toLanguageTag() == tag) {
        return language.nativeName;
      }
    }
    return tag;
  }
}

class _AppearanceSettingRow extends StatelessWidget {
  const _AppearanceSettingRow({required this.controller});

  final YoursThemeModeController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final control = _AppearanceSegmentedControl(
      key: const ValueKey('settings-appearance-control'),
      mode: controller.mode,
      onChanged: controller.setMode,
    );

    return LayoutBuilder(
      key: const ValueKey('settings-appearance'),
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 290;
        if (compact) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: palette.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.dark_mode_outlined,
                        size: 20,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.l10n.appearanceTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .yoursText(YoursTextRole.cardTitle)
                            .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: control),
              ],
            ),
          );
        }
        return YoursProfileRow(
          icon: Icons.dark_mode_outlined,
          title: context.l10n.appearanceTitle,
          showChevron: false,
          trailing: control,
        );
      },
    );
  }
}

class _AppearanceSegmentedControl extends StatelessWidget {
  const _AppearanceSegmentedControl({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ThemeMode mode;
  final Future<void> Function(ThemeMode value) onChanged;

  static const _options = [
    ThemeMode.light,
    ThemeMode.dark,
    ThemeMode.system,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = context.l10n;
    final labels = [
      l10n.themeLight,
      l10n.themeDark,
      l10n.settingsAppearanceSystem,
    ];
    final selectedIndex = _options.indexOf(mode).clamp(0, _options.length - 1);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final alignX = -1.0 + selectedIndex * (2.0 / (_options.length - 1));

    return Semantics(
      label: l10n.appearanceTitle,
      child: Container(
        width: 162,
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: palette.bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: FractionallySizedBox(
                widthFactor: 1 / _options.length,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.elevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.border),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < _options.length; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selectedIndex,
                      label: labels[i],
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(_options[i]),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                labels[i],
                                maxLines: 1,
                                style: context
                                    .yoursText(YoursTextRole.label)
                                    .copyWith(
                                      fontSize: 12.5,
                                      fontWeight: i == selectedIndex
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: i == selectedIndex
                                          ? palette.fg
                                          : palette.muted,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePage extends StatelessWidget {
  const _LanguagePage({required this.controller});

  final YoursLocaleController controller;

  @override
  Widget build(BuildContext context) {
    return YoursPageScaffold(
      title: context.l10n.language,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final selected = controller.locale?.toLanguageTag() ?? 'system';
          return _ChoiceCard<String>(
            value: selected,
            onChanged: (value) {
              final locale = value == 'system'
                  ? null
                  : yoursSupportedLanguages
                        .singleWhere(
                          (language) => language.locale.toLanguageTag() == value,
                        )
                        .locale;
              return controller.setLocale(locale);
            },
            options: [
              ('system', context.l10n.languageSystem),
              for (final language in yoursSupportedLanguages)
                (language.locale.toLanguageTag(), language.nativeName),
            ],
          );
        },
      ),
    );
  }
}

class _ChoiceCard<T> extends StatelessWidget {
  const _ChoiceCard({
    required this.value,
    required this.onChanged,
    required this.options,
  });

  final T value;
  final Future<void> Function(T value) onChanged;
  final List<(T, String)> options;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    return YoursSurfaceCard(
      padding: EdgeInsets.zero,
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        child: Column(
          children: [
            for (var index = 0; index < options.length; index++) ...[
              RadioListTile<T>(
                value: options[index].$1,
                title: Text(
                  options[index].$2,
                  style: context.yoursText(YoursTextRole.body),
                ),
              ),
              if (index != options.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16, color: palette.border),
            ],
          ],
        ),
      ),
    );
  }
}
