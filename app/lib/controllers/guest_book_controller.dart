import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/apis.dart';
import '../services/api_client.dart';
import '../views/host/guest-book/widgets/guest_list_card.dart';
import '../views/host/guest-book/widgets/seating_models.dart';
import 'event_controller.dart';

enum GuestFilter { all, accepted, pending, cancelled }

enum GuestBookTab { guestList, seating }

class GuestBookController extends GetxController {
  final Rx<GuestBookTab> selectedTab = GuestBookTab.guestList.obs;
  final Rx<GuestFilter> selectedFilter = GuestFilter.all.obs;

  final RxnString activeEventId = RxnString();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController partySizeController =
      TextEditingController(text: '1');
  final RxnString selectedEventId = RxnString();

  final TextEditingController tableNameController = TextEditingController();
  final TextEditingController seatCapacityController =
      TextEditingController(text: '8');
  final Rx<TableShape> selectedTableShape = TableShape.round.obs;

  final TextEditingController batchTableCountController =
      TextEditingController(text: '4');
  final TextEditingController batchCapacityController =
      TextEditingController(text: '8');
  final Rx<TableShape> batchTableShape = TableShape.round.obs;

  final RxList<GuestItem> guests = <GuestItem>[].obs;
  final RxList<SeatingTable> tables = <SeatingTable>[].obs;

