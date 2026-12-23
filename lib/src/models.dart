import 'package:flutter/foundation.dart';

/// The widget's languages.
enum Seat3DMapLang {
  en,
  fr,
  ar,
  he,
  ru,
  hi;

  /// The code the widget uses, such as `he`.
  String get code => name;

  /// Whether the language is written right to left (Hebrew, Arabic).
  bool get isRtl => this == he || this == ar;

  /// The language for [code], or null if the widget reports one this version doesn't know.
  static Seat3DMapLang? fromCode(String? code) {
    for (final lang in values) {
      if (lang.code == code) return lang;
    }
    return null;
  }
}

/// The widget's color theme. [auto] follows the buyer's device and is the widget's default.
enum Seat3DMapTheme {
  auto,
  light,
  dark;

  String get code => name;
}

/// What the widget is for.
enum Seat3DMapMode {
  /// The default: buyers pick seats, the widget holds them and hands the hold to your checkout.
  book,

  /// Visitors look around the hall and see the view from any seat, with no prices, no
  /// availability and no booking. The widget holds nothing, so the selection, checkout and
  /// hold-expired callbacks never run.
  view;

  /// The code the widget uses: `book` or `view`.
  String get code => name;

  /// The mode for [code]; [book] for anything else, such as a widget that does not report one.
  static Seat3DMapMode fromCode(String? code) => code == view.code ? view : book;
}

/// What a seat is when it is one of the hall's accessible places. It describes the seat, never the
/// buyer.
enum Seat3DMapSeatType {
  /// A marked place on the floor for a wheelchair, with no chair.
  wheelchair('wheelchair'),

  /// A seat for a person who finds steps or narrow rows hard.
  adapted('adapted'),

  /// The seat beside an accessible place, for the person who comes along.
  companion('companion'),

  /// A seat with room for a service animal.
  serviceAnimal('service_animal');

  const Seat3DMapSeatType(this.code);

  /// The code the widget uses, such as `service_animal`.
  final String code;

  /// The type for [code], or null for an ordinary seat or a type this version doesn't know.
  static Seat3DMapSeatType? fromCode(String? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

String _string(Object? value, [String fallback = '']) => switch (value) {
      String s => s,
      num n => '$n',
      _ => fallback,
    };

int _int(Object? value) => value is num && value.isFinite ? value.round() : 0;

num _num(Object? value) => value is num && value.isFinite ? value : 0;

String? _stringOrNull(Object? value) => value is String && value.isNotEmpty ? value : null;

/// A seat in the buyer's selection.
@immutable
class Seat3DMapSeat {
  const Seat3DMapSeat({
    required this.id,
    required this.section,
    required this.sectionLabel,
    required this.row,
    required this.number,
    required this.rowLabel,
    required this.seatLabel,
    required this.tier,
    required this.tierLabel,
    required this.price,
    this.type,
  });

  /// Reads a seat from the widget, or returns null if it has no id.
  static Seat3DMapSeat? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    return Seat3DMapSeat(
      id: json['id'] as String,
      section: _string(json['section']),
      sectionLabel: _string(json['sectionLabel'], _string(json['section'])),
      row: _num(json['row']),
      number: _int(json['number']),
      rowLabel: _string(json['rowLabel'], _string(json['row'])),
      seatLabel: _string(json['seatLabel'], _string(json['number'])),
      tier: _string(json['tier']),
      tierLabel: _string(json['tierLabel'], _string(json['tier'])),
      price: _int(json['price']),
      type: Seat3DMapSeatType.fromCode(_stringOrNull(json['type'])),
    );
  }

  final String id;
  final String section;
  final String sectionLabel;

  /// The row's order from the stage; fractional (20.5) for a row squeezed in between two others.
  /// Show [rowLabel].
  final num row;
  final int number;

  /// The row as the venue's chart and the ticket print it (`12`, or `א` for a lettered row).
  final String rowLabel;

  /// The seat as printed (`7`, or `A1` for a named seat or wheelchair place).
  final String seatLabel;
  final String tier;
  final String tierLabel;

  /// Integer price in the minor unit of the event's currency: 100 to one for most (agorot for
  /// ILS), 1000 to one for BHD, KWD and OMR.
  final int price;

  /// Set on an accessible place and on the companion seat beside it; null on an ordinary seat. Show
  /// it in the cart and on the ticket.
  final Seat3DMapSeatType? type;

  Map<String, Object?> toJson() => {
        'id': id,
        'section': section,
        'sectionLabel': sectionLabel,
        'row': row,
        'number': number,
        'rowLabel': rowLabel,
        'seatLabel': seatLabel,
        'tier': tier,
        'tierLabel': tierLabel,
        'price': price,
        if (type != null) 'type': type!.code,
      };

  @override
  String toString() => 'Seat3DMapSeat($sectionLabel, row $rowLabel, seat $seatLabel, $price)';
}

/// View mode: the seat whose view a visitor opened. Nothing is held or booked.
@immutable
class Seat3DMapViewedSeat {
  const Seat3DMapViewedSeat({
    required this.id,
    required this.section,
    required this.sectionLabel,
    required this.row,
    required this.number,
    required this.rowLabel,
    required this.seatLabel,
    this.type,
  });

