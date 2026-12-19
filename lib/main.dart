import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LightApp());
}

class LightTheme {
  const LightTheme({
    this.accent = 0xFF9DB8D0,
    this.background = 0xFF090D12,
    this.surface = 0xFF111A24,
    this.radius = 18,
    this.glass = true,
    this.animations = true,
    this.toolbarPosition = 'Top',
    this.tabPosition = 'Top',
    this.fontScale = 1,
    this.wallpaperPath = '',
    this.fontFamily = 'Roboto',
    this.desktopMode = false,
  });

  final int accent;
  final int background;
  final int surface;
  final double radius;
  final bool glass;
  final bool animations;
  final String toolbarPosition;
  final String tabPosition;
  final double fontScale;
  final String wallpaperPath;
  final String fontFamily;
  final bool desktopMode;

  LightTheme copyWith({
    int? accent, int? background, int? surface, double? radius,
    bool? glass, bool? animations, String? toolbarPosition,
    String? tabPosition, double? fontScale, String? wallpaperPath,
    String? fontFamily, bool? desktopMode,
  }) => LightTheme(
    accent: accent ?? this.accent,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    radius: radius ?? this.radius,
    glass: glass ?? this.glass,
    animations: animations ?? this.animations,
    toolbarPosition: toolbarPosition ?? this.toolbarPosition,
    tabPosition: tabPosition ?? this.tabPosition,
    fontScale: fontScale ?? this.fontScale,
    wallpaperPath: wallpaperPath ?? this.wallpaperPath,
    fontFamily: fontFamily ?? this.fontFamily,
    desktopMode: desktopMode ?? this.desktopMode,
  );
}

class LightApp extends StatefulWidget {
  const LightApp({super.key});

  @override
  State<LightApp> createState() => _LightAppState();
}

class _LightAppState extends State<LightApp> {
  LightTheme settings = const LightTheme();
  bool blockThirdPartyCookies = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      settings = LightTheme(
        accent: p.getInt('theme.accent') ?? settings.accent,
        background: p.getInt('theme.background') ?? settings.background,
        surface: p.getInt('theme.surface') ?? settings.surface,
        radius: p.getDouble('theme.radius') ?? settings.radius,
        glass: p.getBool('theme.glass') ?? settings.glass,
        animations: p.getBool('theme.animations') ?? settings.animations,
        toolbarPosition: p.getString('theme.toolbar') ?? settings.toolbarPosition,
        tabPosition: p.getString('theme.tabs') ?? settings.tabPosition,
        fontScale: p.getDouble('theme.fontScale') ?? settings.fontScale,
        wallpaperPath: p.getString('theme.wallpaperPath') ?? '',
        fontFamily: p.getString('theme.fontFamily') ?? 'Roboto',
        desktopMode: p.getBool('browser.desktopMode') ?? false,
      );
      blockThirdPartyCookies = p.getBool('privacy.blockThirdPartyCookies') ?? true;
    });
  }

  Future<void> _saveTheme(LightTheme value) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('theme.accent', value.accent);
    await p.setInt('theme.background', value.background);
    await p.setInt('theme.surface', value.surface);
    await p.setDouble('theme.radius', value.radius);
    await p.setBool('theme.glass', value.glass);
    await p.setBool('theme.animations', value.animations);
    await p.setString('theme.toolbar', value.toolbarPosition);
    await p.setString('theme.tabs', value.tabPosition);
    await p.setDouble('theme.fontScale', value.fontScale);
    await p.setString('theme.wallpaperPath', value.wallpaperPath);
    await p.setString('theme.fontFamily', value.fontFamily);
    await p.setBool('browser.desktopMode', value.desktopMode);
    if (mounted) setState(() => settings = value);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(settings.accent);
    return MaterialApp(
      title: 'LIGHT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Color(settings.background),
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
          surface: Color(settings.surface),
        ),
        useMaterial3: true,
        visualDensity: VisualDensity.standard,
        fontFamily: settings.fontFamily,
      ),
      home: BrowserHome(
        themeSettings: settings,
        onThemeChanged: _saveTheme,
        blockThirdPartyCookies: blockThirdPartyCookies,
        onBlockThirdPartyCookiesChanged: (v) async {
          final p = await SharedPreferences.getInstance();
          await p.setBool('privacy.blockThirdPartyCookies', v);
          if (mounted) setState(() => blockThirdPartyCookies = v);
        },
      ),
    );
  }
}

