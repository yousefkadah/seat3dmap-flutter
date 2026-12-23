import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seat3dmap/seat3dmap.dart';

// Run as is to try the built-in demo against a local widget (npm run dev -w @seat3dmap/widget),
// or pass your own values: flutter run --dart-define=SEAT3DMAP_PUBLIC_KEY=pk_test_... and so on.
const publicKey = String.fromEnvironment('SEAT3DMAP_PUBLIC_KEY', defaultValue: 'pk_test_demo');

/// A registered origin of your site, such as https://tickets.example.com. The app never loads
/// anything from it; the widget only runs as a page of that origin.
const origin = String.fromEnvironment('SEAT3DMAP_ORIGIN', defaultValue: 'http://localhost:8080');
const externalEvent = String.fromEnvironment('SEAT3DMAP_EVENT', defaultValue: 'arena-live-2027');

/// A venue from the Seat3DMap library, for the view-only screen.
const venue = String.fromEnvironment('SEAT3DMAP_VENUE', defaultValue: 'ven_shoham_arts');

/// Empty uses the hosted widget. The Android emulator reaches your computer at 10.0.2.2.
const _widgetUrl = String.fromEnvironment('SEAT3DMAP_WIDGET_URL', defaultValue: 'local');
String? get widgetUrl => switch (_widgetUrl) {
      'local' => defaultTargetPlatform == TargetPlatform.android ? 'http://10.0.2.2:5173/' : 'http://localhost:5173/',
      '' => null,
      final url => url,
    };

/// Your backend's checkout endpoint. It verifies the hold with your secret key, which never
/// ships in the app. Empty: the example only shows the hold id.
const checkoutUrl = String.fromEnvironment('CHECKOUT_URL');

void main() => runApp(const MaterialApp(home: TicketsScreen()));

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _seats = Seat3DMapController();
  Seat3DMapSelection? _selection;
  String _eventName = '';
  Seat3DMapTheme _theme = Seat3DMapTheme.dark;

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _checkout(Seat3DMapSelection selection) async {
    final holdId = selection.holdId;
    if (holdId == null) return;
    if (checkoutUrl.isEmpty) {
      _say('Send hold $holdId to your server to verify and book it.');
      return;
    }
    // Send only the hold id. The server reads the seats and the price with GET /v1/holds/{hold_id}.
    try {
      final request = await HttpClient().postUrl(Uri.parse(checkoutUrl));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'holdId': holdId}));
      final response = await request.close();
      if (!mounted) return;
      _say(response.statusCode == 200 ? 'Order created. Continue to payment.' : 'Your seats were released.');
    } on IOException {
      if (mounted) _say('Could not reach the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selection = _selection;
    return Scaffold(
      appBar: AppBar(
        title: Text(_eventName),
        actions: [
          IconButton(
            tooltip: 'The hall, view only',
            icon: const Icon(Icons.visibility),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HallScreen())),
          ),
          IconButton(
            tooltip: 'Theme',
            icon: const Icon(Icons.brightness_6),
            onPressed: () => setState(() {
              _theme = _theme == Seat3DMapTheme.dark ? Seat3DMapTheme.light : Seat3DMapTheme.dark;
            }),
          ),
          PopupMenuButton<Seat3DMapLang>(
            tooltip: 'Language',
            icon: const Icon(Icons.translate),
            onSelected: _seats.setLang,
            itemBuilder: (context) => [
              for (final lang in Seat3DMapLang.values) PopupMenuItem(value: lang, child: Text(lang.code)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Seat3DMap(
              publicKey: publicKey,
              externalEvent: externalEvent,
              origin: origin,
              widgetUrl: widgetUrl,
              theme: _theme,
              accent: const Color(0xFFFCA311),
              maxSeats: 6,
              controller: _seats,
              onReady: (ready) => setState(() => _eventName = ready.eventName),
              onSelectionChange: (selection) => setState(() => _selection = selection),
              onCheckout: _checkout,
              onHoldExpired: () => _say('Your seats were released. Please pick them again.'),
              onError: (error) => _say('${error.code}: ${error.message}'),
              // Open links with url_launcher in a real app.
              onExternalLink: (url) => _say('Link: $url'),
            ),
          ),
          SafeArea(
            top: false,
            child: ListTile(
              title: Text(selection == null || selection.isEmpty
                  ? 'Pick your seats'
                  : '${selection.seats.length} seats · ${formatPrice(selection.total, selection.currency)}'),
              subtitle: selection?.expiresAt == null ? null : Text('Held until ${selection!.expiresAt!.toLocal()}'),
              trailing: TextButton(onPressed: _seats.clearSelection, child: const Text('Clear')),
            ),
          ),
        ],
      ),
    );
  }
}

/// View only: a hall from the Seat3DMap library in 3D, with the view from any seat and no prices
/// or booking. Use `externalEvent` instead of `venue` for an event's hall.
class HallScreen extends StatefulWidget {
  const HallScreen({super.key});

  @override
  State<HallScreen> createState() => _HallScreenState();
}

class _HallScreenState extends State<HallScreen> {
  /// The seat whose view is showing.
  Seat3DMapViewedSeat? _viewed;

  @override
  Widget build(BuildContext context) {
    final viewed = _viewed;
    return Scaffold(
      appBar: AppBar(title: const Text('The hall')),
      body: Column(
        children: [
          Expanded(
            child: Seat3DMap(
              publicKey: publicKey,
              mode: Seat3DMapMode.view,
              venue: venue,
              origin: origin,
              widgetUrl: widgetUrl,
              theme: Seat3DMapTheme.dark,
              onError: (error) => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('${error.code}: ${error.message}'))),
              onSeatView: (seat) => setState(() => _viewed = seat),
            ),
          ),
          SafeArea(
            top: false,
            child: ListTile(
              title: Text(viewed == null
                  ? 'Pick a seat to see its view'
                  : '${viewed.sectionLabel}, row ${viewed.rowLabel}, seat ${viewed.seatLabel}'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Prices are integers in the currency's minor unit (agorot, fils, cents...).
String formatPrice(int minor, String currency) {
  const zeroDecimals = {'JPY', 'KRW', 'CLP', 'ISK', 'VND'};
  const threeDecimals = {'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'};
  final digits = zeroDecimals.contains(currency) ? 0 : (threeDecimals.contains(currency) ? 3 : 2);
  final major = minor / [1, 10, 100, 1000][digits];
  return '${major.toStringAsFixed(digits)} $currency';
}
