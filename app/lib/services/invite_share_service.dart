import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/event_controller.dart';
import '../models/event_invitation_design.dart';
import '../views/host/guest-book/widgets/guest_list_card.dart';

class InviteShareService {
  InviteShareService._();

  static String buildInviteMessage({
    AppEvent? event,
    required EventInvitationDesign design,
    GuestItem? guest,
  }) {
    final buffer = StringBuffer();

    final guestGreeting = (guest != null && guest.name.trim().isNotEmpty)
        ? 'Assalam-o-Alaikum ${guest.name.trim()},'
        : 'You are cordially invited!';
    buffer.writeln(guestGreeting);
    buffer.writeln();

    final eventTitle = event?.title.trim().isNotEmpty == true
        ? event!.title.trim()
        : design.name1.trim();
    final hostName = event?.hostName.trim().isNotEmpty == true
        ? event!.hostName.trim()
        : design.intro.trim();

    if (eventTitle.isNotEmpty) {
      buffer.writeln('Event: $eventTitle');
    }
    if (hostName.isNotEmpty) {
      buffer.writeln('Hosted by: $hostName');
    }

    final dateLine = event != null
        ? '${event.formattedShortDate} · ${event.timings}'
        : design.dateTime.trim();
    if (dateLine.isNotEmpty) {
      buffer.writeln('When: $dateLine');
    }

    final venueLine = event?.venue.trim().isNotEmpty == true
        ? event!.venue.trim()
        : design.venue.trim();
    if (venueLine.isNotEmpty) {
      buffer.writeln('Venue: $venueLine');
    }

    if (guest != null) {
      buffer.writeln('Party Size: ${guest.partySize}');
      if (guest.email.trim().isNotEmpty && guest.password.trim().isNotEmpty) {
        buffer.writeln();
        buffer.writeln('Sign in to Mehfil (Guest Signin) to view event details, photos, RSVP & gift registry:');
        buffer.writeln('Email: ${guest.email.trim()}');
        buffer.writeln('Password: ${guest.password.trim()}');
      }
    }

    return buffer.toString().trim();
  }

  static Future<void> shareOnWhatsApp(String message) async {
    final uri = Uri.https('wa.me', '/', {'text': message});
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _showError('Could not open WhatsApp.');
      }
    } catch (_) {
      _showError('Could not open WhatsApp.');
    }
  }

  static Future<void> shareCardAndMessage({
    required GlobalKey repaintBoundaryKey,
    required String message,
  }) async {
    try {
      final boundaryContext = repaintBoundaryKey.currentContext;
      if (boundaryContext == null) {
        await SharePlus.instance.share(ShareParams(text: message));
        return;
      }

      final boundary =
          boundaryContext.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        await SharePlus.instance.share(ShareParams(text: message));
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        await SharePlus.instance.share(ShareParams(text: message));
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              data.buffer.asUint8List(),
              mimeType: 'image/png',
              name: 'invitation.png',
            ),
          ],
          fileNameOverrides: const ['invitation.png'],
          text: message,
        ),
      );
    } catch (e) {
      _showError('Could not share invitation: $e');
    }
  }

  static Future<void> copyInviteMessage(
    String message, {
    String title = 'Copied',
    String subtitle = 'Invitation details & credentials copied to clipboard.',
  }) async {
    await Clipboard.setData(ClipboardData(text: message));
    Get.snackbar(
      title,
      subtitle,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  static void _showError(String message) {
    Get.snackbar(
      'Unable to Share',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }
}
