import 'package:campus_pulse/app.dart';
import 'package:campus_pulse/features/authentication/services/auth_repository.dart';
import 'package:campus_pulse/features/lost_items/services/item_report_firestore_mapper.dart';
import 'package:campus_pulse/features/lost_items/services/item_report_repository.dart';
import 'package:campus_pulse/models/item_report_draft.dart';
import 'package:campus_pulse/models/item_report_record.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('public Firestore records exclude owner-only report details', () {
    final now = DateTime(2026, 12, 18);
    final draft = ItemReportDraft(
      type: ItemReportType.lost,
      name: 'Blue campus backpack',
      category: 'Bags',
      description: 'Navy backpack with a stitched flower.',
      eventDate: DateTime(2026, 12, 17),
      location: 'Main library',
      contactPreference: 'University email',
      identifyingDetails: 'There is a hidden patch inside the front pocket.',
      photoPath: 'C:\\private\\backpack.jpg',
      photoMimeType: 'image/jpeg',
    );

    final publicFields = ItemReportFirestoreMapper.toPublicFields(
      draft: draft,
      createdAt: now,
      updatedAt: now,
    );
    final privateFields = ItemReportFirestoreMapper.toPrivateFields(
      draft: draft,
      createdAt: now,
      updatedAt: now,
      photoStoragePath: 'item-photos/item-1/photo',
    );

    expect(publicFields['name'], 'Blue campus backpack');
    expect(publicFields['hasPhoto'], isTrue);
    expect(publicFields.containsKey('contactPreference'), isFalse);
    expect(publicFields.containsKey('identifyingDetails'), isFalse);
    expect(publicFields.containsKey('photoStoragePath'), isFalse);
    expect(publicFields.containsKey('ownerUid'), isFalse);
    expect(privateFields['contactPreference'], 'University email');
    expect(
      privateFields['identifyingDetails'],
      'There is a hidden patch inside the front pocket.',
    );

    final record = ItemReportRecord.fromPrivateMap('item-1', privateFields);
    expect(record.type, ItemReportType.lost);
    expect(record.contactPreference, 'University email');
    expect(record.photoStoragePath, 'item-photos/item-1/photo');
  });

  testWidgets('shows sign-in and clearly explains missing Firebase setup', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusPulseApp());

    expect(find.text('CampusPulse'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('Firebase is not configured.'), findsOneWidget);

    final signInButton = find.text('Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('validates registration and explains unavailable Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusPulseApp());

    final createAccountLink = find.text('Create an account');
    await tester.ensureVisible(createAccountLink);
    await tester.tap(createAccountLink);
    await tester.pumpAndSettle();

    expect(find.text('Join your campus community'), findsOneWidget);
    expect(find.textContaining('Firebase is not configured.'), findsOneWidget);

    final createAccountButton = find.widgetWithText(
      FilledButton,
      'Create account',
    );
    await tester.ensureVisible(createAccountButton);
    await tester.tap(createAccountButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter your name.'), findsOneWidget);
  });

  testWidgets('does not simulate successful sign-in without Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusPulseApp());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@campus.edu',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure-password');
    final signInButton = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Connect a Firebase project to enable authentication.'),
      findsOneWidget,
    );
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('opens the design preview route', (tester) async {
    await tester.pumpWidget(const CampusPulseApp());
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('Welcome back')))
        .pushNamed('/design-preview');
    await tester.pumpAndSettle();

    expect(find.text('Design system'), findsOneWidget);
    expect(find.text('Primary Navy'), findsOneWidget);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('shows an explicit message for an unknown route', (tester) async {
    await tester.pumpWidget(const CampusPulseApp());
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('Welcome back')))
        .pushNamed('/unavailable');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
    expect(find.text('Return to CampusPulse'), findsOneWidget);
  });

  testWidgets('submits a lost-item report and opens My Reports', (
    tester,
  ) async {
    final reportRepository = _MemoryItemReportRepository(
      failNextSubmission: true,
    );
    await tester.pumpWidget(
      CampusPulseApp(
        authRepository: _AuthenticatedAuthRepository(),
        itemReportRepository: reportRepository,
      ),
    );
    await tester.pumpAndSettle();

    final lostAction = find.text('I lost something');
    await tester.ensureVisible(lostAction);
    await tester.tap(lostAction);
    await tester.pumpAndSettle();

    expect(find.text('Report lost item'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
    final submitButton = find.widgetWithText(
      FilledButton,
      'Submit lost report',
    );
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Choose an item category.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Blue campus backpack');
    await tester.enterText(fields.at(1), 'Main library, second floor');
    await tester.enterText(
      fields.at(2),
      'A navy backpack with a small stitched flower on the front.',
    );

    final categoryField = find.byType(DropdownButtonFormField<String>).first;
    await tester.scrollUntilVisible(
      categoryField,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(categoryField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bags').last);
    await tester.pumpAndSettle();

    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(reportRepository.lastSubmitted?.name, 'Blue campus backpack');
    expect(find.text('Test network failure.'), findsOneWidget);
    expect(find.text('Not submitted · tap to retry'), findsOneWidget);

    final retryButton = find.widgetWithText(OutlinedButton, 'Retry submission');
    await tester.ensureVisible(retryButton);
    await tester.tap(retryButton);
    await tester.pumpAndSettle();

    expect(find.text('Report submitted successfully.'), findsOneWidget);

    final myReportsButton = find.widgetWithText(TextButton, 'My reports');
    await tester.ensureVisible(myReportsButton);
    await tester.tap(myReportsButton);
    await tester.pumpAndSettle();

    expect(find.text('My reports'), findsOneWidget);
    expect(find.text('Blue campus backpack'), findsOneWidget);
    expect(find.text('Main library, second floor'), findsOneWidget);
  });

  testWidgets('opens the found-item form with found-specific fields', (
    tester,
  ) async {
    await tester.pumpWidget(
      CampusPulseApp(authRepository: _AuthenticatedAuthRepository()),
    );
    await tester.pumpAndSettle();

    final foundAction = find.text('I found something');
    await tester.ensureVisible(foundAction);
    await tester.tap(foundAction);
    await tester.pumpAndSettle();

    expect(find.text('Additional information (optional)'), findsOneWidget);
    expect(find.text('Help its owner find it'), findsOneWidget);
  });

  testWidgets('opens Find matches and shows opposite-type suggestions', (
    tester,
  ) async {
    final reportRepository = _MemoryItemReportRepository()
      .._reports.addAll([
        _testReport(
          id: 'lost-1',
          type: ItemReportType.lost,
          name: 'Blue campus backpack',
          location: 'Main library',
        ),
        _testReport(
          id: 'found-1',
          type: ItemReportType.found,
          name: 'Blue backpack with flower patch',
          location: 'Main library, second floor',
        ),
      ]);
    await tester.pumpWidget(
      CampusPulseApp(
        authRepository: _AuthenticatedAuthRepository(),
        itemReportRepository: reportRepository,
      ),
    );
    await tester.pumpAndSettle();

    final findMatchesButton = find.widgetWithText(FilledButton, 'Find matches');
    await tester.ensureVisible(findMatchesButton);
    await tester.tap(findMatchesButton);
    await tester.pumpAndSettle();

    expect(find.text('Find matches'), findsOneWidget);
    expect(find.text('Possible match · 75/100'), findsOneWidget);
    expect(find.text('Blue campus backpack'), findsOneWidget);
    expect(find.text('Blue backpack with flower patch'), findsOneWidget);
  });
}

ItemReportRecord _testReport({
  required String id,
  required ItemReportType type,
  required String name,
  required String location,
}) {
  final date = DateTime(2026, 12, 20);
  return ItemReportRecord(
    id: id,
    type: type,
    name: name,
    category: 'Bags',
    description: 'Navy backpack with a stitched flower.',
    eventDate: date,
    location: location,
    status: 'open',
    createdAt: date,
  );
}

class _AuthenticatedAuthRepository implements AuthRepository {
  static const _user = AuthUser(
    id: 'test-user',
    email: 'student@campus.edu',
    displayName: 'Alex',
  );

  @override
  bool get isConfigured => true;

  @override
  AuthUser get currentUser => _user;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    throw UnimplementedError();
  }
}

class _MemoryItemReportRepository implements ItemReportRepository {
  _MemoryItemReportRepository({this.failNextSubmission = false});

  final List<ItemReportRecord> _reports = [];
  bool failNextSubmission;
  ItemReportDraft? lastSubmitted;

  @override
  Future<ItemReportRecord> submit(ItemReportDraft draft) async {
    lastSubmitted = draft;
    if (failNextSubmission) {
      failNextSubmission = false;
      throw const ItemReportFailure('Test network failure.');
    }

    final report = ItemReportRecord(
      id: 'test-${_reports.length + 1}',
      type: draft.type,
      name: draft.name,
      category: draft.category,
      description: draft.description,
      eventDate: draft.eventDate,
      location: draft.location,
      status: 'open',
      createdAt: DateTime.now(),
      contactPreference: draft.contactPreference,
      identifyingDetails: draft.identifyingDetails,
    );
    _reports.add(report);
    return report;
  }

  @override
  Future<String> photoDownloadUrl(String storagePath) async {
    return 'https://example.test/$storagePath';
  }

  @override
  Stream<List<ItemReportRecord>> watchActiveReports({
    ItemReportType? type,
  }) async* {
    yield List.unmodifiable(
      _reports.where((report) => type == null || report.type == type),
    );
  }

  @override
  Stream<List<ItemReportRecord>> watchMyReports() async* {
    yield List.unmodifiable(_reports);
  }
}
