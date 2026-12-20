import 'package:cloud_firestore/cloud_firestore.dart';

import 'item_report_draft.dart';

class ItemReportRecord {
  const ItemReportRecord({
    required this.id,
    required this.type,
    required this.name,
    required this.category,
    required this.description,
    required this.eventDate,
    required this.location,
    required this.status,
    required this.createdAt,
    this.contactPreference,
    this.identifyingDetails,
    this.photoStoragePath,
  });

  final String id;
  final ItemReportType type;
  final String name;
  final String category;
  final String description;
  final DateTime eventDate;
  final String location;
  final String status;
  final DateTime createdAt;
  final String? contactPreference;
  final String? identifyingDetails;
  final String? photoStoragePath;

  bool get hasPhoto => photoStoragePath != null;

  factory ItemReportRecord.fromPrivateMap(
    String id,
    Map<String, dynamic> data,
  ) {
    final typeName = _requiredString(data, 'type');
    return ItemReportRecord(
      id: id,
      type: _parseType(typeName),
      name: _requiredString(data, 'name'),
      category: _requiredString(data, 'category'),
      description: _requiredString(data, 'description'),
      eventDate: _requiredDate(data, 'eventDate'),
      location: _requiredString(data, 'location'),
      status: _requiredString(data, 'status'),
      createdAt: _requiredDate(data, 'createdAt'),
      contactPreference: _optionalString(data, 'contactPreference'),
      identifyingDetails: _optionalString(data, 'identifyingDetails'),
      photoStoragePath: _optionalString(data, 'photoStoragePath'),
    );
  }

  factory ItemReportRecord.fromPublicMap(String id, Map<String, dynamic> data) {
    final typeName = _requiredString(data, 'type');
    final hasPhoto = data['hasPhoto'];
    if (hasPhoto is! bool) {
      throw const FormatException(
        'Item report is missing a valid "hasPhoto" field.',
      );
    }

    return ItemReportRecord(
      id: id,
      type: _parseType(typeName),
      name: _requiredString(data, 'name'),
      category: _requiredString(data, 'category'),
      description: _requiredString(data, 'description'),
      eventDate: _requiredDate(data, 'eventDate'),
      location: _requiredString(data, 'location'),
      status: _requiredString(data, 'status'),
      createdAt: _requiredDate(data, 'createdAt'),
      photoStoragePath: hasPhoto ? 'item-photos/$id/photo' : null,
    );
  }

  static ItemReportType _parseType(String typeName) {
    return switch (typeName) {
      'lost' => ItemReportType.lost,
      'found' => ItemReportType.found,
      _ => throw FormatException('Unknown item report type "$typeName".'),
    };
  }

  static String _requiredString(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    throw FormatException('Item report is missing a valid "$field" field.');
  }

  static String? _optionalString(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value == null) {
      return null;
    }
    if (value is String) {
      return value;
    }
    throw FormatException('Item report has an invalid "$field" field.');
  }

  static DateTime _requiredDate(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    throw FormatException('Item report is missing a valid "$field" date.');
  }
}
