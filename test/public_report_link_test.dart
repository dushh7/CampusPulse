import 'package:campus_pulse/features/lost_items/services/public_report_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds a QR target that includes only public report lookup values', () {
    final link = PublicReportLink.forReport(
      reportId: 'item/123',
      projectId: 'campuspulse-example',
      apiKey: 'public-api-key',
    );

    expect(link.host, 'campuspulse-example.web.app');
    expect(link.path, '/report.html');
    expect(link.queryParameters, {
      'id': 'item/123',
      'projectId': 'campuspulse-example',
      'apiKey': 'public-api-key',
    });
    expect(link.queryParameters.containsKey('contactPreference'), isFalse);
    expect(link.queryParameters.containsKey('identifyingDetails'), isFalse);
  });
}
