import 'package:flutter/foundation.dart';
// Keep the legacy Material import until the UI migration is tested.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const SitaTravelsApp());
const brandGreen = Color(0xFF087B4D);
const brandNavy = Color(0xFF123D53);
const baseUrl = 'https://sitatravels.com';

bool firstParty(Uri uri) =>
    uri.scheme == 'https' &&
    (uri.host == 'sitatravels.com' || uri.host == 'www.sitatravels.com') &&
    uri.userInfo.isEmpty;

class Journey {
  const Journey(this.id, this.from, this.to);
  final String id, from, to;
  String get label => '$from → $to';
}
const journeys = <Journey>[
  Journey('delhi-butwal', 'Delhi', 'Butwal'),
  Journey('kathmandu-delhi', 'Kathmandu', 'Delhi'),
  Journey('butwal-delhi', 'Butwal', 'Delhi'),
];

class SitaTravelsApp extends StatelessWidget {
  const SitaTravelsApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sita Travels',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: brandGreen),
      scaffoldBackgroundColor: const Color(0xFFF5F8F7),
    ),
    // Launch the live website immediately on Android. Flutter Web retains its
    // browser-compatible landing page because webview_flutter is mobile-only.
    home: kIsWeb
        ? const HomePage()
        : BookingPage(
            title: 'Sita Travels',
            initialUrl: Uri.parse('$baseUrl/'),
          ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  final prefs = SharedPreferencesAsync();
  Set<String> saved = {};
  int tab = 0;
  @override
  void initState() {
    super.initState();
    load();
  }
  Future<void> load() async {
    try {
      final values = await prefs.getStringList('saved_routes') ?? <String>[];
      if (mounted) setState(() => saved = values.toSet());
    } catch (_) { }
  }
  Future<void> toggle(Journey route) async {
    final next = {...saved};
    if (!next.add(route.id)) next.remove(route.id);
    setState(() => saved = next);
    try {
      await prefs.setStringList('saved_routes', next.toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to save route on this device.')));
      }
    }
  }
  Future<void> external(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication,
          webOnlyWindowName: '_blank')) {
        return;
      }
    } catch (_) { }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open the travel website.')));
    }
  }
  void open(String title, String path) {
    final uri = Uri.parse(baseUrl + path);
    if (kIsWeb) {
      external(uri);
    } else {
      Navigator.push(context, MaterialPageRoute<void>(
        builder: (_) => BookingPage(title: title, initialUrl: uri)));
    }
  }
  Widget link(IconData icon, String title, String subtitle, String path) =>
      Card(child: ListTile(
        leading: Icon(icon, color: brandGreen),
        title: Text(title), subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => open(title, path),
      ));
  Widget routeCard(Journey j) => Card(child: ListTile(
    leading: const Icon(Icons.directions_bus_outlined, color: brandGreen),
    title: Text(j.label),
    subtitle: const Text('Check availability on the live website'),
    onTap: () => open(j.label, '/'),
    trailing: IconButton(
      tooltip: saved.contains(j.id) ? 'Unsave route' : 'Save route',
      icon: Icon(saved.contains(j.id) ? Icons.bookmark : Icons.bookmark_border,
        color: brandGreen),
      onPressed: () => toggle(j),
    ),
  ));
  @override
  Widget build(BuildContext context) {
    final selected = journeys.where((j) => saved.contains(j.id));
    return Scaffold(
      appBar: AppBar(title: Row(children: [
        Image.asset('assets/logo.png', width: 40, height: 40),
        const SizedBox(width: 8),
        const Text('Sita Travels'),
      ])),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: const EdgeInsets.all(18), children: [
          if (tab == 0) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [brandNavy, brandGreen]),
                borderRadius: BorderRadius.circular(20)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NEPAL • INDIA', style: TextStyle(
                    color: Color(0xFFFFCE7A), letterSpacing: 2)),
                  const SizedBox(height: 14),
                  const Text('Where would you like to go?', style: TextStyle(
                    color: Colors.white, fontSize: 29, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Find your next journey with Sita Travels.',
                    style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => open('Bus booking', '/'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white, foregroundColor: brandGreen),
                    icon: const Icon(Icons.search),
                    label: const Text('Search buses'),
                  ),
                ]),
            ),
            const SizedBox(height: 18),
            const Text('Travel services', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold)),
            link(Icons.map_outlined, 'Tour packages',
                'Browse the latest tours', '/Home/TourPackage'),
            const Card(child: ListTile(
              leading: Icon(Icons.flight_outlined, color: brandNavy),
              title: Text('Flights'), subtitle: Text('Coming soon'))),
            const SizedBox(height: 18),
            const Text('Popular routes', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold)),
            ...journeys.map(routeCard),
            const Text('Fares, inventory and booking are handled by the live website.'),
          ] else if (tab == 1) ...[
            const Text('Saved routes', style: TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold)),
            const Text('These shortcuts are stored on your device.'),
            const SizedBox(height: 12),
            if (selected.isEmpty) const Text('Save a popular route on the Home tab.')
            else ...selected.map(routeCard),
          ] else ...[
            const Text('Account & support', style: TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold)),
            link(Icons.person_outline, 'Customer login',
              'Sign in to your account', '/CustomerAccount/Login'),
            link(Icons.support_agent, 'Contact us',
              'Get help', '/Home/ContactUs'),
            link(Icons.privacy_tip_outlined, 'Privacy policy',
              'Learn how information is used', '/Home/PrivacyPolicy'),
          ],
        ]),
      ))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
        ]),
    );
  }
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.title, required this.initialUrl});
  final String title;
  final Uri initialUrl;
  @override
  State<BookingPage> createState() => _BookingPageState();
}
class _BookingPageState extends State<BookingPage> {
  late final WebViewController controller;
  int progress = 0;
  bool failed = false;
  bool canBack = false;
  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) {
          if (mounted) setState(() => progress = p);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => failed = false);
        },
        onPageFinished: (_) async {
          final back = await controller.canGoBack();
          if (mounted) setState(() { progress = 100; canBack = back; });
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => failed = true);
          }
        },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null) return NavigationDecision.prevent;
          if (firstParty(uri)) return NavigationDecision.navigate;
          if (request.isMainFrame &&
              (uri.scheme == 'https' || uri.scheme == 'mailto'
                  || uri.scheme == 'tel')) {
            launchUrl(uri, mode: LaunchMode.externalApplication);
          }
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(widget.initialUrl);
  }
  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !canBack,
    onPopInvokedWithResult: (didPop, _) async {
      if (!didPop && canBack) {
        await controller.goBack();
        final back = await controller.canGoBack();
        if (mounted) setState(() => canBack = back);
      }
    },
    child: Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [
        IconButton(
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
          onPressed: () => controller.reload()),
        IconButton(
          tooltip: 'Open booking in browser',
          icon: const Icon(Icons.open_in_browser),
          onPressed: () => launchUrl(widget.initialUrl,
            mode: LaunchMode.externalApplication)),
      ]),
      body: SafeArea(child: Column(children: [
        if (progress < 100 && !failed)
          LinearProgressIndicator(value: progress / 100),
        Expanded(child: Stack(children: [
          WebViewWidget(controller: controller),
          if (failed) Positioned.fill(child: ColoredBox(
            color: Colors.white,
            child: Center(child: Column(
              mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.wifi_off, size: 48, color: brandGreen),
                const Text('Unable to load Sita Travels.'),
                FilledButton(
                  onPressed: () {
                    setState(() => failed = false);
                    controller.reload();
                  },
                  child: const Text('Try again')),
              ])),
          )),
        ])),
      ])),
    ),
  );
}
