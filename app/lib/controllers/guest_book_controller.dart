import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../views/host/guest-book/widgets/guest_list_card.dart';
import '../views/host/guest-book/widgets/seating_models.dart';
import 'auth_controller.dart';
import 'event_controller.dart';

enum GuestFilter { all, accepted, pending, cancelled }

enum GuestBookTab { guestList, seating }

class GuestBookController extends GetxController {
  // Navigation tab (Guest List vs Seating)
  final Rx<GuestBookTab> selectedTab = GuestBookTab.guestList.obs;

  // Guest list filters
  final Rx<GuestFilter> selectedFilter = GuestFilter.all.obs;

  // Text controllers for inviting a guest
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController partySizeController =
      TextEditingController(text: '1');
  final RxnString selectedEventId = RxnString();

  // Text & selection controllers for Adding/Editing a table
  final TextEditingController tableNameController = TextEditingController();
  final TextEditingController seatCapacityController =
      TextEditingController(text: '8');
  final Rx<TableShape> selectedTableShape = TableShape.round.obs;

  // Text & selection controllers for Batch Table Setup
  final TextEditingController batchTableCountController =
      TextEditingController(text: '4');
  final TextEditingController batchCapacityController =
      TextEditingController(text: '8');
  final Rx<TableShape> batchTableShape = TableShape.round.obs;

  // Reactive guests list (starts empty; populated via Host invites or Guest RSVPs)
  final RxList<GuestItem> guests = <GuestItem>[].obs;

  // Reactive seating tables list (starts empty; populated via event creation or Seating UI)
  final RxList<SeatingTable> tables = <SeatingTable>[].obs;

  // --- Computed Metrics for Guest List ---
  int get acceptedCount =>
      guests.where((g) => g.status == GuestStatus.accepted).length;

  int get pendingCount =>
      guests.where((g) => g.status == GuestStatus.pending).length;

  int get cancelledCount =>
      guests.where((g) => g.status == GuestStatus.cancelled).length;

  List<GuestItem> get filteredGuests {
    switch (selectedFilter.value) {
      case GuestFilter.accepted:
        return guests.where((g) => g.status == GuestStatus.accepted).toList();
      case GuestFilter.pending:
        return guests.where((g) => g.status == GuestStatus.pending).toList();
      case GuestFilter.cancelled:
        return guests.where((g) => g.status == GuestStatus.cancelled).toList();
      case GuestFilter.all:
      default:
        return guests.toList();
    }
  }

  // --- Computed Metrics for Seating ---
  int get totalTables => tables.length;

  int get totalCapacity => tables.fold(0, (sum, t) => sum + t.seatCapacity);

  int get totalOccupiedSeats =>
      tables.fold(0, (sum, t) => sum + getTableOccupiedSeats(t));

  int getTableOccupiedSeats(SeatingTable table) {
    int total = 0;
    for (final guestId in table.assignedGuestIds) {
      final guest = guests.firstWhereOrNull((g) => g.id == guestId);
      if (guest != null) {
        total += guest.partySize;
      }
    }
    return total;
  }

  int getTableAvailableSeats(SeatingTable table) {
    return (table.seatCapacity - getTableOccupiedSeats(table)).clamp(0, 999);
  }

  List<GuestItem> getGuestsForTable(SeatingTable table) {
    final List<GuestItem> list = [];
    for (final guestId in table.assignedGuestIds) {
      final guest = guests.firstWhereOrNull((g) => g.id == guestId);
      if (guest != null) {
        list.add(guest);
      }
    }
    return list;
  }

  List<GuestItem> get unseatedAcceptedGuests {
    final assignedIds = <String>{};
    for (final table in tables) {
      assignedIds.addAll(table.assignedGuestIds);
    }
    return guests
        .where(
          (g) =>
              g.status == GuestStatus.accepted && !assignedIds.contains(g.id),
        )
        .toList();
  }

  int get unseatedAcceptedGuestsCount => unseatedAcceptedGuests.length;

  bool canGuestFit(SeatingTable table, GuestItem guest) {
    return getTableAvailableSeats(table) >= guest.partySize;
  }

  Set<String> invitedEventIdsForGuest(String guestUserId) {
    return guests
        .where((g) => g.guestUserId == guestUserId && g.eventId.isNotEmpty)
        .map((g) => g.eventId)
        .toSet();
  }

  List<GuestItem> guestsForEvent(String eventId) {
    return guests.where((g) => g.eventId == eventId || g.eventId.isEmpty).toList();
  }

  // --- Action Methods ---
  void setTab(GuestBookTab tab) {
    selectedTab.value = tab;
  }

  void setFilter(GuestFilter filter) {
    selectedFilter.value = filter;
  }

  void resetInviteForm({String? eventId}) {
    nameController.clear();
    emailController.clear();
    partySizeController.text = '1';
    if (eventId != null && eventId.isNotEmpty) {
      selectedEventId.value = eventId;
    } else if (Get.isRegistered<EventController>()) {
      final events = Get.find<EventController>().events;
      selectedEventId.value = events.isNotEmpty ? events.first.id : null;
    } else {
      selectedEventId.value = null;
    }
  }

  void addGuestFromForm() {
    final name = nameController.text.trim();
    final party = int.tryParse(partySizeController.text.trim()) ?? 1;
    final email = emailController.text.trim();
    final eventId = selectedEventId.value ?? '';

    if (name.isNotEmpty) {
      inviteGuest(
        name: name,
        partySize: party > 0 ? party : 1,
        eventId: eventId,
        email: email,
      );
      resetInviteForm(eventId: eventId);
    }
  }

