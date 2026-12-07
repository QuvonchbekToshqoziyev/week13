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

## Part 3 · Explicit, staggered and physics animations

- **Press Repeat, comment out `_controller.dispose()`, and go back to the home list:**
  Flutter throws a `FlutterError` in the console: `"_ExplicitDemoState#... was disposed with an active Ticker."` caused by `super.dispose()` in `State.dispose()` checking that all tickers owned by `SingleTickerProviderStateMixin` were stopped/disposed — the leaked `_controller` created in `_ExplicitDemoState` (line `late final AnimationController _controller = AnimationController(...)`) was never disposed.
- **Change `damping: 12` to `damping: 30` and critical damping:**
  With `damping: 30`, the spring is **overdamped**: it returns to the center more sluggishly and stops without bouncing past the center at all (whereas `damping: 12` is underdamped and oscillates past center).
  Critical damping is $2 \times \sqrt{\text{stiffness} \times \text{mass}} = 2 \times \sqrt{180 \times 1} = 2\sqrt{180} \approx \mathbf{26.83}$. Any damping $\ge 26.83$ gives zero overshoot.
- **Which two parts of the staggered animation run at the same time? Strict sequential intervals:**
  `_width` (`Interval(0.25, 0.6)`) and `_radius` (`Interval(0.5, 0.8)`) overlap between `0.5` and `0.6`.
  Strictly sequential intervals (no overlap):
  - `_opacity`: `Interval(0.0, 0.25)`
  - `_width`: `Interval(0.25, 0.50)`
  - `_radius`: `Interval(0.50, 0.75)`
  - `_color`: `Interval(0.75, 1.0)`
- **Why does the sample use `AnimatedBuilder` and not `setState` inside an `addListener`?**
  `setState` inside `addListener` marks the **entire `_StaggeredDemoState` / `_ExplicitDemoState` widget tree** (`Scaffold`, `AppBar`, `OverflowBar`, etc.) dirty and rebuilds everything on every frame. `AnimatedBuilder` listens to the controller directly and rebuilds **only its own `builder` subtree** on each tick, keeping the rest of the screen untouched.

## Part 4 · Hero, Material motion and animated lists