class BrowserHome extends StatefulWidget {
  const BrowserHome({
    super.key,
    required this.themeSettings,
    required this.onThemeChanged,
    required this.blockThirdPartyCookies,
    required this.onBlockThirdPartyCookiesChanged,
  });

  final LightTheme themeSettings;
  final ValueChanged<LightTheme> onThemeChanged;
  final bool blockThirdPartyCookies;
  final ValueChanged<bool> onBlockThirdPartyCookiesChanged;

  @override
  State<BrowserHome> createState() => _BrowserHomeState();
}

class _BrowserHomeState extends State<BrowserHome> {
  final address = TextEditingController();
  InAppWebViewController? browser;
  String? pageUrl;
  String? searchNotice;
  bool loading = false;
  double progress = 0;

  bool _looksLikeUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.hasScheme || (value.contains('.') && !value.contains(' ')));
  }

  Future<void> navigate([String? raw]) async {
    final value = (raw ?? address.text).trim();
    if (value.isEmpty) return;
    if (!_looksLikeUrl(value)) {
      setState(() {
        searchNotice = 'LIGHT Search is not connected to its own search index yet. '
            'We removed the DuckDuckGo fallback rather than silently sending your searches to another provider.';
        pageUrl = null;
      });
      return;
    }
    final uri = Uri.tryParse(value);
    final target = uri?.hasScheme == true ? value : 'https://$value';
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      searchNotice = null;
      pageUrl = target;
      address.text = target;
      loading = true;
      progress = 0;
    });
    await browser?.loadUrl(urlRequest: URLRequest(url: WebUri(target)));
  }

  Future<void> goBack() async {
    if (await browser?.canGoBack() ?? false) await browser?.goBack();
  }

  Future<void> goForward() async {
    if (await browser?.canGoForward() ?? false) await browser?.goForward();
  }

  void openThemes() {
    Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
      builder: (_) => ThemeStudio(
        initial: widget.themeSettings,
        onChanged: widget.onThemeChanged,
      ),
    ));
  }

  void openSettings() {
    Navigator.of(context, rootNavigator: true).push<void>(MaterialPageRoute<void>(
      builder: (_) => LightSettings(
        blockThirdPartyCookies: widget.blockThirdPartyCookies,
        onBlockThirdPartyCookiesChanged: widget.onBlockThirdPartyCookiesChanged,
        themeSettings: widget.themeSettings,
        onThemeChanged: widget.onThemeChanged,
      ),
    ));
  }

  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.themeSettings;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(t.surface),
        titleSpacing: 12,
        title: Row(
          children: [
            const Text('LIGHT', style: TextStyle(
              letterSpacing: 3, fontWeight: FontWeight.w800)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: address,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => navigate(),
                decoration: InputDecoration(
                  hintText: 'Search or enter address',
                  filled: true,
                  fillColor: Color(t.background).withValues(alpha: .92),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 11),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(t.radius),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Go',
                    onPressed: navigate,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Themes',
            onPressed: openThemes,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
        bottom: loading ? PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: LinearProgressIndicator(
            value: progress > 0 && progress < 1 ? progress : null,
            minHeight: 2,
          ),
        ) : null,
      ),
      body: pageUrl == null
          ? _HomeSurface(
              themeSettings: t,
              notice: searchNotice,
              onSearch: navigate,
              onThemes: openThemes,
              onSettings: openSettings,
              wallpaperPath: t.wallpaperPath,
            )
          : InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(pageUrl!)),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                supportZoom: true,
                builtInZoomControls: false,
                displayZoomControls: false,
                thirdPartyCookiesEnabled: !widget.blockThirdPartyCookies,
                useWideViewPort: t.desktopMode,
                loadWithOverviewMode: t.desktopMode,
                userAgent: t.desktopMode ? 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36' : null,
                mediaPlaybackRequiresUserGesture: true,
                allowsBackForwardNavigationGestures: true,
                useShouldOverrideUrlLoading: true,
              ),
              onWebViewCreated: (controller) => browser = controller,
              onLoadStart: (controller, url) {
                if (!mounted) return;
                setState(() {
                  loading = true;
                  address.text = url?.toString() ?? address.text;
                });
              },
              onLoadStop: (controller, url) {
                if (!mounted) return;
                setState(() {
                  loading = false;
                  progress = 1;
                  address.text = url?.toString() ?? address.text;
                });
              },
              onProgressChanged: (controller, value) {
                if (!mounted) return;
                setState(() {
                  progress = value / 100;
                  loading = value < 100;
                });
              },
              onReceivedError: (controller, request, error) {
                if (request.isForMainFrame == true && mounted) {
                  setState(() => loading = false);
                }
              },
            ),
      bottomNavigationBar: pageUrl == null ? null : SafeArea(
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: Color(t.surface),
            border: const Border(top: BorderSide(color: Color(0xFF263342))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(tooltip: 'Back', onPressed: goBack,
                icon: const Icon(Icons.arrow_back_rounded)),
              IconButton(tooltip: 'Forward', onPressed: goForward,
                icon: const Icon(Icons.arrow_forward_rounded)),
              IconButton(tooltip: 'Home', onPressed: () {
                setState(() { pageUrl = null; searchNotice = null; address.clear(); });
              }, icon: const Icon(Icons.home_outlined)),
              IconButton(tooltip: 'Reload', onPressed: () => browser?.reload(),
                icon: const Icon(Icons.refresh_rounded)),
              IconButton(tooltip: 'Find on page', onPressed: () async {
                await browser?.evaluateJavascript(
                  source: "window.find(prompt('Find text on this page') || '')");
              }, icon: const Icon(Icons.find_in_page_outlined)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSurface extends StatelessWidget {
  const _HomeSurface({
    required this.themeSettings,
    required this.notice,
    required this.onSearch,
    required this.onThemes,
    required this.onSettings,
    required this.wallpaperPath,
  });

  final LightTheme themeSettings;
  final String? notice;
  final ValueChanged<String> onSearch;
  final VoidCallback onThemes;
  final VoidCallback onSettings;
  final String wallpaperPath;

  @override
  Widget build(BuildContext context) {
    final t = themeSettings;
    final accent = Color(t.accent);
    return Stack(fit: StackFit.expand, children: [
      if (wallpaperPath.isNotEmpty && File(wallpaperPath).existsSync())
        Image.file(File(wallpaperPath), fit: BoxFit.cover),
      if (wallpaperPath.isNotEmpty)
        Container(color: Colors.black.withValues(alpha: .48)),
      Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('LIGHT', style: TextStyle(
                fontSize: 42, fontWeight: FontWeight.w900,
                letterSpacing: 12, color: accent)),
              const SizedBox(height: 8),
              Text('Your space on the web',
                style: TextStyle(color: Colors.white.withValues(alpha: .65))),
              const SizedBox(height: 30),
              if (notice != null) Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(t.surface),
                  borderRadius: BorderRadius.circular(t.radius),
                  border: Border.all(color: accent.withValues(alpha: .35)),
                ),
                child: Text(notice!, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  _HomeAction(icon: Icons.palette_outlined,
                    label: 'Theme Studio', onTap: onThemes),
                  _HomeAction(icon: Icons.tune_rounded,
                    label: 'Settings', onTap: onSettings),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    ]);
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

class LightSettings extends StatelessWidget {
  const LightSettings({
    super.key,
    required this.blockThirdPartyCookies,
    required this.onBlockThirdPartyCookiesChanged,
    required this.themeSettings,
    required this.onThemeChanged,
  });

  final bool blockThirdPartyCookies;
  final ValueChanged<bool> onBlockThirdPartyCookiesChanged;
  final LightTheme themeSettings;
  final ValueChanged<LightTheme> onThemeChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const _SectionTitle('SEARCH'),
          const ListTile(
            leading: Icon(Icons.search_rounded),
            title: Text('LIGHT Search'),
            subtitle: Text('Our independent search index is not connected yet. '
                'Typed searches are not sent to DuckDuckGo or another provider.'),
          ),
          const Divider(),
          const _SectionTitle('PRIVACY'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: blockThirdPartyCookies,
            onChanged: onBlockThirdPartyCookiesChanged,
            title: const Text('Block third-party cookies'),
            subtitle: const Text('Applied to newly opened pages.'),
          ),
          const Divider(),
          const _SectionTitle('BROWSING'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: themeSettings.desktopMode,
            onChanged: (v) => onThemeChanged(themeSettings.copyWith(desktopMode: v)),
            title: const Text('Desktop site mode'),
            subtitle: const Text('Requests desktop layouts on supported websites.'),
          ),
          const _SectionTitle('LEGAL'),
          ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: const Text('Privacy policy'), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalPage(title: 'Privacy policy', body: 'LIGHT stores browser settings and theme choices on this device. Websites you visit receive the network and browser information needed to serve their pages. LIGHT Search and account synchronization are not active in this build. No browsing history is sold. This development policy must be reviewed and updated before public release.')))),
          ListTile(leading: const Icon(Icons.gavel_outlined), title: const Text('Terms of use'), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LegalPage(title: 'Terms of use', body: 'LIGHT is a development browser. Features may be incomplete and compatibility is not guaranteed. You are responsible for complying with applicable laws and third-party website terms. Imported files and extensions are not automatically verified. These draft terms require review before public release.')))),
          const _SectionTitle('ABOUT'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('LIGHT Browser'),
            subtitle: Text('Early development build. Browser features are still being implemented.'),
          ),
        ],
      ),
    );
  }
}

