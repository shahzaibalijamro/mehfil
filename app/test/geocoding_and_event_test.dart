import 'dart:convert';

import 'package:app/controllers/event_controller.dart';
import 'package:app/controllers/guest_home_controller.dart';
import 'package:app/services/geocoding_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('GeocodingService', () {
    test(
      'reverse extracts top-level POI name + locality and caches by 4 decimals',
      () async {
        int callCount = 0;
        final client = MockClient((request) async {
          callCount++;
          expect(request.url.host, 'nominatim.openstreetmap.org');
          expect(request.url.path, '/reverse');
          expect(
            request.headers['User-Agent'],
            'MehfilApp/1.0 (com.shahzaibalijamro.mehfil)',
          );
          return http.Response(
            jsonEncode({
              'name': 'Pearl Continental Hotel',
              'display_name': 'Pearl Continental Hotel, Club Road, Civil Lines, Karachi, Pakistan',
              'address': {
                'road': 'Club Road',
                'suburb': 'Civil Lines',
                'city': 'Karachi',
              },
            }),
            200,
          );
        });

        final service = GeocodingService(client: client);
        addTearDown(service.dispose);

        final first = await service.reverse(const LatLng(24.84821, 67.02451));
        expect(first, isNotNull);
        expect(first!.shortName, 'Pearl Continental Hotel, Civil Lines');
        expect(
          first.fullAddress,
          'Pearl Continental Hotel, Club Road, Civil Lines, Karachi, Pakistan',
        );
        expect(callCount, 1);

        // Rounds to 4 decimals -> same cache key, no second HTTP call.
        final second = await service.reverse(const LatLng(24.84824, 67.02454));
        expect(second?.shortName, first.shortName);
        expect(callCount, 1);
      },
    );

    test('reverse falls back to first 3 display_name segments when address is absent', () async {
      final client = MockClient((_) async {
        return http.Response(
          jsonEncode({
            'display_name':
                'Clifton Block 2, Clifton, Karachi, Sindh, Pakistan',
          }),
          200,
        );
      });

      final service = GeocodingService(client: client);
      addTearDown(service.dispose);

      final result = await service.reverse(const LatLng(24.81, 67.03));
      expect(result, isNotNull);
      expect(result!.shortName, 'Clifton Block 2, Clifton, Karachi');
    });

    test('reverse returns null on HTTP error or exception', () async {
      final client = MockClient((_) async => http.Response('error', 500));
      final service = GeocodingService(client: client);
      addTearDown(service.dispose);

      final result = await service.reverse(const LatLng(24.86, 67.00));
      expect(result, isNull);
    });

    test('search parses results and skips empty queries', () async {
      int callCount = 0;
      final client = MockClient((request) async {
        callCount++;
        expect(request.url.path, '/search');
        expect(request.url.queryParameters['q'], 'Frere Hall');
        return http.Response(
          jsonEncode([
            {
              'lat': '24.8473',
              'lon': '67.0329',
              'display_name': 'Frere Hall, Fatima Jinnah Road, Karachi',
            },
            {'lat': 'invalid', 'lon': '67.0', 'display_name': 'Ignored'},
          ]),
          200,
        );
      });

      final service = GeocodingService(client: client);
      addTearDown(service.dispose);

      expect(await service.search('   '), isEmpty);
      expect(callCount, 0);

      final results = await service.search('Frere Hall');
      expect(results, hasLength(1));
      expect(
        results.first.displayName,
        'Frere Hall, Fatima Jinnah Road, Karachi',
      );
      expect(results.first.point.latitude, closeTo(24.8473, 0.0001));
      expect(results.first.point.longitude, closeTo(67.0329, 0.0001));
      expect(callCount, 1);

      // Cached search query returns immediately without another HTTP request.
      final cachedResults = await service.search('  frere hall ');
      expect(cachedResults, hasLength(1));
      expect(callCount, 1);
    });
  });

  group('EventController & GuestHomeController coordinates', () {
    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
    });

    test('createEvent stores eventDate at 7:00 PM and coordinates, and maps to GuestInvitationItem', () {
      final eventController = Get.put(EventController());
      final guestHomeController = Get.put(GuestHomeController());

      final created = eventController.createEvent(
        hostName: 'Ali Khan',
        email: 'ali@example.com',
        phone: '+92 300 0000000',
        eventDate: DateTime(2027, 4, 15),
        totalGuests: 80,
        guestsPerTable: 8,
        functionType: 'Wedding',
        venue: 'Mohatta Palace',
        latitude: 24.8141,
        longitude: 67.0326,
      );

      expect(created.day, '15');
      expect(created.month, 'APR');
      expect(created.year, '2027');
      expect(created.eventDate, DateTime(2027, 4, 15, 19, 0));
      expect(created.venue, 'Mohatta Palace');
      expect(created.latitude, 24.8141);
      expect(created.longitude, 67.0326);
      expect(created.tablesCount, 10);

      // Updating venue text preserves coordinates.
      eventController.updateEvent(
        id: created.id,
        eventDateText: '15 Apr 2027',
        timings: '8:00 PM – 11:30 PM',
        location: 'Mohatta Palace Garden',
        guests: 80,
        tables: 10,
      );
      final updated = eventController.getById(created.id)!;
      expect(updated.venue, 'Mohatta Palace Garden');
      expect(updated.latitude, 24.8141);
      expect(updated.longitude, 67.0326);

      final invitation = guestHomeController.invitations.first;
      expect(invitation.venue, 'Mohatta Palace Garden');
      expect(invitation.latitude, 24.8141);
      expect(invitation.longitude, 67.0326);
    });
  });
}
