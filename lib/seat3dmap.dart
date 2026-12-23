/// The Seat3DMap 3D "view from your seat" picker for Flutter apps.
///
/// Put a [Seat3DMap] on your event screen. When the buyer presses "Continue", send the hold id
/// from [Seat3DMap.onCheckout] to your server, which verifies and books it with your secret key.
library;

export 'src/models.dart';
export 'src/seat3dmap_widget.dart' show Seat3DMap, Seat3DMapController;
