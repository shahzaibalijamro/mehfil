import 'package:latlong2/latlong.dart';

/// Arguments passed to the full-screen venue location picker.
class LocationPickerArgs {
  final LatLng? initialSelection;
  final String? initialVenueName;

  const LocationPickerArgs({
    this.initialSelection,
    this.initialVenueName,
  });
}

/// Result returned when the host confirms a venue location.
class LocationSelection {
  final LatLng point;
  final String venueName;

  const LocationSelection({
    required this.point,
    required this.venueName,
  });
}
