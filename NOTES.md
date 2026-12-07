# Motion Lab — Notes

## Part 1 · Setup and the ten types

1. **Decision tree (`docs.flutter.dev/ui/animations`) — first question:**
   "Is my animation more like a drawing, or does it look like something that you can build out of Flutter widget primitives?"
   (Drawing-based animations go to Rive/Lottie or `CustomPainter`; widget-based animations branch into implicit vs explicit.)

2. **Which three rows in T2 are really uses of a controller (explicit) even though you may never create one yourself?**
   - **3 · Pre-canned (`OpenContainer`, `FadeThroughTransition`)** — driven by `Route` / `Animation<double>` / internal `AnimationController`s inside the `animations` package.
   - **8 · Shared element (`Hero`)** — driven by the `Navigator` route's `AnimationController` during page transitions.
   - **10 · Animated list (`AnimatedList`, `AnimatedGrid`)** — creates and manages internal `AnimationController`s for each inserted/removed item and passes their `Animation<double>` into your item builder.

3. **`timeDilation = 5.0` — which built-in animation that you did not write also became slow?**
   The `MaterialPageRoute` page push/pop transition (and the `ListTile` InkWell ripple / splash animation) slowed down 5x because `timeDilation` scales all `Ticker`s / `SchedulerBinding` animation timestamps globally across Flutter.

## Part 2 · Implicit and tween animations

- **T4 (`Curves.easeOutBack` on `AnimatedPadding`):** `easeOutBack` overshoots slightly past the target value before settling back, giving the padding expansion a snappy "springy" bounce at the end.
- **T5 (`AnimatedSwitcher` without `ValueKey(count)`):** Without a changing `Key`, Flutter sees the same widget type (`Text`) in the same slot and updates the existing `Text` in place rather than treating it as a new child, so `AnimatedSwitcher` never triggers the cross-fade/scale transition.
- **Tapping the FAB twice quickly while the box is growing:** It **turns around** smoothly from its current intermediate size/color/radius back toward the new target without jumping or restarting from the original begin value. That shows implicit animations start from whatever value is currently displayed, not a fixed `begin`.
- **Changing `begin: 0` to `begin: 0.5` in `TweenAnimationBuilder`:** `begin` is used **only on the first build** when the widget mounts (starting the animation or initial state from `0.5` toward `_target`). On every subsequent `setState` rebuild, `begin` is ignored and the tween animates from its current value to the new `end`.
- **Which curve in T6 makes the logo go past its end point and come back?** `Curves.elasticOut` (its curve output exceeds `1.0` and oscillates back). Yes, it is still a `Tween<double>` between two values (`0` and `1`): the curve transforms `t` beyond `1.0`, and `Tween.lerp(t)` extrapolates past `end` and back.
