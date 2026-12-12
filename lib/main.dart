import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LightApp());
}

class LightApp extends StatelessWidget {
  const LightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LIGHT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090D12),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9DB8D0),
          brightness: Brightness.dark,
          surface: const Color(0xFF111923),
        ),
        useMaterial3: true,
      ),
      home: const BrowserHome(),
    );
  }
}

class BrowserHome extends StatefulWidget {
  const BrowserHome({super.key});

  @override
  State<BrowserHome> createState() => _BrowserHomeState();
}

class _BrowserHomeState extends State<BrowserHome> {
  final TextEditingController address = TextEditingController();
  final FocusNode addressFocus = FocusNode();
  InAppWebViewController? browser;
  bool loading = false;
  double progress = 0;
  String currentUrl = 'https://duckduckgo.com';

  Future<void> navigate([String? raw]) async {
    final value = (raw ?? address.text).trim();
    if (value.isEmpty) return;
    final uri = Uri.tryParse(value);
    final looksLikeUrl = uri != null &&
        (uri.hasScheme || (value.contains('.') && !value.contains(' ')));
    final target = looksLikeUrl
        ? (uri!.hasScheme ? value : 'https://$value')
        : 'https://duckduckgo.com/?q=${Uri.encodeQueryComponent(value)}';
    address.text = target;
    addressFocus.unfocus();
    await browser?.loadUrl(urlRequest: URLRequest(url: WebUri(target)));
  }

  Future<void> goBack() async {
    if (await browser?.canGoBack() ?? false) await browser?.goBack();
  }

  Future<void> goForward() async {
    if (await browser?.canGoForward() ?? false) await browser?.goForward();
  }

  @override
  void dispose() {
    address.dispose();
    addressFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.control, includeRepeats: false):
            const _FocusAddressIntent(),
        const SingleActivator(LogicalKeyboardKey.alt, includeRepeats: false):
            const _GoBackIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _FocusAddressIntent: CallbackAction<_FocusAddressIntent>(
            onInvoke: (_) {
              addressFocus.requestFocus();
              address.selection = TextSelection(
                baseOffset: 0,
                extentOffset: address.text.length,
              );
              return null;
            },
          ),
          _GoBackIntent: CallbackAction<_GoBackIntent>(
            onInvoke: (_) {
              goBack();
              return null;
            },
          ),
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0D141D),
            titleSpacing: 12,
            title: Row(
              children: [
                const Text('LIGHT',
                    style: TextStyle(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(width: 14),
                Expanded(
                  child: Shortcuts(
                    shortcuts: const <ShortcutActivator, Intent>{
                      SingleActivator(LogicalKeyboardKey.enter):
                          _SubmitAddressIntent(),
                    },
                    child: Actions(
                      actions: <Type, Action<Intent>>{
                        _SubmitAddressIntent:
                            CallbackAction<_SubmitAddressIntent>(
                          onInvoke: (_) {
                            navigate();
                            return null;
                          },
                        ),
                      },
                      child: TextField(
                        controller: address,
                        focusNode: addressFocus,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.go,
                        onSubmitted: (_) => navigate(),
                        decoration: InputDecoration(
                          hintText: 'Search or enter address',
                          filled: true,
                          fillColor: const Color(0xFF182330),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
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
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Reload',
                onPressed: () => browser?.reload(),
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 4),
            ],
            bottom: loading
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(2),
                    child: LinearProgressIndicator(
                      value: progress > 0 && progress < 1 ? progress : null,
                      minHeight: 2,
                    ),
                  )
                : null,
          ),
          body: InAppWebView(
            initialUrlRequest:
                URLRequest(url: WebUri('https://duckduckgo.com')),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              supportZoom: true,
              builtInZoomControls: false,
              displayZoomControls: false,
              thirdPartyCookiesEnabled: false,
              mediaPlaybackRequiresUserGesture: true,
              allowsBackForwardNavigationGestures: true,
              useShouldOverrideUrlLoading: true,
            ),
            onWebViewCreated: (controller) => browser = controller,
            onLoadStart: (controller, url) {
              setState(() {
                loading = true;
                currentUrl = url?.toString() ?? currentUrl;
                address.text = currentUrl;
              });
            },
            onLoadStop: (controller, url) async {
              setState(() {
                loading = false;
                progress = 1;
                currentUrl = url?.toString() ?? currentUrl;
                address.text = currentUrl;
              });
            },
            onProgressChanged: (controller, value) {
              setState(() {
                progress = value / 100;
                loading = value < 100;
              });
            },
            onReceivedError: (controller, request, error) {
              if (request.isForMainFrame == true) {
                setState(() => loading = false);
              }
            },
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              height: 54,
              decoration: const BoxDecoration(
                color: Color(0xFF0D141D),
                border: Border(
                  top: BorderSide(color: Color(0xFF202B38)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: goBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  IconButton(
                    tooltip: 'Forward',
                    onPressed: goForward,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                  IconButton(
                    tooltip: 'Home',
                    onPressed: () => browser?.loadUrl(
                      urlRequest:
                          URLRequest(url: WebUri('https://duckduckgo.com')),
                    ),
                    icon: const Icon(Icons.home_outlined),
                  ),
                  IconButton(
                    tooltip: 'Find on page',
                    onPressed: () async {
                      final controller = browser;
                      if (controller == null) return;
                      await controller.evaluateJavascript(source:
                          "window.find(prompt('Find text on this page') || '')");
                    },
                    icon: const Icon(Icons.search_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusAddressIntent extends Intent {
  const _FocusAddressIntent();
}

class _GoBackIntent extends Intent {
  const _GoBackIntent();
}

class _SubmitAddressIntent extends Intent {
  const _SubmitAddressIntent();
}
