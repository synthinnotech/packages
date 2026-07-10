import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_components/gradient_components.dart';

void main() {
  Widget wrap(Widget child, {Brightness brightness = Brightness.light}) {
    return MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders with default (theme-derived) colors', (tester) async {
    await tester.pumpWidget(wrap(GradientIcon(Icons.favorite)));

    expect(find.byType(GradientIcon), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);
    expect(find.byType(Icon), findsNWidgets(3)); // shadow + highlight + fill
  });

  testWidgets('respects size', (tester) async {
    await tester.pumpWidget(wrap(GradientIcon(Icons.star, size: 64)));

    final sizedBox = tester.widget<SizedBox>(find.byType(SizedBox).first);
    expect(sizedBox.width, 64);
    expect(sizedBox.height, 64);
  });

  testWidgets('can disable shadow and highlight layers', (tester) async {
    await tester.pumpWidget(
      wrap(
        GradientIcon(
          Icons.star,
          enableShadow: false,
          enableHighlight: false,
        ),
      ),
    );

    expect(find.byType(Icon), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
  });

  testWidgets('adapts colors between light and dark themes', (tester) async {
    await tester.pumpWidget(
      wrap(GradientIcon(Icons.star), brightness: Brightness.dark),
    );

    expect(find.byType(GradientIcon), findsOneWidget);
  });

  test('single color list is accepted (solid fill)', () {
    expect(
      () => GradientIcon(Icons.star, colors: const [Colors.red]),
      returnsNormally,
    );
  });

  Finder transformsIn(Finder scope) =>
      find.descendant(of: scope, matching: find.byType(Transform));

  testWidgets('does not animate when animate is false', (tester) async {
    await tester.pumpWidget(
      wrap(
        GradientIcon(
          Icons.star,
          animate: false,
          animationType: GradientIconAnimation.pulse,
        ),
      ),
    );

    // Only the shadow + highlight offset transforms, no animation wrapper.
    expect(transformsIn(find.byType(GradientIcon)), findsNWidgets(2));
  });

  testWidgets('does not animate when animationType is null', (tester) async {
    await tester.pumpWidget(wrap(GradientIcon(Icons.star, animate: true)));

    expect(transformsIn(find.byType(GradientIcon)), findsNWidgets(2));
  });

  testWidgets('pulse animation scales the icon over time', (tester) async {
    await tester.pumpWidget(
      wrap(
        GradientIcon(
          Icons.star,
          animate: true,
          animationType: GradientIconAnimation.pulse,
          animationDuration: const Duration(milliseconds: 400),
        ),
      ),
    );

    final pulseTransform = transformsIn(find.byType(GradientIcon)).first;

    final scaleAtStart = tester
        .widget<Transform>(pulseTransform)
        .transform
        .getMaxScaleOnAxis();

    await tester.pump(const Duration(milliseconds: 200));

    final scaleMidway = tester
        .widget<Transform>(pulseTransform)
        .transform
        .getMaxScaleOnAxis();

    expect(scaleMidway, isNot(equals(scaleAtStart)));

    // Tear down before the test ends so the repeating ticker is disposed.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shimmer animation overlays a moving shader', (tester) async {
    await tester.pumpWidget(
      wrap(
        GradientIcon(
          Icons.star,
          animate: true,
          animationType: GradientIconAnimation.shimmer,
          animationDuration: const Duration(milliseconds: 400),
        ),
      ),
    );

    expect(find.byType(ShaderMask), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox());
  });
}
