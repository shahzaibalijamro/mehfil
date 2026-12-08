import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';

import '../../../../controllers/event_controller.dart';
import '../../../../theme/app_theme.dart';

class TimelineCard extends StatelessWidget {
  final int activeTab;
  final String? venue;
  final double? latitude;
  final double? longitude;
  final List<EventActivityItem>? activities;
  final VoidCallback? onAddActivity;
  final ValueChanged<EventActivityItem>? onEditActivity;
  final ValueChanged<EventActivityItem>? onDeleteActivity;
  final List<String> photoPaths;
  final VoidCallback? onUploadPhotos;
  final ValueChanged<int>? onRemovePhoto;
  final bool isUploadingPhotos;

  const TimelineCard({
    super.key,
    required this.activeTab,
    this.venue,
    this.latitude,
    this.longitude,
    this.activities,
    this.onAddActivity,
    this.onEditActivity,
    this.onDeleteActivity,
    this.photoPaths = const [],
    this.onUploadPhotos,
    this.onRemovePhoto,
    this.isUploadingPhotos = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = context.customColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        color: customColors.cardBackground,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: customColors.cardShadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: _buildContent(context, theme, customColors),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    AppCustomColors customColors,
  ) {
    switch (activeTab) {
      case 1:
        // Photos Tab View
        return _buildPhotosTab(context, theme, customColors);
      case 2:
        // Venue Tab View
        final point = (latitude != null && longitude != null)
            ? LatLng(latitude!, longitude!)
            : null;
        return Column(
          children: [
            if (point != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 150,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      IgnorePointer(
                        child: FlutterMap(
                          key: ValueKey(
                            '${point.latitude.toStringAsFixed(5)},'
                            '${point.longitude.toStringAsFixed(5)}',
                          ),
                          options: MapOptions(
                            initialCenter: point,
                            initialZoom: 15,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.none,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.shahzaibalijamro.mehfil',
                              maxNativeZoom: 19,
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: point,
                                  width: 34,
                                  height: 34,
                                  child: Icon(
                                    Icons.location_on,
                                    size: 34,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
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
                ),
              ),
              const SizedBox(height: 12),
            ] else ...[
              Icon(
                Icons.place_outlined,
                size: 44,
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              'Venue Information',
              style: GoogleFonts.poppins(
                color: theme.colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              (venue != null && venue!.trim().isNotEmpty)
                  ? venue!
                  : 'Venue location not set yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: customColors.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        );
      case 0:
      default:
        // Timeline Tab View
        final hasEditableActivities =
            onAddActivity != null ||
            onEditActivity != null ||
            onDeleteActivity != null;
        final items = (activities != null && activities!.isNotEmpty)
            ? activities!
            : (hasEditableActivities
                  ? const <EventActivityItem>[]
                  : const [
                      EventActivityItem(
                        activity: 'Guest Arrival & Welcome',
                        time: '7:00 PM',
                      ),
                      EventActivityItem(
                        activity: 'Main Program & Dinner',
                        time: '8:30 PM',
                      ),
                    ]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (onAddActivity != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Event Timeline',
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.onSurface,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onAddActivity,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      'Add activity',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No activities added yet. Tap "Add activity" to build your timeline.',
                  style: GoogleFonts.poppins(
                    color: customColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              )
            else
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                _buildActivityItem(
                  theme: theme,
                  customColors: customColors,
                  item: items[i],
                ),
              ],
          ],
        );
    }
  }

  Widget _buildActivityItem({
    required ThemeData theme,
    required AppCustomColors customColors,
    required EventActivityItem item,
  }) {
    final canMutate = item.id.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.activity,
                style: GoogleFonts.poppins(
                  color: theme.colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.time,
                style: GoogleFonts.poppins(
                  color: customColors.textMuted,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        if (canMutate && onEditActivity != null)
          IconButton(
            onPressed: () => onEditActivity!(item),
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: customColors.textMuted,
            ),
          ),
        if (canMutate && onDeleteActivity != null)
          IconButton(
            onPressed: () => onDeleteActivity!(item),
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(),
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );
  }

  Widget _buildPhotosTab(
    BuildContext context,
    ThemeData theme,
    AppCustomColors customColors,
  ) {
    final canUpload = onUploadPhotos != null;

    if (photoPaths.isEmpty) {
      return Column(
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 44,
            color: theme.colorScheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 10),
          Text(
            'Event Gallery',
            style: GoogleFonts.poppins(
              color: theme.colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            canUpload
                ? 'No photos uploaded yet. Add photos from your gallery to share event memories.'
                : 'No photos have been shared for this event yet.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: customColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (canUpload) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: isUploadingPhotos ? null : onUploadPhotos,
                icon: isUploadingPhotos
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 20),
                label: Text(
                  isUploadingPhotos ? 'Selecting...' : 'Upload photos',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    }

    final photoCountLabel = photoPaths.length == 1
        ? '1 photo'
        : '${photoPaths.length} photos';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Event Gallery',
                    style: GoogleFonts.poppins(
                      color: theme.colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    photoCountLabel,
                    style: GoogleFonts.poppins(
                      color: customColors.textMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (canUpload)
              TextButton.icon(
                onPressed: isUploadingPhotos ? null : onUploadPhotos,
                icon: isUploadingPhotos
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: Text(
                  isUploadingPhotos ? 'Selecting...' : 'Add photos',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: photoPaths.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return _EventPhotoTile(
              path: photoPaths[index],
              customColors: customColors,
              primaryColor: theme.colorScheme.primary,
              onTap: () => _openFullScreenViewer(context, index),
              onRemove: onRemovePhoto != null
                  ? () => onRemovePhoto!(index)
                  : null,
            );
          },
        ),
      ],
    );
  }

  void _openFullScreenViewer(BuildContext context, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FullScreenPhotoViewer(
          initialIndex: initialIndex,
          photoPaths: photoPaths,
          onRemovePhoto: onRemovePhoto,
        ),
      ),
    );
  }
}

Widget _buildPlatformEventImage(
  String path, {
  required BoxFit fit,
  required Color fallbackColor,
  double fallbackIconSize = 28,
}) {
  final useNetworkImage =
      kIsWeb ||
      path.startsWith('blob:') ||
      path.startsWith('http://') ||
      path.startsWith('https://');

  Widget errorFallback(BuildContext context, Object error, StackTrace? stack) {
    return Center(
      child: Icon(
        Icons.image_outlined,
        color: fallbackColor,
        size: fallbackIconSize,
      ),
    );
  }

  return useNetworkImage
      ? Image.network(path, fit: fit, errorBuilder: errorFallback)
      : Image.file(File(path), fit: fit, errorBuilder: errorFallback);
}

class _EventPhotoTile extends StatelessWidget {
  final String path;
  final AppCustomColors customColors;
  final Color primaryColor;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const _EventPhotoTile({
    required this.path,
    required this.customColors,
    required this.primaryColor,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            color: customColors.roleSwitchBackground,
            child: InkWell(
              onTap: onTap,
              child: _buildPlatformEventImage(
                path,
                fit: BoxFit.cover,
                fallbackColor: primaryColor.withValues(alpha: 0.65),
              ),
            ),
          ),
          if (onRemove != null)
            Positioned(
              top: 5,
              right: 5,
              child: Material(
                color: Colors.black.withValues(alpha: 0.62),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FullScreenPhotoViewer extends StatefulWidget {
  final int initialIndex;
  final List<String> photoPaths;
  final ValueChanged<int>? onRemovePhoto;

  const _FullScreenPhotoViewer({
    required this.initialIndex,
    required this.photoPaths,
    this.onRemovePhoto,
  });

  @override
  State<_FullScreenPhotoViewer> createState() => _FullScreenPhotoViewerState();
}

class _FullScreenPhotoViewerState extends State<_FullScreenPhotoViewer> {
  late final PageController _pageController;
  late List<String> _photos;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _photos = List<String>.from(widget.photoPaths);
    _currentIndex = widget.initialIndex.clamp(
      0,
      _photos.isEmpty ? 0 : _photos.length - 1,
    );
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleRemoveCurrent() {
    final onRemove = widget.onRemovePhoto;
    if (onRemove == null || _photos.isEmpty) return;

    final removedIndex = _currentIndex;
    onRemove(removedIndex);

    setState(() {
      _photos.removeAt(removedIndex);
      if (_photos.isEmpty) {
        Navigator.of(context).pop();
        return;
      }
      if (_currentIndex >= _photos.length) {
        _currentIndex = _photos.length - 1;
      }
    });

    if (_photos.isNotEmpty && _pageController.hasClients) {
      _pageController.jumpToPage(_currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _photos.isEmpty
              ? 'Photo'
              : '${_currentIndex + 1} / ${_photos.length}',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (widget.onRemovePhoto != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Remove photo',
              onPressed: _handleRemoveCurrent,
            ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _photos.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: _buildPlatformEventImage(
                _photos[index],
                fit: BoxFit.contain,
                fallbackColor: Colors.white54,
                fallbackIconSize: 48,
              ),
            ),
          );
        },
      ),
    );
  }
}