  GuestItem inviteGuest({
    required String name,
    required int partySize,
    required String eventId,
    String? email,
  }) {
    final cleanName = name.trim().isEmpty ? 'Guest User' : name.trim();
    final safeParty = partySize > 0 ? partySize : 1;

    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    final guestUser = auth?.registerOrGetGuestAccount(
      fullName: cleanName,
      email: email,
    );

    final guestUserId = guestUser?.id ?? '';
    final guestEmail = guestUser?.email ?? (email?.trim() ?? '');
    final guestPassword = guestUser?.password ?? '';

    if (guestUserId.isNotEmpty && eventId.isNotEmpty) {
      final existingIndex = guests.indexWhere(
        (g) => g.eventId == eventId && g.guestUserId == guestUserId,
      );
      if (existingIndex != -1) {
        final updated = guests[existingIndex].copyWith(
          name: cleanName,
          partySize: safeParty,
          email: guestEmail,
          password: guestPassword,
        );
        guests[existingIndex] = updated;
        guests.refresh();
        return updated;
      }
    }

    final item = GuestItem(
      id: 'g-${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      partySize: safeParty,
      status: GuestStatus.pending,
      eventId: eventId,
      guestUserId: guestUserId,
      email: guestEmail,
      password: guestPassword,
    );
    guests.insert(0, item);
    return item;
  }

  void syncGuestRsvp({
    required String guestId,
    required String guestName,
    String? eventId,
    required GuestStatus status,
  }) {
    final cleanName = guestName.trim().isEmpty ? 'Guest User' : guestName.trim();
    var existingIndex = guests.indexWhere(
      (g) =>
          (g.guestUserId == guestId || g.id == guestId) &&
          (eventId == null || g.eventId == eventId || g.eventId.isEmpty),
    );
    if (existingIndex == -1) {
      existingIndex = guests.indexWhere(
        (g) =>
            g.name.trim().toLowerCase() == cleanName.toLowerCase() &&
            (eventId == null || g.eventId == eventId || g.eventId.isEmpty),
      );
    }

    if (existingIndex != -1) {
      guests[existingIndex] = guests[existingIndex].copyWith(
        name: cleanName,
        status: status,
      );
      guests.refresh();
    } else {
      guests.insert(
        0,
        GuestItem(
          id: guestId,
          guestUserId: guestId,
          eventId: eventId ?? '',
          name: cleanName,
          partySize: 1,
          status: status,
        ),
      );
    }
  }

  void seedTablesIfEmpty({required int count, required int capacity}) {
    if (tables.isNotEmpty || count <= 0) return;
    batchAddTables(
      count: count,
      capacity: capacity > 0 ? capacity : 8,
      shape: TableShape.round,
    );
  }

  void resetTableForm([SeatingTable? existing]) {
    if (existing != null) {
      tableNameController.text = existing.name;
      seatCapacityController.text = existing.seatCapacity.toString();
      selectedTableShape.value = existing.shape;
    } else {
      final nextNumber = tables.length + 1;
      tableNameController.text = 'Table $nextNumber';
      seatCapacityController.text = '8';
      selectedTableShape.value = TableShape.round;
    }
  }

  void resetBatchForm() {
    batchTableCountController.text = '4';
    batchCapacityController.text = '8';
    batchTableShape.value = TableShape.round;
  }

  void addTable({
    required String name,
    required int capacity,
    required TableShape shape,
  }) {
    final table = SeatingTable(
      id: 't-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'Table ${tables.length + 1}' : name.trim(),
      seatCapacity: capacity > 0 ? capacity : 8,
      shape: shape,
    );
    tables.add(table);
  }

  void updateTable(
    String tableId, {
    required String name,
    required int capacity,
    required TableShape shape,
  }) {
    final index = tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      final old = tables[index];
      tables[index] = old.copyWith(
        name: name.trim().isEmpty ? old.name : name.trim(),
        seatCapacity: capacity > 0 ? capacity : old.seatCapacity,
        shape: shape,
      );
      tables.refresh();
    }
  }

  void deleteTable(String tableId) {
    tables.removeWhere((t) => t.id == tableId);
  }

  void batchAddTables({
    required int count,
    required int capacity,
    required TableShape shape,
  }) {
    final startNum = tables.length + 1;
    final int safeCount = count.clamp(1, 30);
    final int safeCapacity = capacity.clamp(2, 20);

    for (int i = 0; i < safeCount; i++) {
      final num = startNum + i;
      tables.add(
        SeatingTable(
          id: 't-${DateTime.now().millisecondsSinceEpoch}-$i',
          name: 'Table $num',
          shape: shape,
          seatCapacity: safeCapacity,
        ),
      );
    }
  }

  bool assignGuestToTable(String tableId, String guestId) {
    final tableIndex = tables.indexWhere((t) => t.id == tableId);
    if (tableIndex == -1) return false;

    final table = tables[tableIndex];
    final guest = guests.firstWhereOrNull((g) => g.id == guestId);
    if (guest == null) return false;

    if (!canGuestFit(table, guest)) {
      return false;
    }

    if (!table.assignedGuestIds.contains(guestId)) {
      table.assignedGuestIds.add(guestId);
      tables.refresh();
      return true;
    }
    return false;
  }

  void unassignGuestFromTable(String tableId, String guestId) {
    final tableIndex = tables.indexWhere((t) => t.id == tableId);
    if (tableIndex != -1) {
      tables[tableIndex].assignedGuestIds.remove(guestId);
      tables.refresh();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    partySizeController.dispose();
    tableNameController.dispose();
    seatCapacityController.dispose();
    batchTableCountController.dispose();
    batchCapacityController.dispose();
    super.onClose();
  }
}
