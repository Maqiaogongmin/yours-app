part of 'yours_components.dart';

class YoursPageHeader extends StatelessWidget {
  const YoursPageHeader({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.yoursText(YoursTextRole.pageTitle)),
                if (subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(subtitle!, style: context.yoursText(YoursTextRole.bodyMuted)),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

class YoursSurfaceCard extends StatelessWidget {
  const YoursSurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.role = YoursSurfaceRole.card,
    this.padding,
    this.margin,
    this.shadow = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final YoursSurfaceRole role;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(context.yoursRadius(YoursRadiusRole.card));
    final content = Container(
      width: double.infinity,
      margin: margin,
      padding: padding ?? context.yoursPadding(YoursSpacingRole.cardPadding),
      decoration: BoxDecoration(
        color: context.yoursSurface(role),
        borderRadius: borderRadius,
        border: Border.all(color: context.yoursSurfaceBorder(role)),
        boxShadow: shadow ? context.yoursCardShadow : null,
      ),
      child: child,
    );
    if (onTap == null) {
      return content;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: borderRadius, onTap: onTap, child: content),
    );
  }
}

class YoursBrandMark extends StatelessWidget {
  const YoursBrandMark({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.yoursBrandMarkRadius(size)),
      child: Image.asset(
        'assets/images/yours-icon-512.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

class YoursPageScaffold extends StatelessWidget {
  const YoursPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.padding,
    this.isModal = false,
    this.actions = const [],
    this.scrollable = true,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final EdgeInsetsGeometry? padding;
  final bool isModal;
  final List<Widget> actions;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final l10n = MaterialLocalizations.of(context);
    final trailingWidgets = <Widget>[
      ...actions,
      if (primaryActionLabel != null)
        TextButton(
          onPressed: onPrimaryAction,
          child: Text(
            primaryActionLabel!,
            style: context.yoursText(YoursTextRole.button, tone: YoursTone.accent),
          ),
        ),
    ];
    return Scaffold(
      backgroundColor: context.yoursSurface(YoursSurfaceRole.page),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: isModal ? l10n.closeButtonTooltip : l10n.backButtonTooltip,
                    onPressed: onClose ?? () => Navigator.maybePop(context),
                    icon: Icon(
                      isModal ? Icons.close_rounded : Icons.chevron_left_rounded,
                      color: palette.fg,
                      size: isModal ? 24 : 28,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.yoursText(YoursTextRole.cardTitle),
                    ),
                  ),
                  if (trailingWidgets.isEmpty)
                    const SizedBox(width: 48)
                  else
                    Row(mainAxisSize: MainAxisSize.min, children: trailingWidgets),
                ],
              ),
            ),
            Expanded(
              child: scrollable
                  ? ListView(
                      padding: padding ?? context.yoursPadding(YoursSpacingRole.pageInset),
                      children: [child],
                    )
                  : child,
            ),
          ],
        ),
      ),
    );
  }
}

class YoursSheetShell extends StatelessWidget {
  const YoursSheetShell({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.showCloseButton = true,
    this.onClose,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool showCloseButton;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.yoursPalette;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final maxHeight = MediaQuery.sizeOf(context).height - viewInsets.bottom - 24;
    final sheetMaxHeight = maxHeight < 240 ? 240.0 : maxHeight;
    final resolvedTrailing = trailing ??
        (showCloseButton
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose ?? () => Navigator.maybePop(context),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, color: palette.muted),
              )
            : null);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: Container(
          margin: const EdgeInsets.all(12),
          constraints: BoxConstraints(maxHeight: sheetMaxHeight),
          padding: const EdgeInsets.only(left: 18, right: 18, top: 10, bottom: 18),
          decoration: BoxDecoration(
            color: context.yoursSurface(YoursSurfaceRole.elevated),
            borderRadius: BorderRadius.circular(context.yoursRadius(YoursRadiusRole.sheet)),
            border: Border.all(color: palette.border),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.yoursText(YoursTextRole.pageTitle).copyWith(fontSize: 22),
                      ),
                    ),
                    ?resolvedTrailing,
                  ],
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [child],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class YoursSectionHeader extends StatelessWidget {
  const YoursSectionHeader(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.yoursText(YoursTextRole.label),
      ),
    );
  }
}
