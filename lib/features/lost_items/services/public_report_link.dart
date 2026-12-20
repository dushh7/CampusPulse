abstract final class PublicReportLink {
  static Uri forReport({
    required String reportId,
    required String projectId,
    required String apiKey,
    String? publicReportBaseUrl,
  }) {
    final baseUri =
        publicReportBaseUrl == null || publicReportBaseUrl.trim().isEmpty
        ? Uri.https('$projectId.web.app')
        : Uri.parse(publicReportBaseUrl);
    if (!baseUri.isAbsolute || baseUri.host.isEmpty) {
      throw ArgumentError.value(
        publicReportBaseUrl,
        'publicReportBaseUrl',
        'Must be an absolute URL when provided.',
      );
    }

    return baseUri.replace(
      path: '/report.html',
      queryParameters: {
        'id': reportId,
        'projectId': projectId,
        'apiKey': apiKey,
      },
    );
  }
}
