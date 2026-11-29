import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show Response;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetViewInsets);
}

Future<void> pumpPortfolioApp(WidgetTester tester, {String? token}) async {
  final apiClient = ApiClient(
    client: MockClient((request) async {
      if (request.method == 'POST' &&
          request.url.path == '/api/v1/experiences/') {
        final experience = jsonDecode(request.body) as Map<String, dynamic>;
        return Response(
          jsonEncode({
            'id': '1',
            ...experience,
            'is_ongoing': false,
            'star_count': 0,
            'is_starred': false,
          }),
          201,
        );
      }
      return Response('[]', 200);
    }),
  );
  addTearDown(apiClient.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthState>(
          create: (_) => AuthState(apiClient, initialToken: token),
        ),
      ],
      child: MaterialApp(home: MyHomePage()),
    ),
  );
}

Future<void> openExperienceFromHome(WidgetTester tester) async {
  final experienceCard = find.text('Add Experience').first;
  await tester.ensureVisible(experienceCard);
  await tester.tap(experienceCard);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'homepage action opens the Experience form and Back returns home',
    (tester) async {
      useMobileViewport(tester);
      await pumpPortfolioApp(tester, token: 'test-token');

      await openExperienceFromHome(tester);
      expect(find.text('Start date'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
    },
  );

  testWidgets('drawer opens the Experience form and Home returns to homepage', (
    tester,
  ) async {
    useMobileViewport(tester);
    await pumpPortfolioApp(tester, token: 'test-token');

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Experience').last);
    await tester.pumpAndSettle();
    expect(find.text('Start date'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets('Experience form displays errors for missing required fields', (
    tester,
  ) async {
    useMobileViewport(tester);
    await pumpPortfolioApp(tester, token: 'test-token');
    await openExperienceFromHome(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    final saveButton = find.text('Save');
    await tester.ensureVisible(saveButton);
    expect(tester.getRect(saveButton).bottom, lessThanOrEqualTo(524));
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Title cannot be empty.'), findsOneWidget);
    expect(find.text('Description cannot be empty.'), findsOneWidget);
    expect(find.text('Choose a start date.'), findsOneWidget);
    expect(find.text('Experience added successfully!'), findsNothing);
  });

  testWidgets('valid Experience form shows the successful response', (
    tester,
  ) async {
    useMobileViewport(tester);
    await pumpPortfolioApp(tester, token: 'test-token');
    await openExperienceFromHome(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Teaching Assistant',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Supported students in the PBP course.',
    );

    final startDateField = find.byType(TextFormField).at(2);
    await tester.ensureVisible(startDateField);
    await tester.tap(startDateField);
    await tester.pumpAndSettle();

    final today = DateTime.now().day.toString();
    await tester.tap(find.text(today).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    // The form keeps its loading spinner active while the success dialog is
    // open, so pump a bounded interval instead of waiting for all animations.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Experience added successfully!'), findsOneWidget);
    expect(
      find.text('Teaching Assistant was created (201 Created).'),
      findsOneWidget,
    );
  });
}
