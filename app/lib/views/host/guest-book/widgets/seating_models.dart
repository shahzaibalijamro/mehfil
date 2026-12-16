import 'package:flutter/material.dart';

enum TableShape {
  round('Round', Icons.circle_outlined),
  rectangular('Rectangle', Icons.crop_square_rounded);

  final String label;
  final IconData icon;

  const TableShape(this.label, this.icon);
}

class SeatingTable {
  final String id;
  String name;
  TableShape shape;
  int seatCapacity;
  List<String> assignedGuestIds;

  SeatingTable({
    required this.id,
    required this.name,
    this.shape = TableShape.round,
    required this.seatCapacity,
    List<String>? assignedGuestIds,
  }) : assignedGuestIds = assignedGuestIds ?? [];

  factory SeatingTable.fromJson(Map<String, dynamic> json) {
    final rawShape = (json['shape'] ?? 'round').toString().toLowerCase();
    final shape = rawShape == 'rectangular'
        ? TableShape.rectangular
        : TableShape.round;

    final rawAssigned = json['assignedGuestIds'];
    final assignedIds = rawAssigned is List
        ? rawAssigned.map((e) => e.toString()).toList()
        : <String>[];

    return SeatingTable(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      shape: shape,
      seatCapacity: (json['seatCapacity'] as num?)?.toInt() ?? 8,
      assignedGuestIds: assignedIds,
    );
  }

  SeatingTable copyWith({
    String? id,
    String? name,
    TableShape? shape,
    int? seatCapacity,
    List<String>? assignedGuestIds,
  }) {
    return SeatingTable(
      id: id ?? this.id,
      name: name ?? this.name,
      shape: shape ?? this.shape,
      seatCapacity: seatCapacity ?? this.seatCapacity,
      assignedGuestIds: assignedGuestIds != null
          ? List<String>.from(assignedGuestIds)
          : List<String>.from(this.assignedGuestIds),
    );
  }
}
