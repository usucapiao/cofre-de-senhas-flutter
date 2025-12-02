// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:cofre_de_senhas/presentation/controllers/login_controller.dart';

import 'package:cofre_de_senhas/main.dart';

class MockLoginController extends Mock implements LoginController {}

void main() {
  setUpAll(() {
    final getIt = GetIt.instance;
    if (!getIt.isRegistered<LoginController>()) {
      getIt.registerFactory<LoginController>(() {
        final mock = MockLoginController();
        when(() => mock.verificarSenhaMestra()).thenAnswer((_) async {});
        when(() => mock.existeSenhaMestra).thenReturn(true);
        when(() => mock.tentativasRestantes).thenReturn(5);
        when(() => mock.temErro).thenReturn(false);
        when(() => mock.carregando).thenReturn(false);
        return mock;
      });
    }
  });

  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CofreDeSenhasApp());

    // Wait for animations and futures to complete
    await tester.pumpAndSettle();

    // Verify that the splash screen is displayed
    expect(find.text('Cofre de Senhas'), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
  });
}