  // Keeps one-time passwords generated during this session for easy sharing
  final Map<String, String> _sessionTempPasswords = <String, String>{};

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
        return guests.toList();
    }
  }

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

  List<GuestItem> guestsForEvent(String eventId) {
    return guests
        .where((g) => g.eventId == eventId || g.eventId.isEmpty)
        .toList();
  }

  void setTab(GuestBookTab tab) {
    selectedTab.value = tab;
  }

  void setFilter(GuestFilter filter) {
    selectedFilter.value = filter;
  }

  void clearAll() {
    guests.clear();
    tables.clear();
    activeEventId.value = null;
    selectedEventId.value = null;
    errorMessage.value = null;
    _sessionTempPasswords.clear();
  }

  Future<void> ensureLoadedForFirstEvent() async {
    if (!Get.isRegistered<EventController>()) return;
    final eventCtrl = Get.find<EventController>();
    if (eventCtrl.events.isEmpty && ApiClient.instance.hasTokens) {
      await eventCtrl.fetchEvents();
    }
    if (eventCtrl.events.isEmpty) {
      guests.clear();
      tables.clear();
      activeEventId.value = null;
      return;
    }

    final current = activeEventId.value;
    final stillExists =
        current != null && eventCtrl.events.any((e) => e.id == current);
    final targetId = stillExists ? current : eventCtrl.events.first.id;
    await loadForEvent(targetId);
  }

  Future<void> refreshActiveEvent() async {
    final target = activeEventId.value;
    if (target == null || target.isEmpty) {
      await ensureLoadedForFirstEvent();
      return;
    }
    await loadForEvent(target);
  }

  Future<void> loadForEvent(String eventId) async {
    if (eventId.isEmpty || !ApiClient.instance.hasTokens) return;
    activeEventId.value = eventId;
    selectedEventId.value = eventId;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final results = await Future.wait([
        ApiClient.instance.get(APIENDPOINTS.eventGuests(eventId)),
        ApiClient.instance.get(APIENDPOINTS.eventTables(eventId)),
      ]);

      final guestData = results[0]['data'] as Map<String, dynamic>?;
      final rawGuests = guestData?['guests'] as List<dynamic>? ?? const [];
      final loadedGuests = rawGuests.whereType<Map<String, dynamic>>().map((g) {
        final id = (g['_id'] ?? g['id'] ?? '').toString();
        return GuestItem.fromJson(
          g,
          temporaryPassword: _sessionTempPasswords[id],
        );
      }).toList();

      final tableData = results[1]['data'] as Map<String, dynamic>?;
      final rawTables = tableData?['tables'] as List<dynamic>? ?? const [];
      final loadedTables = rawTables
          .whereType<Map<String, dynamic>>()
          .map(SeatingTable.fromJson)
          .toList();

      guests.assignAll(loadedGuests);
      tables.assignAll(loadedTables);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Unable to load guest book.';
    } finally {
      isLoading.value = false;
    }
  }

  void resetInviteForm({String? eventId}) {
    nameController.clear();
    emailController.clear();
    partySizeController.text = '1';
    if (eventId != null && eventId.isNotEmpty) {
      selectedEventId.value = eventId;
    } else if (activeEventId.value != null &&
        activeEventId.value!.isNotEmpty) {
      selectedEventId.value = activeEventId.value;
    } else if (Get.isRegistered<EventController>()) {
      final events = Get.find<EventController>().events;
      selectedEventId.value = events.isNotEmpty ? events.first.id : null;
    } else {
      selectedEventId.value = null;
    }
  }

  Future<GuestItem> inviteGuest({
    required String name,
    required int partySize,
    required String eventId,
    String? email,
  }) async {
    final targetEventId = eventId.isNotEmpty
        ? eventId
        : (activeEventId.value ?? '');
    if (targetEventId.isEmpty) {
      throw const ApiException(
        400,
        'Please create or select an event before inviting guests.',
      );
    }

    final cleanName = name.trim().isEmpty ? 'Guest User' : name.trim();
    final safeParty = partySize > 0 ? partySize : 1;
    final cleanEmail = email?.trim() ?? '';

    final res = await ApiClient.instance.post(
      APIENDPOINTS.eventGuests(targetEventId),
      body: {
        'name': cleanName,
        'partySize': safeParty,
        if (cleanEmail.isNotEmpty) 'email': cleanEmail,
      },
    );

    final data = res['data'] as Map<String, dynamic>?;
    final guestJson = data?['guest'] as Map<String, dynamic>?;
    final tempPassword = data?['temporaryPassword'] as String?;
    if (guestJson == null) {
      throw const ApiException(500, 'Unexpected server response.');
    }

    final item = GuestItem.fromJson(
      guestJson,
      temporaryPassword: tempPassword,
    );
    if (tempPassword != null && tempPassword.isNotEmpty) {
      _sessionTempPasswords[item.id] = tempPassword;
    }

    if (activeEventId.value == targetEventId) {
      final existingIdx = guests.indexWhere((g) => g.id == item.id);
      if (existingIdx != -1) {
        guests[existingIdx] = item;
        guests.refresh();
      } else {
        guests.insert(0, item);
      }
    }

    return item;
  }

  Future<GuestItem?> resetGuestCredentials({
    required String eventId,
    required String guestId,
  }) async {
    final targetEventId = eventId.isNotEmpty
        ? eventId
        : (activeEventId.value ?? '');
    if (targetEventId.isEmpty) return null;

    final res = await ApiClient.instance.post(
      APIENDPOINTS.eventGuestResetCredentials(targetEventId, guestId),
    );
    final data = res['data'] as Map<String, dynamic>?;
    final tempPassword = data?['temporaryPassword'] as String?;
    final email = data?['email'] as String?;
    if (tempPassword == null || tempPassword.isEmpty) return null;

    _sessionTempPasswords[guestId] = tempPassword;
    final idx = guests.indexWhere((g) => g.id == guestId);
    if (idx != -1) {
      final updated = guests[idx].copyWith(
        email: email ?? guests[idx].email,
        password: tempPassword,
      );
      guests[idx] = updated;
      guests.refresh();
      return updated;
    }
    return null;
  }

  Future<String?> removeGuest(String eventId, String guestId) async {
    final targetEventId = eventId.isNotEmpty
        ? eventId
        : (activeEventId.value ?? '');
    if (targetEventId.isEmpty) return 'No event selected.';

    try {
      await ApiClient.instance.delete(
        APIENDPOINTS.eventGuestById(targetEventId, guestId),
      );
      guests.removeWhere((g) => g.id == guestId);
      for (final table in tables) {
        table.assignedGuestIds.remove(guestId);
      }
      tables.refresh();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not remove guest.';
    }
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

  Future<String?> addTable({
    required String name,
    required int capacity,
    required TableShape shape,
  }) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'Please select or create an event first.';

    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.eventTables(eventId),
        body: {
          'name': name.trim().isEmpty ? 'Table ${tables.length + 1}' : name.trim(),
          'seatCapacity': capacity > 0 ? capacity : 8,
          'shape': shape == TableShape.rectangular ? 'rectangular' : 'round',
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final tableJson = data?['table'] as Map<String, dynamic>?;
      if (tableJson != null) {
        tables.add(SeatingTable.fromJson(tableJson));
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not create table.';
    }
  }

  Future<String?> updateTable(
    String tableId, {
    required String name,
    required int capacity,
    required TableShape shape,
  }) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'No event selected.';

    try {
      final res = await ApiClient.instance.patch(
        APIENDPOINTS.eventTableById(eventId, tableId),
        body: {
          if (name.trim().isNotEmpty) 'name': name.trim(),
          'seatCapacity': capacity > 0 ? capacity : 8,
          'shape': shape == TableShape.rectangular ? 'rectangular' : 'round',
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final tableJson = data?['table'] as Map<String, dynamic>?;
      if (tableJson != null) {
        final updated = SeatingTable.fromJson(tableJson);
        final index = tables.indexWhere((t) => t.id == tableId);
        if (index != -1) {
          tables[index] = updated;
          tables.refresh();
        }
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update table.';
    }
  }

  Future<String?> deleteTable(String tableId) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'No event selected.';

    try {
      await ApiClient.instance.delete(
        APIENDPOINTS.eventTableById(eventId, tableId),
      );
      tables.removeWhere((t) => t.id == tableId);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not delete table.';
    }
  }

  Future<String?> batchAddTables({
    required int count,
    required int capacity,
    required TableShape shape,
  }) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'Please select or create an event first.';

    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.eventTablesBatch(eventId),
        body: {
          'count': count.clamp(1, 30),
          'seatCapacity': capacity.clamp(2, 30),
          'shape': shape == TableShape.rectangular ? 'rectangular' : 'round',
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      final rawTables = data?['tables'] as List<dynamic>? ?? const [];
      tables.addAll(
        rawTables
            .whereType<Map<String, dynamic>>()
            .map(SeatingTable.fromJson),
      );
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not generate tables.';
    }
  }

  Future<String?> assignGuestToTable(String tableId, String guestId) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'No event selected.';

    try {
      final res = await ApiClient.instance.post(
        APIENDPOINTS.eventTableAssign(eventId, tableId),
        body: {'guestId': guestId},
      );
      final data = res['data'] as Map<String, dynamic>?;
      final tableJson = data?['table'] as Map<String, dynamic>?;
      if (tableJson != null) {
        final updated = SeatingTable.fromJson(tableJson);
        final index = tables.indexWhere((t) => t.id == tableId);
        if (index != -1) {
          tables[index] = updated;
          tables.refresh();
        }
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not assign guest to table.';
    }
  }

  Future<String?> unassignGuestFromTable(String tableId, String guestId) async {
    final eventId = activeEventId.value ?? '';
    if (eventId.isEmpty) return 'No event selected.';

    try {
      final res = await ApiClient.instance.delete(
        APIENDPOINTS.eventTableUnassign(eventId, tableId, guestId),
      );
      final data = res['data'] as Map<String, dynamic>?;
      final tableJson = data?['table'] as Map<String, dynamic>?;
      if (tableJson != null) {
        final updated = SeatingTable.fromJson(tableJson);
        final index = tables.indexWhere((t) => t.id == tableId);
        if (index != -1) {
          tables[index] = updated;
          tables.refresh();
        }
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not unassign guest from table.';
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
