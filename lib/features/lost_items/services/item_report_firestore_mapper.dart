import '../../../models/item_report_draft.dart';

abstract final class ItemReportFirestoreMapper {
  static Map<String, Object?> toPublicFields({
    required ItemReportDraft draft,
    required Object createdAt,
    required Object updatedAt,
  }) {
    return {
      'type': draft.type.name,
      'name': draft.name,
      'category': draft.category,
      'description': draft.description,
      'eventDate': draft.eventDate,
      'location': draft.location,
      'status': 'open',
      'hasPhoto': draft.photoPath != null,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  static Map<String, Object?> toPrivateFields({
    required ItemReportDraft draft,
    required Object createdAt,
    required Object updatedAt,
    required String? photoStoragePath,
  }) {
    return {
      'type': draft.type.name,
      'name': draft.name,
      'category': draft.category,
      'description': draft.description,
      'eventDate': draft.eventDate,
      'location': draft.location,
      'status': 'open',
      'contactPreference': draft.contactPreference,
      'identifyingDetails': draft.identifyingDetails,
      'photoStoragePath': photoStoragePath,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
