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
