import '../../../models/item_report_draft.dart';
import '../../../models/item_report_record.dart';

abstract interface class ItemReportRepository {
  Future<ItemReportRecord> submit(ItemReportDraft draft);

  Stream<List<ItemReportRecord>> watchMyReports();

  Stream<List<ItemReportRecord>> watchActiveReports({ItemReportType? type});

  Future<String> photoDownloadUrl(String storagePath);
}

class ItemReportFailure implements Exception {
  const ItemReportFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
