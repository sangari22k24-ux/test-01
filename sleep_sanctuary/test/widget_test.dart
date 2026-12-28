import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sleep_sanctuary/providers/auth_provider.dart';
import 'package:sleep_sanctuary/screens/auth/auth_screen.dart';
import 'package:sleep_sanctuary/theme/app_theme.dart';

void main() {
  testWidgets('AuthScreen renders welcome message and switches to Sign Up', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: AuthScreen(onAuthenticated: () {}),
        ),
      ),
    );

    expect(find.text('SleepSanctuary'), findsOneWidget);
    expect(find.text('Welcome to Your Sleep Sanctuary'), findsOneWidget);
    expect(find.text('Full Name'), findsNothing);

    await tester.tap(find.text('Sign Up'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });
}
