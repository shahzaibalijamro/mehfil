import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

class MapPinCard extends StatelessWidget {
  static const LatLng _defaultCenter = LatLng(24.8607, 67.0011);

  final VoidCallback onTap;
  final LatLng? selectedLocation;
  final String? venueName;

  const MapPinCard({
    super.key,
    required this.onTap,
    this.selectedLocation,
    this.venueName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF1B2D21) : const Color(0xFFE9F3EB);
    final borderColor = isDark
        ? const Color(0xFF284831)
        : const Color(0xFFCCE4D1);

    final location = selectedLocation ?? _defaultCenter;
    final hasCustomPin = selectedLocation != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: _MapPreview(
              location: location,
              hasCustomPin: hasCustomPin,
              venueName: venueName,
              pinColor: theme.colorScheme.error,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPreview extends StatefulWidget {
  final LatLng location;
  final bool hasCustomPin;
  final String? venueName;
  final Color pinColor;

  const _MapPreview({
    required this.location,
    required this.hasCustomPin,
    required this.venueName,
    required this.pinColor,
  });

  @override
  State<_MapPreview> createState() => _MapPreviewState();
}

class _MapPreviewState extends State<_MapPreview>
    with TickerProviderStateMixin {
  late final AnimatedMapController _animatedMapController =
      AnimatedMapController(
        vsync: this,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
        cancelPreviousAnimations: true,
      );

  @override
  void didUpdateWidget(covariant _MapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location ||
        oldWidget.hasCustomPin != widget.hasCustomPin) {
      _animatedMapController.animateTo(
        dest: widget.location,
        zoom: widget.hasCustomPin ? 15 : 12.5,
      );
    }
  }

  @override
  void dispose() {
    _animatedMapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trimmedName = widget.venueName?.trim() ?? '';
    final displayName = trimmedName.isNotEmpty
        ? trimmedName
        : (widget.hasCustomPin
              ? 'Pinned location'
              : 'Tap map to select venue location');
    final actionLabel = widget.hasCustomPin ? 'Change' : 'Select';

    return SizedBox(
      width: double.infinity,
      height: 155,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: FlutterMap(
              mapController: _animatedMapController.mapController,
              options: MapOptions(
                initialCenter: widget.location,
                initialZoom: widget.hasCustomPin ? 15 : 12.5,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                  maxNativeZoom: 19,
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.location,
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.location_on,
                        size: 36,
                        color: widget.pinColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 22, 12, 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    actionLabel,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '© OpenStreetMap',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 8.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
