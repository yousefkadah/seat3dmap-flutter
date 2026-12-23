import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:seat3dmap/seat3dmap.dart';
import 'package:seat3dmap/src/bridge.dart';

String wire(String type, [Object? payload, Map<String, Object?> extra = const {}]) =>
    jsonEncode({'source': 'seat3dmap-bridge', 'v': 1, 'type': type, 'payload': payload, ...extra});

const seat = {
  'id': 'B3-12-7',
  'section': 'B3',
  'sectionLabel': 'Block 3',
  'row': 12,
  'number': 7,
  'rowLabel': '12',
  'seatLabel': '7',
  'tier': 'premium',
  'tierLabel': 'Premium',
  'price': 24900,
};

void main() {
  test('hostReady and holdExpired carry no payload', () {
    expect(parseBridgeMessage(wire('hostReady')), isA<HostReadyMessage>());
    expect(parseBridgeMessage(wire('holdExpired')), isA<HoldExpiredMessage>());
  });

  test('ready names the event and the language the widget shows', () {
    final message = parseBridgeMessage(wire('ready', {'eventId': 'evt_1', 'eventName': 'Show', 'venueName': 'Hall', 'lang': 'hi'}));
    final ready = (message! as ReadyMessage).ready;
    expect(ready.eventId, 'evt_1');
    expect(ready.eventName, 'Show');
    expect(ready.venueName, 'Hall');
    expect(ready.langCode, 'hi');
    expect(ready.lang?.code, 'hi');
    final future = (parseBridgeMessage(wire('ready', {'eventId': 'e', 'lang': 'de'}))! as ReadyMessage).ready;
    expect(future.lang, isNull);
    expect(future.langCode, 'de');
    // A widget that does not send the mode, venue or layout sells seats.
    expect(future.mode, Seat3DMapMode.book);
    expect(future.venueId, '');
    expect(future.layoutId, '');
  });

  test('a view-only venue is ready without an event', () {
    final message = parseBridgeMessage(wire('ready', {
      'eventId': '',
      'eventName': '',
      'venueName': 'Shoham Arts',
      'lang': 'he',
      'mode': 'view',
      'venueId': 'ven_shoham_arts',
      'layoutId': 'lay_main',
      'somethingNew': true,
    }));
    final ready = (message! as ReadyMessage).ready;
    expect(ready.eventId, '');
    expect(ready.eventName, '');
    expect(ready.venueName, 'Shoham Arts');
    expect(ready.lang, Seat3DMapLang.he);
    expect(ready.mode, Seat3DMapMode.view);
    expect(ready.venueId, 'ven_shoham_arts');
    expect(ready.layoutId, 'lay_main');
    final booking = (parseBridgeMessage(wire('ready', {'eventId': 'evt_1', 'lang': 'en', 'mode': 'book', 'venueId': 'ven_1', 'layoutId': 'lay_1'}))! as ReadyMessage).ready;
    expect(booking.mode, Seat3DMapMode.book);
    expect(booking.venueId, 'ven_1');
  });

  test('selection and checkout are typed, with prices in minor units', () {
    final payload = {'holdId': 'hld_1', 'seats': [seat], 'total': 24900, 'currency': 'AED', 'expiresAt': '2027-07-14T18:10:00Z'};
    for (final type in ['selectionChanged', 'checkout']) {
      final message = parseBridgeMessage(wire(type, payload));
      final selection = switch (message) {
        SelectionChangedMessage(:final selection) when type == 'selectionChanged' => selection,
        CheckoutMessage(:final selection) when type == 'checkout' => selection,
        _ => fail('$type parsed as $message'),
      };
      expect(selection.holdId, 'hld_1');
      expect(selection.total, 24900);
      expect(selection.currency, 'AED');
      expect(selection.expiresAt, DateTime.utc(2027, 7, 14, 18, 10));
      expect(selection.seats.single.toJson(), seat);
      expect(selection.toJson(), {...payload, 'expiresAt': '2027-07-14T18:10:00.000Z'});
    }
  });

  test('an empty selection has no hold', () {
    final message = parseBridgeMessage(wire('selectionChanged', {'holdId': null, 'seats': [], 'total': 0, 'currency': 'ILS', 'expiresAt': null}));
    final selection = (message! as SelectionChangedMessage).selection;
    expect(selection.holdId, isNull);
    expect(selection.isEmpty, isTrue);
    expect(selection.total, 0);
    expect(selection.expiresAt, isNull);
  });

  test('payloads are normalized: integer prices, labels fall back, bad seats dropped', () {
    final message = parseBridgeMessage(wire('checkout', {
      'holdId': 'hld_2',
      'seats': [
        {'id': 'A-1-1', 'row': 1, 'number': 1, 'price': 12000.4},
        {'nope': true},
        'x',
      ],
      'total': '12000',
      'currency': 'AED',
      'expiresAt': 'not a date',
    }));
    final selection = (message! as CheckoutMessage).selection;
    expect(selection.seats.single.toJson(), {
      'id': 'A-1-1',
      'section': '',
      'sectionLabel': '',
      'row': 1,
      'number': 1,
      'rowLabel': '1',
      'seatLabel': '1',
      'tier': '',
      'tierLabel': '',
      'price': 12000,
    });
    expect(selection.total, 0);
    expect(selection.expiresAt, isNull);
    expect(() => selection.seats.add(selection.seats.first), throwsUnsupportedError);
  });

  test('errors carry a code and a message', () {
    final error = (parseBridgeMessage(wire('error', {'code': 'hold_failed', 'message': 'Seat taken'}))! as ErrorMessage).error;
    expect(error.code, 'hold_failed');
    expect(error.message, 'Seat taken');
  });

  test('a viewed seat carries its printed labels, which fall back to the numbers', () {
    const viewed = {
      'id': 'hall-3-א',
      'section': 'hall',
      'sectionLabel': 'Hall',
      'row': 3,
      'number': 1,
      'rowLabel': 'ג',
      'seatLabel': 'א',
    };
    final seat = (parseBridgeMessage(wire('seatView', {...viewed, 'somethingNew': true}))! as SeatViewMessage).seat;
    expect(seat.toJson(), viewed);
    final plain = (parseBridgeMessage(wire('seatView', {'id': 'B-12-7', 'section': 'B', 'row': 12, 'number': 7}))! as SeatViewMessage).seat;
    expect(plain.toJson(), {
      'id': 'B-12-7',
      'section': 'B',
      'sectionLabel': 'B',
      'row': 12,
      'number': 7,
      'rowLabel': '12',
      'seatLabel': '7',
    });

    // A row squeezed in between rows 20 and 21 is not rounded onto either.
    final between = {'id': 'B-20A-7', 'section': 'B', 'row': 20.5, 'number': 7, 'rowLabel': '20A'};
    final squeezed = (parseBridgeMessage(wire('seatView', between))! as SeatViewMessage).seat;
    expect(squeezed.row, 20.5);
    expect(squeezed.rowLabel, '20A');
  });

  test('an accessible place carries its type; an ordinary seat and an unknown type carry none', () {
    Seat3DMapSeat first(Object? type) {
      final message = parseBridgeMessage(wire('selectionChanged', {
        'holdId': 'hld_1',
        'seats': [
          {...seat, 'type': type},
        ],
        'total': 24900,
        'currency': 'ILS',
      }));
      return (message! as SelectionChangedMessage).selection.seats.single;
    }

    expect([for (final type in Seat3DMapSeatType.values) type.code], ['wheelchair', 'adapted', 'companion', 'service_animal']);
    for (final type in Seat3DMapSeatType.values) {
      expect(first(type.code).type, type);
      expect(first(type.code).toJson(), {...seat, 'type': type.code});
      final viewed = parseBridgeMessage(wire('seatView', {'id': 'A-1-1', 'row': 1, 'number': 1, 'type': type.code}));
      expect((viewed! as SeatViewMessage).seat.type, type);
    }
    for (final type in [null, 'something_new', 7]) {
      expect(first(type).type, isNull);
      expect(first(type).toJson(), seat);
    }
  });

  test('anything else is ignored', () {
    for (final raw in [
      'not json',
      '"string"',
      'null',
      jsonEncode({'type': 'checkout', 'payload': {}}),
      wire('checkout', {}, {'source': 'seat3dmap'}),
      wire('checkout', {}, {'v': 2}),
      wire('somethingNew', {}),
      wire('checkout'),
      wire('ready', 'he'),
      wire('error'),
      wire('seatView'),
      wire('seatView', {'row': 1, 'number': 1}),
    ]) {
      expect(parseBridgeMessage(raw), isNull, reason: raw);
    }
  });
}
