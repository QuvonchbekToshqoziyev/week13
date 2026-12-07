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