  /// Reads a viewed seat from the widget, or returns null if it has no id.
  static Seat3DMapViewedSeat? fromJson(Object? json) {
    if (json is! Map || json['id'] is! String) return null;
    return Seat3DMapViewedSeat(
      id: json['id'] as String,
      section: _string(json['section']),
      sectionLabel: _string(json['sectionLabel'], _string(json['section'])),
      row: _num(json['row']),
      number: _int(json['number']),
      rowLabel: _string(json['rowLabel'], _string(json['row'])),
      seatLabel: _string(json['seatLabel'], _string(json['number'])),
      type: Seat3DMapSeatType.fromCode(_stringOrNull(json['type'])),
    );
  }

  final String id;
  final String section;
  final String sectionLabel;

  /// The row's order from the stage; fractional (20.5) for a row squeezed in between two others.
  /// Show [rowLabel].
  final num row;
  final int number;

  /// The row as the venue's chart prints it (`12`, or `א` for a lettered row).
  final String rowLabel;

  /// The seat as printed (`7`, or `A1` for a named seat or wheelchair place).
  final String seatLabel;

  /// Set on an accessible place and on the companion seat beside it; null on an ordinary seat.
  final Seat3DMapSeatType? type;

  Map<String, Object?> toJson() => {
        'id': id,
        'section': section,
        'sectionLabel': sectionLabel,
        'row': row,
        'number': number,
        'rowLabel': rowLabel,
        'seatLabel': seatLabel,
        if (type != null) 'type': type!.code,
      };

  @override
  String toString() => 'Seat3DMapViewedSeat($sectionLabel, row $rowLabel, seat $seatLabel)';
}

/// The buyer's selection, sent on every change and when the buyer presses "Continue".
@immutable
class Seat3DMapSelection {
  const Seat3DMapSelection({
    required this.holdId,
    required this.seats,
    required this.total,
    required this.currency,
    required this.expiresAt,
  });

  /// Reads a selection from the widget, or returns null if [json] isn't one.
  static Seat3DMapSelection? fromJson(Object? json) {
    if (json is! Map) return null;
    final seats = json['seats'];
    final expiresAt = _stringOrNull(json['expiresAt']);
    return Seat3DMapSelection(
      holdId: _stringOrNull(json['holdId']),
      seats: List.unmodifiable([
        if (seats is List)
          for (final seat in seats.map(Seat3DMapSeat.fromJson))
            if (seat != null) seat,
      ]),
      total: _int(json['total']),
      currency: _string(json['currency']),
      expiresAt: expiresAt == null ? null : DateTime.tryParse(expiresAt),
    );
  }

  /// The hold that reserves these seats, or null when nothing is selected. On checkout, send
  /// only this to your server, which verifies and books the hold with your secret key.
  final String? holdId;
  final List<Seat3DMapSeat> seats;

  /// Sum of the seat prices, as an integer in the minor unit of [currency].
  final int total;

  /// ISO 4217 code of the event's currency, such as `ILS` or `KWD`.
  final String currency;

  /// When the hold expires, or null.
  final DateTime? expiresAt;

  bool get isEmpty => seats.isEmpty;

  Map<String, Object?> toJson() => {
        'holdId': holdId,
        'seats': [for (final seat in seats) seat.toJson()],
        'total': total,
        'currency': currency,
        'expiresAt': expiresAt?.toUtc().toIso8601String(),
      };

  @override
  String toString() => 'Seat3DMapSelection(hold: $holdId, ${seats.length} seats, $total $currency)';
}

/// The widget loaded the event, or in view mode the venue.
@immutable
class Seat3DMapReady {
  const Seat3DMapReady({
    required this.eventId,
    required this.eventName,
    required this.venueName,
    required this.langCode,
    this.mode = Seat3DMapMode.book,
    this.venueId = '',
    this.layoutId = '',
  });

  static Seat3DMapReady? fromJson(Object? json) {
    if (json is! Map) return null;
    return Seat3DMapReady(
      eventId: _string(json['eventId']),
      eventName: _string(json['eventName']),
      venueName: _string(json['venueName']),
      langCode: _string(json['lang']),
      mode: Seat3DMapMode.fromCode(_stringOrNull(json['mode'])),
      venueId: _string(json['venueId']),
      layoutId: _string(json['layoutId']),
    );
  }

  /// The event's id; empty in view mode when a venue is shown without an event.
  final String eventId;

  /// The event's name; empty in view mode when a venue is shown without an event.
  final String eventName;
  final String venueName;

  /// The language the widget shows, as its code.
  final String langCode;

  /// The mode the widget runs in, as the app asked.
  final Seat3DMapMode mode;

  /// The venue shown (`ven_...`).
  final String venueId;

  /// The venue's layout shown (`lay_...`).
  final String layoutId;

  /// The language the widget shows, or null for a code this version doesn't know.
  Seat3DMapLang? get lang => Seat3DMapLang.fromCode(langCode);

  @override
  String toString() => 'Seat3DMapReady($eventId, $eventName, $venueName, $langCode, ${mode.code})';
}

/// Something went wrong, such as `invalid_options` (no key, no event, or a bad origin).
@immutable
class Seat3DMapError {
  const Seat3DMapError({required this.code, required this.message});

  static Seat3DMapError? fromJson(Object? json) {
    if (json is! Map) return null;
    return Seat3DMapError(code: _string(json['code'], 'unknown'), message: _string(json['message']));
  }

  final String code;
  final String message;

  @override
  String toString() => 'Seat3DMapError($code: $message)';
}
