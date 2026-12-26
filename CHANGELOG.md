## 0.5.0

- `accessCode`: opens a group of saved seats, such as a club's or an agent's own block, to a buyer with its code. Without it, the widget asks for a code when the event takes one.

## 0.4.0

The product is now called Seat3DMap (before 17 December 2026: SeatMap3D), and so is this package. Versions up to 0.3.0 were published as `seatmap3d`. They do not work with today's widget: move to this version.

Moving from 0.3.0:

| 0.3.0 | 0.4.0 |
| --- | --- |
| `seatmap3d: ^0.3.0` in `pubspec.yaml` | `seat3dmap: ^0.4.0` |
| `import 'package:seatmap3d/seatmap3d.dart';` | `import 'package:seat3dmap/seat3dmap.dart';` |
| `SeatMap3D`, `SeatMap3DController`, `SeatMap3DSelection`, `SeatMap3DLang`... | `Seat3DMap`, `Seat3DMapController`, `Seat3DMapSelection`, `Seat3DMapLang`... |

Your publishable key, event ids, registered origins and the callbacks stay as they are. Leave `widgetUrl` out, unless it is for staging: the default is now the hosted widget.

- **Changed:** `row` on `Seat3DMapSeat` and `Seat3DMapViewedSeat` is a `num`. A row squeezed in between two others is fractional (20.5) and used to be rounded onto its neighbour. Show `rowLabel`.
- Events can be priced in SAR, QAR, BHD, KWD and OMR. Prices in BHD, KWD and OMR have three decimals: 12500 is KWD 12.500.
- **Changed:** `Seat3DMapLang.values` is in the order English, French, Arabic, Hebrew, Russian, Hindi.
- `Seat3DMapSeat` and `Seat3DMapViewedSeat` have a nullable `type` (`Seat3DMapSeatType`) when the seat is one of the hall's accessible places: `wheelchair`, `adapted`, `serviceAnimal` or `companion`.
- The built-in embed script is updated.

## 0.3.0

First release on pub.dev, with the same features as the iOS and Android SDKs 0.3.0.

- The `Seat3DMap` widget, `Seat3DMapController`, and typed models for the widget's events.
- View-only mode: `mode` (`Seat3DMapMode.book`, the default, or `Seat3DMapMode.view`) on `Seat3DMap`. In view mode the widget only shows the hall and the view from any seat, with no prices, availability, holds or checkout; the selection, checkout and hold-expired callbacks never run and `maxSeats` is ignored. `venue` (`ven_...`) and `layout` (`lay_...`) show a venue from the Seat3DMap library without an event (view mode only; in book mode a venue alone is reported as `invalid_options`). Changing `mode`, `venue` or `layout` reloads the widget.
- `Seat3DMapReady` has `mode`, `venueId` and `layoutId`. `eventId` and `eventName` are empty when a venue is shown without an event.
- View mode: `onSeatView` on `Seat3DMap` gets a `Seat3DMapViewedSeat` (`id`, `section`, `sectionLabel`, `row`, `number`, `rowLabel`, `seatLabel`) each time a visitor opens the view from a seat. It never runs in book mode.
- `accent` (`Color?`) on `Seat3DMap` and `Seat3DMapController.setAccent`: the widget's brand colour, sent as `#rrggbb`. Null uses the colour set for the site in the dashboard.
