Gradient-filled Flutter icons with a soft drop shadow and highlight, giving
them a raised, glossy 3D look. Colors adapt automatically to light/dark theme,
or can be fully customized.

## Features

- Fill any `IconData` with a linear, radial, or sweep gradient.
- Automatic drop shadow + opposite highlight layer for a 3D, embossed look.
- Light/dark theme aware defaults via `Theme.of(context).brightness` — no
  config needed, but every color, offset, blur and opacity is overridable.
- Optional looping animations tuned for icons: `pulse`, `rotate`, `shimmer`,
  `bounce`, `wiggle`, `fade`. Off by default — opt in with `animate: true`
  and an `animationType`.

## Usage

```dart
import 'package:gradient_components/gradient_components.dart';

// Uses theme-aware default colors and a default 3D shadow/highlight.
GradientIcon(Icons.favorite, size: 48)

// Fully customized.
GradientIcon(
  Icons.bolt,
  size: 64,
  colors: const [Color(0xFFFF5F6D), Color(0xFFFFC371)],
  darkColors: const [Color(0xFFFFA36C), Color(0xFFFFE29F)],
  style: GradientIconStyle.radial,
  shadowOffset: const Offset(3, 5),
  shadowBlurRadius: 8,
  highlightOffset: const Offset(-2, -3),
)

// Flat gradient icon, no 3D effect.
GradientIcon(
  Icons.star,
  enableShadow: false,
  enableHighlight: false,
)

// Animated — both `animate` and `animationType` are required for a loop
// to play, so existing usages stay static by default.
GradientIcon(
  Icons.notifications,
  animate: true,
  animationType: GradientIconAnimation.bounce,
  animationDuration: const Duration(milliseconds: 900),
)
```

## Similar packages

If you don't need the combined gradient + 3D shadow/highlight effect, these
existing packages may cover a narrower need:

- [`gradient_icon`](https://pub.dev/packages/gradient_icon) — gradient-filled
  icons only, no shadow/3D effect.
- [`flutter_icon_shadow`](https://pub.dev/packages/flutter_icon_shadow) —
  drop shadow under an icon, no gradient fill.
- [`icon_decoration`](https://pub.dev/packages/icon_decoration) — borders and
  simple shadows on top of `Icon`.

`gradient_components` combines gradient fill with a 3D-style shadow +
highlight pair and automatic light/dark theming in a single widget.