- **T14 step 5 (`AnimatedList` vs `AnimatedGrid` in two columns):**
  Switching from `AnimatedList` to `AnimatedGrid` required:
  1. Changing the key from `GlobalKey<AnimatedListState>` to `GlobalKey<AnimatedGridState>`.
  2. Supplying a `gridDelegate` (`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.0)`).
  3. Replacing `SizeTransition` in removal transitions or keeping proportional sizing suitable for fixed-aspect grid cells (grid cells don't collapse vertically like list rows, so `FadeTransition` + `ScaleTransition` or `SizeTransition` behaves within the cell).
- **Two Heroes on the same screen with the same tag — what error appears, and at what moment?**
  `FlutterError: "There are multiple heroes that share the same tag within a subtree."`
  It appears **at the moment navigation starts** (`Navigator.push` / `Navigator.pop`), when the `HeroController` scans the source and destination routes' subtrees for matching Hero tags and discovers duplicate tags in the same `HeroControllerScope`.
- **Why does `removeItem` need a builder for the removed item, when the item is already gone from `_items`?**
  Because `_items` no longer contains the deleted element, `itemBuilder` can no longer look it up by index. Yet the row must stay visually on screen for the duration of its exit animation (`FadeTransition`/`SizeTransition`), so `removeItem` asks for a snapshot builder capturing the removed item's data so it still displays its own name while animating out.
- **`FadeThroughTransition` or `SharedAxisTransition`: which one tells the user that two screens are next to each other in space? Where would you use each?**
  **`SharedAxisTransition`** tells the user that two screens sit next to each other (horizontal/vertical/scaled spatial relationship).
  - Use **`SharedAxisTransition`** for sequential or spatially ordered flows: onboarding steps, setup wizards, date/calendar paging, or parent-to-child drill-down (`scaled`).
  - Use **`FadeThroughTransition`** for unrelated peer destinations that do not share spatial continuity, such as bottom `NavigationBar` tabs (e.g., Inbox ↔ Starred ↔ Onboarding).

## Part 5 · Custom and designer-made animations

- **Lottie file source & licence (T18):**
  - File: `assets/lottie/heart.json` (`TwitterHeartButton.json` from `xvrh/lottie-flutter`)
  - Source URL: `https://raw.githubusercontent.com/xvrh/lottie-flutter/master/example/assets/TwitterHeartButton.json`
  - Licence: **MIT License** (`xvrh/lottie-flutter`)
- **Rive file source & licence (T19):**
  - File: `assets/rive/little_machine.riv` (`little_machine.riv` from `rive-app/rive-flutter`)
  - Source URL: `https://raw.githubusercontent.com/rive-app/rive-flutter/master/example/assets/little_machine.riv`
  - Licence: **MIT License** (`rive-app/rive-flutter`)
- **Remove `super(repaint: progress)` and run. What stops moving? Why does changing `shouldRepaint` to `true` not fix it?**
  The `WavePainter` wave (and `LoadingDotsPainter` dots) stop moving! Removing `super(repaint: progress)` means `RenderCustomPaint` no longer listens to `progress`, so ticks never schedule a paint pass. Changing `shouldRepaint` to `true` does not fix it because `shouldRepaint` is **only called when the widget rebuilds with a new `CustomPainter` instance**; since `_CustomDemoState.build` isn't re-invoked on controller ticks, `shouldRepaint` is never consulted.
- **Lottie JSON `fr`, `ip`, `op` vs `composition.duration`:**
  In `assets/lottie/heart.json`: `fr = 60` fps, `ip = 0` (in-point frame), `op = 116` (out-point frame).
  Computed duration: $(\text{op} - \text{ip}) / \text{fr} = (116 - 0) / 60 \approx \mathbf{1.933\text{ s}}$ (1933 ms), which matches `composition.duration` reported by `Lottie.asset`'s `onLoaded`.
- **Name one thing a Rive state machine can do that a Lottie file cannot:**
  A Rive state machine can blend and transition interactively between multiple states at runtime based on live inputs (`SMIBool`, `SMITrigger`, `SMINumber`) and pointer hit-testing inside the artboard, whereas a Lottie file is a single linear timeline played forward/backward or scrubbed by frame progress.
- **When is a `CustomPainter` a better choice than a Lottie file?**
  When you need **tiny bundle size** (a few lines of Dart vs tens/hundreds of KB of JSON), **live theme/dark-mode colors** from `Theme.of(context)`, or **data-driven geometry** (charts, audio waveforms, progress rings, physics particle paths computed from live values).

## Stretch Goals Notes

- **Stretch goal 1 (Fling to dismiss):** Added `FrictionSimulation` in `PhysicsDemo` when fling speed exceeds `1200` px/s; slower releases spring back to center via `SpringSimulation`.
- **Stretch goal 2 (Circular theme reveal):** Implemented `CircularThemeReveal` with `ClipPath` and an `AnimationController` growing from the tapped theme button's global center.
- **Stretch goal 3 (Implicit-only staggered comparison):** Built `StaggeredImplicitDemo` chaining `AnimatedOpacity` and `AnimatedContainer` via `onEnd` callbacks. The **`Interval` explicit controller version is much easier to change**: adjusting timing, overlap, or reversing is just changing two numbers in `Interval(start, end)`, whereas chaining `onEnd` callbacks requires juggling a state-machine step counter, forward/reverse direction flags, and avoiding overlapping animations that fire `onEnd` unexpectedly.

## Checkpoint Questions

1. **Trace one frame of the explicit demo, from screen refresh to rotated logo:**
   1. Engine VSync triggers `SchedulerBinding` frame callback -> **`Ticker`** (owned by `SingleTickerProviderStateMixin` on `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`).
   2. **`Ticker`** invokes `_controller`'s tick callback -> **`AnimationController`** (`_controller`, created in `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`) updates its linear `value` in `[0.0, 1.0]` and notifies listeners.
   3. **`CurvedAnimation`** (`_turns`, created in `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`) reads `_controller.value` and transforms it with `Curves.easeInOut`.
   4. **`RotationTransition`** (created in `_ExplicitDemoState.build` in `lib/demos/explicit_demo.dart`, which extends `AnimatedWidget` listening to `_turns`) marks its child transform dirty or updates its **`RenderTransform`** render object (`Transform.rotate` under the hood) without rebuilding `_ExplicitDemoState`.
   5. **`RenderTransform` (render object)** applies the rotation matrix for `turns * 2π` during `paint()` and composites the rotated `FlutterLogo` layer onto the screen.

2. **Implicit vs explicit — one demo each, why it fits, and when to switch:**
   - **Implicit (`ImplicitDemo`):** `AnimatedContainer` and `AnimatedOpacity` fit because the UI simply transitions between two discrete states (`_big` true/false) on tap with no need to pause, scrub, repeat, or coordinate multiple timelines.
   - **Explicit (`ExplicitDemo` / `StaggeredDemo`):** `AnimationController` fits because we need direct lifecycle control (`forward`, `reverse`, `repeat`, `stop`, `Slider` scrubbing, or synchronized `Interval` choreography).
   - **When to switch:** Switch from implicit to explicit as soon as you need to repeat/loop, reverse mid-way under user control, scrub with a gesture/slider, synchronize multiple properties/widgets on one timeline, or drive motion with a physics `Simulation`.

3. **What `Tween` vs `Curve` decide, and `Tween<double>(begin: 100, end: 200)` at half duration:**
   - A **`Tween`** decides the **value range and type** (mapping `t ∈ [0, 1]` to `begin .. end`, e.g., `100` to `200` or `Colors.grey` to `Colors.teal`).
   - A **`Curve`** decides the **pacing/rate of time** (remapping linear `t ∈ [0, 1]` into a non-linear progress `t'`).
   - At half the duration (`t = 0.5`) for `Tween<double>(begin: 100, end: 200)`:
     - With `Curves.linear`: $100 + (200 - 100) \times 0.5 = \mathbf{150.0}$.
     - With `Curves.easeIn`: **smaller** than `150.0` (around `~112–125` depending on the exact easeIn cubic, because `easeIn` starts slow and accelerates later).

4. **What `Hero` and `AnimatedList` each need, and what breaks when missing:**
   - **`Hero`** needs a **matching unique `tag`** on both the source route and destination route (and no duplicate tags on the same screen). If missing or mismatched, no flight happens (or if duplicated on the same screen, Flutter throws `"There are multiple heroes that share the same tag within a subtree"` during navigation).
   - **`AnimatedList`** needs a **`GlobalKey<AnimatedListState>`** (to call `insertItem`/`removeItem`) kept **strictly in sync with your backing list `_items`**. If `_items` changes without calling `insertItem`/`removeItem` (or indices disagree), `AnimatedList` renders wrong items or throws a `RangeError` when `itemBuilder` indexes `_items`.

5. **Why every `AnimationController` must be disposed, and why `vsync` is required:**
   - **Why `dispose()`:** Each `AnimationController` holds an active `Ticker` registered with the `SchedulerBinding`. Failing to dispose it leaks memory/CPU in release and throws `FlutterError: "... was disposed with an active Ticker"` when leaving the screen in debug.
   - **Why `vsync`:** `vsync` (`TickerProvider`) synchronizes ticks to the display refresh rate and **mutes the `Ticker` when the widget's subtree/route is offscreen** (`TickerMode`), preventing wasted battery and invisible frame work on backgrounded routes.