class ThemeStudio extends StatefulWidget {
  const ThemeStudio({super.key, required this.initial, required this.onChanged});
  final LightTheme initial;
  final ValueChanged<LightTheme> onChanged;

  @override
  State<ThemeStudio> createState() => _ThemeStudioState();
}

class _ThemeStudioState extends State<ThemeStudio> {
  late LightTheme value;

  @override
  void initState() {
    super.initState();
    value = widget.initial;
  }

  void update(LightTheme next) {
    setState(() => value = next);
    widget.onChanged(next);
  }

  void preset(String name) {
    switch (name) {
      case 'Liquid glass':
        update(value.copyWith(accent: 0xFF9DB8D0, background: 0xFF080D14,
          surface: 0xAA172330, radius: 24, glass: true));
        break;
      case 'Midnight':
        update(value.copyWith(accent: 0xFF8FA8C4, background: 0xFF07090D,
          surface: 0xFF11151D, radius: 12, glass: false));
        break;
      case 'Frost':
        update(value.copyWith(accent: 0xFFB5D7E8, background: 0xFF101820,
          surface: 0xCC263747, radius: 20, glass: true));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(value.accent);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Studio'),
        actions: [
          TextButton(onPressed: () => update(const LightTheme()),
            child: const Text('Reset')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Color(value.surface),
              borderRadius: BorderRadius.circular(value.radius),
              border: Border.all(color: accent.withValues(alpha: .45)),
              boxShadow: value.glass ? [
                BoxShadow(color: accent.withValues(alpha: .12), blurRadius: 28)
              ] : [],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('LIGHT', style: TextStyle(color: accent,
                fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4)),
              const SizedBox(height: 12),
              Container(height: 42, decoration: BoxDecoration(
                color: Color(value.background),
                borderRadius: BorderRadius.circular(value.radius)),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: const Text('Address bar preview',
                  style: TextStyle(color: Colors.white70))),
              const SizedBox(height: 12),
              Row(children: [
                _previewDot(accent), _previewDot(Colors.white24),
                _previewDot(Colors.white12),
                const SizedBox(width: 8),
                const Text('Tabs • Toolbar • Panels'),
              ]),
            ]),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('START WITH A STYLE'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final name in ['Liquid glass', 'Midnight', 'Frost'])
              OutlinedButton(onPressed: () => preset(name), child: Text(name)),
          ]),
          const SizedBox(height: 18),
          const _SectionTitle('APPEARANCE'),
          _ColorChoice(label: 'Accent color', selected: value.accent,
            colors: const [0xFF9DB8D0, 0xFFB69AE8, 0xFF8EC9B5, 0xFFE0B18A, 0xFFE18FA8, 0xFFE5E5E5],
            onSelected: (c) => update(value.copyWith(accent: c))),
          _ColorChoice(label: 'Background', selected: value.background,
            colors: const [0xFF090D12, 0xFF101820, 0xFF171321, 0xFF211A18, 0xFF080808],
            onSelected: (c) => update(value.copyWith(background: c))),
          _ColorChoice(label: 'Panel color', selected: value.surface,
            colors: const [0xFF111A24, 0xFF202A38, 0xFF251F32, 0xFF29231F, 0xFF080808],
            onSelected: (c) => update(value.copyWith(surface: c))),
          _SliderSetting(title: 'Corner radius', value: value.radius,
            min: 0, max: 32, onChanged: (v) => update(value.copyWith(radius: v))),
          _ChoiceSetting(title: 'Interface font', value: value.fontFamily,
            options: const ['Roboto', 'serif', 'monospace'],
            onChanged: (v) => update(value.copyWith(fontFamily: v))),
          _SliderSetting(title: 'Font scale', value: value.fontScale,
            min: .85, max: 1.25, onChanged: (v) => update(value.copyWith(fontScale: v))),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: value.glass,
            onChanged: (v) => update(value.copyWith(glass: v)),
            title: const Text('Glass / transparency effect'),
            subtitle: const Text('Uses translucent panels where supported.'),
          ),
          const Divider(height: 28),
          const _SectionTitle('WALLPAPER'),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await FilePicker.platform.pickFiles(type: FileType.image);
              final path = picked?.files.single.path;
              if (path != null) update(value.copyWith(wallpaperPath: path));
            },
            icon: const Icon(Icons.wallpaper_outlined),
            label: const Text('Choose custom wallpaper'),
          ),
          if (value.wallpaperPath.isNotEmpty)
            TextButton(onPressed: () => update(value.copyWith(wallpaperPath: '')), child: const Text('Remove wallpaper')),
          const _SectionTitle('LAYOUT'),
          _ChoiceSetting(title: 'Toolbar position', value: value.toolbarPosition,
            options: const ['Top', 'Bottom', 'Left', 'Right'],
            onChanged: (v) => update(value.copyWith(toolbarPosition: v))),
          _ChoiceSetting(title: 'Tab position', value: value.tabPosition,
            options: const ['Top', 'Bottom', 'Left', 'Right', 'Hidden'],
            onChanged: (v) => update(value.copyWith(tabPosition: v))),
          const SizedBox(height: 16),
          const Text('Colors, panel surfaces, corner radius, font choice, wallpaper and the glass preview save automatically on this device. '
              'The full Linux-style editor for draggable panels, toolbar and tab placement, custom wallpapers, '
              'CSS-like styling, animations, and theme import/export is not implemented yet.',
            style: TextStyle(color: Colors.white60, height: 1.5)),
        ],
      ),
    );
  }

  Widget _previewDot(Color c) => Container(
    width: 12, height: 12, margin: const EdgeInsets.only(right: 5),
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 8),
    child: Text(text, style: const TextStyle(
      color: Colors.white54, fontSize: 11, letterSpacing: 1.7,
      fontWeight: FontWeight.w800)),
  );
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({required this.label, required this.selected,
    required this.colors, required this.onSelected});
  final String label;
  final int selected;
  final List<int> colors;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label),
      const SizedBox(height: 10),
      Wrap(spacing: 12, children: [
        for (final c in colors)
          InkWell(
            onTap: () => onSelected(c),
            customBorder: const CircleBorder(),
            child: Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: Color(c), shape: BoxShape.circle,
                border: Border.all(
                  color: selected == c ? Colors.white : Colors.white24,
                  width: selected == c ? 3 : 1),
              ),
            ),
          ),
      ]),
    ]),
  );
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({required this.title, required this.value,
    required this.min, required this.max, required this.onChanged});
  final String title;
  final double value, min, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(children: [Expanded(child: Text(title)),
        Text(value.toStringAsFixed(2), style: const TextStyle(color: Colors.white54))]),
      Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
    ],
  );
}

class _ChoiceSetting extends StatelessWidget {
  const _ChoiceSetting({required this.title, required this.value,
    required this.options, required this.onChanged});
  final String title, value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 6, children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option),
            selected: value == option,
            onSelected: (_) => onChanged(option),
          ),
      ]),
    ]),
  );
}


class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.title, required this.body});
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      Text('LIGHT • DEVELOPMENT BUILD', style: Theme.of(context).textTheme.labelSmall),
      const SizedBox(height: 18),
      Text(body, style: const TextStyle(height: 1.7, fontSize: 15)),
    ]),
  );
}
