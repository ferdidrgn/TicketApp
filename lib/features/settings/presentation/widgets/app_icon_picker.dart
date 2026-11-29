import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import 'preference_widgets.dart';

const _appIconChannel = MethodChannel('com.tiyatrol.app/icon');

/// Lets mobile users choose between the two bundled launcher icons.
class AppIconPicker extends StatefulWidget {
  const AppIconPicker({super.key});

  @override
  State<AppIconPicker> createState() => _AppIconPickerState();
}

class _AppIconPickerState extends State<AppIconPicker> {
  static const _variants = <({String id, String title, String asset})>[
    (
      id: 'classic',
      title: 'Bordo Maske',
      asset: 'assets/app_icons/tiatrol_mask_classic.png',
    ),
    (
      id: 'ribbon',
      title: 'Kırmızı Kurdele',
      asset: 'assets/app_icons/tiatrol_mask_ribbon.png',
    ),
  ];

  String _selected = 'classic';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _readCurrentIcon();
  }

  Future<void> _readCurrentIcon() async {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final current = await _appIconChannel.invokeMethod<String>('getIcon');
      if (mounted && _variants.any((variant) => variant.id == current)) {
        setState(() {
          _selected = current!;
          _loading = false;
        });
      } else if (mounted) {
        setState(() => _loading = false);
      }
    } on PlatformException {
      if (mounted) setState(() => _loading = false);
    } on MissingPluginException {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _select(final String id) async {
    if (id == _selected || _loading) return;
    setState(() => _loading = true);
    try {
      await _appIconChannel.invokeMethod<void>('setIcon', {'icon': id});
      if (!mounted) return;
      setState(() {
        _selected = id;
        _loading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error.message ??
            prefText(context, 'Uygulama simgesi değiştirilemedi.',
                'Could not change the app icon.')),
      ));
    } on MissingPluginException {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(final BuildContext context) {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PreferenceSectionTitle(
          prefText(context, 'Uygulama simgesi', 'App icon'),
          caption: prefText(context, 'Ana ekranda kullanacağın TiyatRol ikonunu seç.',
              'Choose the TiyatRol icon for your home screen.'),
        ),
        Semantics(
          label: prefText(context, 'Uygulama simgesi seçimi', 'Choose app icon'),
          child: Row(
            children: [
              for (final variant in _variants)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      onTap: () => _select(variant.id),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: _selected == variant.id
                                ? colors.primary
                                : colors.outlineVariant,
                            width: _selected == variant.id ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: Image.asset(variant.asset,
                                  width: 86, height: 86, fit: BoxFit.cover),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _selected == variant.id
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  size: 18,
                                  color: _selected == variant.id
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Flexible(
                                  child: Text(variant.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }
}
