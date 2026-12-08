import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../../models/location_selection.dart';
import '../../../services/geocoding_service.dart';
import '../../../theme/app_theme.dart';
import '../../auth/widgets/custom_button.dart';

class LocationPickerView extends StatefulWidget {
  final GeocodingService? geocodingService;

  const LocationPickerView({super.key, this.geocodingService});

  @override
  State<LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<LocationPickerView>
    with TickerProviderStateMixin {
  static const LatLng _karachi = LatLng(24.8607, 67.0011);

  late final AnimatedMapController _animatedMapController =
      AnimatedMapController(
        vsync: this,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
        cancelPreviousAnimations: true,
      );
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  late final GeocodingService _geocoding =
      widget.geocodingService ?? GeocodingService();
  late final bool _ownsGeocoding = widget.geocodingService == null;

  Timer? _debounce;
  Timer? _searchDebounce;
  late final LatLng _initialCenter;
  late final double _initialZoom;
  LatLng _center = _karachi;
  String _address = '';
  bool _isResolving = false;
  bool _hasAddressError = false;
  bool _isLocating = false;
  bool _isSearching = false;
  String? _searchError;
  List<PlaceSearchResult> _searchResults = const [];
  int _requestToken = 0;
  int _searchToken = 0;

  @override
  void initState() {
    super.initState();

    final arguments = Get.arguments;
    final args = arguments is LocationPickerArgs ? arguments : null;

    final initial = args?.initialSelection;
    _initialCenter = initial ?? _karachi;
    _initialZoom = initial != null ? 16 : 13;
    _center = _initialCenter;
    _address = args?.initialVenueName?.trim() ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_address.isEmpty) {
        _resolveAddress(_center);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchDebounce?.cancel();
    if (_ownsGeocoding) {
      _geocoding.dispose();
    }
    _animatedMapController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    _center = camera.center;
    if (!hasGesture) return;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _resolveAddress(_center);
    });
  }

  Future<void> _resolveAddress(LatLng point) async {
    final token = ++_requestToken;
    setState(() {
      _isResolving = true;
      _hasAddressError = false;
      _address = '';
    });

    final result = await _geocoding.reverse(point);
    if (!mounted || token != _requestToken) return;

    setState(() {
      _isResolving = false;
      if (result == null) {
        _hasAddressError = true;
      } else {
        _address = result.shortName;
      }
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final trimmed = value.trim();

    if (trimmed.length < 2) {
      ++_searchToken;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchError = null;
      });
      return;
    }

    setState(() {});
    _searchDebounce = Timer(const Duration(milliseconds: 600), () {
      _runSearch(dismissKeyboard: false);
    });
  }

  Future<void> _runSearch({bool dismissKeyboard = true}) async {
    _searchDebounce?.cancel();
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      ++_searchToken;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchError = null;
      });
      return;
    }

    if (dismissKeyboard) {
      _searchFocus.unfocus();
    }
    final token = ++_searchToken;
    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    final results = await _geocoding.search(query);
    if (!mounted || token != _searchToken) return;

    setState(() {
      _isSearching = false;
      _searchResults = results;
      _searchError = results.isEmpty
          ? 'No places found. Try a different name.'
          : null;
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    ++_searchToken;
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _searchResults = const [];
      _searchError = null;
    });
  }

  void _selectSearchResult(PlaceSearchResult result) {
    _searchDebounce?.cancel();
    ++_searchToken;
    _searchFocus.unfocus();
    setState(() {
      _isSearching = false;
      _searchResults = const [];
      _searchError = null;
      _address = _shortenDisplayName(result.displayName);
      _hasAddressError = false;
      _center = result.point;
    });
    _animatedMapController.animateTo(dest: result.point, zoom: 16);
  }

  Future<void> _goToMyLocation() async {
    if (_isLocating) return;

    setState(() => _isLocating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMessage('Location services are disabled. Please enable GPS.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission denied. You can still pan the map manually.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;

      final point = LatLng(position.latitude, position.longitude);
      setState(() => _center = point);
      unawaited(_animatedMapController.animateTo(dest: point, zoom: 16));
      await _resolveAddress(point);
    } catch (_) {
      _showMessage('Could not get your current location.');
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  void _useLocation() {
    final name = _address.trim().isEmpty ? 'Pinned location' : _address.trim();
    Navigator.of(
      context,
    ).pop(LocationSelection(point: _center, venueName: name));
  }

  void _showMessage(String message) {
    if (!mounted) return;
    Get.snackbar(
      'Location',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Theme.of(context).colorScheme.error,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  String _shortenDisplayName(String displayName) {
    final parts = displayName
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .take(3)
        .toList();
    return parts.isEmpty ? displayName : parts.join(', ');
  }

  String get _addressLine {
    if (_isResolving) return 'Finding address…';
    if (_address.trim().isNotEmpty) return _address;
    if (_hasAddressError) {
      return 'Could not fetch the address — you can still use this pin.';
    }
    return 'Move the map to place the pin';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _animatedMapController.mapController,
              options: MapOptions(
                initialCenter: _initialCenter,
                initialZoom: _initialZoom,
                minZoom: 3,
                maxZoom: 19,
                onPositionChanged: _onPositionChanged,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                  maxNativeZoom: 19,
                ),
              ],
            ),
          ),

          // Fixed centre pin.
          IgnorePointer(
            child: Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: const Offset(0, -24),
                child: Icon(
                  Icons.location_on,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          ),

          // Search bar and results.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _CircleIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          color: theme.colorScheme.onSurface,
                          background: customColors.cardBackground,
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Material(
                            color: customColors.cardBackground,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(16),
                            clipBehavior: Clip.antiAlias,
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              textInputAction: TextInputAction.search,
                              onChanged: _onSearchChanged,
                              onSubmitted: (_) => _runSearch(),
                              onTapOutside: (_) => _searchFocus.unfocus(),
                              style: GoogleFonts.poppins(
                                color: theme.colorScheme.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search for a venue or place',
                                filled: false,
                                isDense: true,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_searchController.text.isNotEmpty)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.close,
                                          size: 18,
                                        ),
                                        onPressed: _clearSearch,
                                      ),
                                    if (_isSearching)
                                      const Padding(
                                        padding: EdgeInsets.all(13),
                                        child: SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    else
                                      IconButton(
                                        icon: const Icon(
                                          Icons.search,
                                          size: 20,
                                        ),
                                        onPressed: _runSearch,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_searchResults.isNotEmpty || _searchError != null) ...[
                      const SizedBox(height: 8),
                      Material(
                        color: customColors.cardBackground,
                        elevation: 4,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: _searchResults.isNotEmpty
                              ? ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: _searchResults.length,
                                  separatorBuilder: (_, _) => Divider(
                                    height: 1,
                                    color: customColors.inputBorder,
                                  ),
                                  itemBuilder: (context, index) {
                                    final result = _searchResults[index];
                                    return ListTile(
                                      dense: true,
                                      leading: Icon(
                                        Icons.place_outlined,
                                        size: 20,
                                        color: theme.colorScheme.primary,
                                      ),
                                      title: Text(
                                        _shortenDisplayName(
                                          result.displayName,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: theme.colorScheme.onSurface,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        result.displayName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: customColors.textMuted,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                      onTap: () =>
                                          _selectSearchResult(result),
                                    );
                                  },
                                )
                              : Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    _searchError!,
                                    style: GoogleFonts.poppins(
                                      color: customColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Address preview and confirm action.
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                decoration: BoxDecoration(
                  color: customColors.cardBackground,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: customColors.cardShadow,
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.place,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _addressLine,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: theme.colorScheme.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: Material(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.12,
                            ),
                            shape: const CircleBorder(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: _isLocating ? null : _goToMyLocation,
                              child: Center(
                                child: _isLocating
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        Icons.my_location,
                                        size: 20,
                                        color: theme.colorScheme.primary,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Use this location',
                      onPressed: _useLocation,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: GoogleFonts.poppins(
                          color: customColors.textPlaceholder,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: background,
        elevation: 4,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
