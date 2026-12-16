import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class ReverseGeocodeResult {
  final String shortName;
  final String fullAddress;

  const ReverseGeocodeResult({
    required this.shortName,
    required this.fullAddress,
  });
}

class PlaceSearchResult {
  final String displayName;
  final LatLng point;

  const PlaceSearchResult({required this.displayName, required this.point});
}

/// Thin client for the public Nominatim (OpenStreetMap) geocoding API.
///
/// Nominatim's usage policy asks for an identifying User-Agent and at most one
/// request per second, so requests are serialized and throttled here.
class GeocodingService {
  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  static const String _userAgent =
      'MehfilApp/1.0 (com.shahzaibalijamro.mehfil)';
  static const Duration _minRequestGap = Duration(milliseconds: 1100);
  static const Duration _timeout = Duration(seconds: 8);

  final http.Client _client;
  final Map<String, ReverseGeocodeResult> _reverseCache = {};
  final Map<String, List<PlaceSearchResult>> _searchCache = {};
  Future<void> _requestQueue = Future<void>.value();
  DateTime _lastRequestAt = DateTime.fromMillisecondsSinceEpoch(0);

  Future<ReverseGeocodeResult?> reverse(LatLng point) async {
    final key = _cacheKey(point);
    final cached = _reverseCache[key];
    if (cached != null) return cached;

    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': point.latitude.toString(),
      'lon': point.longitude.toString(),
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    final json = await _getJson(uri);
    if (json is! Map<String, dynamic>) return null;

    final displayName = (json['display_name'] as String?)?.trim();
    if (displayName == null || displayName.isEmpty) return null;

    final result = ReverseGeocodeResult(
      shortName: _shortName(
        json['address'],
        displayName,
        topLevelName: json['name'] as String?,
      ),
      fullAddress: displayName,
    );

    if (_reverseCache.length >= 40) {
      _reverseCache.remove(_reverseCache.keys.first);
    }
    _reverseCache[key] = result;
    return result;
  }

  Future<List<PlaceSearchResult>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    final cacheKey = trimmed.toLowerCase();
    final cached = _searchCache[cacheKey];
    if (cached != null) return cached;

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'q': trimmed,
      'limit': '5',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    final json = await _getJson(uri);
    if (json is! List) return const [];

    final results = <PlaceSearchResult>[];
    for (final item in json) {
      if (item is! Map<String, dynamic>) continue;

      final latitude = double.tryParse(item['lat']?.toString() ?? '');
      final longitude = double.tryParse(item['lon']?.toString() ?? '');
      final displayName = (item['display_name'] as String?)?.trim();

      if (latitude == null ||
          longitude == null ||
          displayName == null ||
          displayName.isEmpty) {
        continue;
      }

      results.add(
        PlaceSearchResult(
          displayName: displayName,
          point: LatLng(latitude, longitude),
        ),
      );
    }

    if (_searchCache.length >= 30) {
      _searchCache.remove(_searchCache.keys.first);
    }
    _searchCache[cacheKey] = results;
    return results;
  }

  Future<Object?> _getJson(Uri uri) {
    final request = _requestQueue
        .then<Object?>((_) async {
          await _throttle();
          final response = await _client
              .get(
                uri,
                headers: const {
                  'User-Agent': _userAgent,
                  'Accept': 'application/json',
                },
              )
              .timeout(_timeout);

          if (response.statusCode != 200) return null;
          return jsonDecode(response.body);
        })
        .catchError((Object _) => null);

    _requestQueue = request.then<void>((_) {});
    return request;
  }

  Future<void> _throttle() async {
    final elapsed = DateTime.now().difference(_lastRequestAt);
    if (elapsed < _minRequestGap) {
      await Future<void>.delayed(_minRequestGap - elapsed);
    }
    _lastRequestAt = DateTime.now();
  }

  String _cacheKey(LatLng point) =>
      '${point.latitude.toStringAsFixed(4)},'
      '${point.longitude.toStringAsFixed(4)}';

  String _shortName(
    Object? address,
    String displayName, {
    String? topLevelName,
  }) {
    if (address is Map<String, dynamic>) {
      final primary = _firstNonEmpty([
        topLevelName,
        address['name'],
        address['building'],
        address['amenity'],
        address['shop'],
        address['leisure'],
        address['tourism'],
        address['road'],
      ]);
      final locality = _firstNonEmpty([
        address['suburb'],
        address['neighbourhood'],
        address['city'],
        address['town'],
        address['village'],
        address['state'],
      ]);

      final parts = <String>[];
      if (primary != null) parts.add(primary);
      if (locality != null && locality != primary) parts.add(locality);
      if (parts.isNotEmpty) return parts.join(', ');
    }

    final fallback = displayName
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .take(3)
        .join(', ');
    return fallback.isEmpty ? 'Pinned location' : fallback;
  }

  String? _firstNonEmpty(List<Object?> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  void dispose() {
    _client.close();
  }
}
