part of '../main.dart';

const night = Color(0xff10231f);
const nightSurface = Color(0xff1b342d);
const mint = Color(0xff8cddbb);

ThemeData museumTheme(bool dark) {
  final surface = dark ? night : paper;
  final foreground = dark ? const Color(0xffe5f2e9) : ink;
  final accent = dark ? mint : green;
  final panel = dark ? nightSurface : Colors.white;
  final border = dark ? const Color(0xff88a69a) : const Color(0xff65796f);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: green,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: accent,
        onPrimary: dark ? night : Colors.white,
        surface: surface,
        onSurface: foreground,
        surfaceContainerLow: panel,
        outline: border,
      );
  return ThemeData(
    useMaterial3: true,
    brightness: scheme.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: surface,
    dividerColor: border.withValues(alpha: .32),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: foreground,
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 64,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    textTheme: ThemeData(brightness: scheme.brightness).textTheme
        .apply(bodyColor: foreground, displayColor: foreground),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 56),
        textStyle: const TextStyle(
          fontFamily: 'serif',
          fontSize: 18,
          height: 1.25,
          fontWeight: FontWeight.bold,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 56),
        textStyle: const TextStyle(
          fontFamily: 'serif',
          fontSize: 18,
          height: 1.25,
          fontWeight: FontWeight.bold,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: BorderSide(color: accent, width: 1.4),
        foregroundColor: foreground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panel,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: border),
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accent, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
    ),
  );
}

Color museumAccent(BuildContext context) =>
    Theme.of(context).colorScheme.primary;
Color museumPanel(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerLow;

class _ArtworkReview extends StatelessWidget {
  final Work work;
  final Translate t;
  final _App app;
  String get lang => app.lang;
  const _ArtworkReview(this.work, this.t, this.app);

  @override
  Widget build(BuildContext context) {
    final accent = museumAccent(context);
    return Scaffold(
      appBar: AppBar(
        title: const _MuseumBrand(),
        actions: [_languageMenu(app)],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                heading(t('Eseri doğrula', 'Confirm artwork'), 30),
                gap,
                Text(
                  t('Aradığın eser bu mu?', 'Is this the artwork you meant?'),
                ),
                const SizedBox(height: 24),

                _Exhibit(work.image),
                gap,
                Center(
                  child: Text(
                    work.title(lang),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: "serif",
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  work.artist,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: accent, fontSize: 17),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.check),
                  label: Text(t('Evet, devam et', 'Yes, continue')),
                ),
                gap,
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(t('Hayır, tekrar seç', 'No, try another option')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _languageMenu(_App app) => PopupMenuButton<String>(
  tooltip: app.t('Dil', 'Language'),
  onSelected: app.language,
  itemBuilder: (_) => const [
    PopupMenuItem(value: 'tr', child: Text('Türkçe')),
    PopupMenuItem(value: 'en', child: Text('English')),
  ],
  child: ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
    child: Center(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          border: Border.all(color: app.dark ? mint : green),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              app.lang.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ),
    ),
  ),
);

class _MuseumBrand extends StatelessWidget {
  const _MuseumBrand();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => Semantics(
      header: true,
      label: 'SmartMuseum',
      excludeSemantics: true,
      child: Row(
        children: [
          if (c.maxWidth > 175 || c.maxWidth < 105)
            Icon(
              Icons.account_balance_outlined,
              color: museumAccent(context),
              size: 26,
            ),
          if (c.maxWidth >= 105) ...[
            if (c.maxWidth > 175) const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: heading('SmartMuseum', 22),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _Exhibit extends StatelessWidget {
  final String asset;
  final bool landscape;
  const _Exhibit(this.asset, {this.landscape = false});
  @override
  Widget build(BuildContext context) {
    final tall = MediaQuery.sizeOf(context).height;
    final art = Image.asset(
      asset,
      excludeFromSemantics: true,
      fit: landscape ? BoxFit.cover : BoxFit.contain,
      cacheWidth: 1080,
      errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined),
    );
    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: landscape ? 240 : (tall * .34).clamp(180, 340).toDouble(),
        ),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: const Color(0xff06432e),
          border: Border.all(color: const Color(0xff162c23), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x30081212),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: landscape ? AspectRatio(aspectRatio: 1.75, child: art) : art,
      ),
    );
  }
}
