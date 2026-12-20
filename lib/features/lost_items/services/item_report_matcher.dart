import '../../../models/item_report_draft.dart';
import '../../../models/item_report_record.dart';

class ItemReportMatch {
  const ItemReportMatch({
    required this.lostReport,
    required this.foundReport,
    required this.score,
  });

  final ItemReportRecord lostReport;
  final ItemReportRecord foundReport;
  final int score;
}

abstract final class ItemReportMatcher {
  static List<ItemReportMatch> rank(Iterable<ItemReportRecord> reports) {
    final lostReports = reports
        .where((report) => report.type == ItemReportType.lost)
        .toList(growable: false);
    final foundReports = reports
        .where((report) => report.type == ItemReportType.found)
        .toList(growable: false);
    final matches = <ItemReportMatch>[];

    for (final lostReport in lostReports) {
      for (final foundReport in foundReports) {
        final score =
            _categoryScore(lostReport.category, foundReport.category) +
            (_textSimilarity(lostReport.name, foundReport.name) * 30).round() +
            (_textSimilarity(lostReport.location, foundReport.location) * 10)
                .round();
        if (score >= 30) {
          matches.add(
            ItemReportMatch(
              lostReport: lostReport,
              foundReport: foundReport,
              score: score,
            ),
          );
        }
      }
    }

    matches.sort((first, second) {
      final scoreOrder = second.score.compareTo(first.score);
      if (scoreOrder != 0) {
        return scoreOrder;
      }
      return second.foundReport.createdAt.compareTo(
        first.foundReport.createdAt,
      );
    });
    return List.unmodifiable(matches);
  }

  static int _categoryScore(String first, String second) {
    return first.trim().toLowerCase() == second.trim().toLowerCase() ? 60 : 0;
  }

  static double _textSimilarity(String first, String second) {
    final firstTokens = _tokens(first);
    final secondTokens = _tokens(second);
    if (firstTokens.isEmpty || secondTokens.isEmpty) {
      return 0;
    }
    final intersection = firstTokens.intersection(secondTokens).length;
    final union = firstTokens.union(secondTokens).length;
    return intersection / union;
  }

  static Set<String> _tokens(String value) {
    return value
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.length > 1)
        .toSet();
  }
}
