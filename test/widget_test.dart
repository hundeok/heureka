import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heureka/main.dart';
import 'package:heureka/features/universe/presentation/widgets/universe_canvas.dart';

void main() {
  testWidgets('HeurekaApp vertical slice smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: HeurekaApp()));

    // Verify it starts with a gradient/loading
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the FutureProvider to resolve (Universe Pack loading)
    await tester.pump(const Duration(seconds: 1));

    // Verify that the UniverseCanvas is present and loading indicator is gone
    expect(find.byType(UniverseCanvas), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    
    // Allow simulation to spawn bodies (spawn duration is 0.5s)
    await tester.pump(const Duration(milliseconds: 600));

    // Since CustomPainter renders the nodes, we can't easily find widgets for bodies.
    // We can just verify it didn't crash and the UI is stable.
  });
}
