# Lab 13: Motion Lab: Notes

## Part 1: Setup

**1. First question of the animation decision tree**
"Is my animation more like a drawing, or can I build it out of Flutter widget primitives?"
- Drawing-based: use Rive or Lottie (designed in a tool, exported to Flutter).
- Code-based: go on to the implicit vs explicit question.

**2. Rows in T2 that are explicit under the hood**
- **3 · Pre-canned** (`OpenContainer`, `FadeThroughTransition`)
- **8 · Shared element** (`Hero`)
- **10 · Animated list** (`AnimatedList`)

I never create an `AnimationController` for these. The framework creates and drives the controllers inside them (route animation for Hero and pre-canned, one controller per item for lists). "Explicit" means a controller drives the animation, not that I wrote it.

**3. Built-in animation that became slow with `timeDilation = 5.0`**
The page transition (`MaterialPageRoute`) when opening a demo. The ink ripple on the `ListTile` was slower too. `timeDilation` scales the scheduler clock, so every ticker-driven animation slows down, including the ones I did not write.

## Part 2: Implicit and tween

**1. Double tap on the FAB while the box is growing**
It turns around smoothly from its current size. It does not jump or restart.
An implicit animation starts from the value currently shown on screen, not
from the old end value. The widget remembers the current value and animates
from there to the new end.

**2. begin: 0 vs begin: 0.5 in TweenAnimationBuilder**
`begin` is used only on the first build. With 0.5, the logo animates from 0.5
to 0 when the screen opens. After that every new `end` animates from the
current value, and `begin` is ignored.

**3. Curve that goes past the end point and comes back**
`Curves.elasticOut`. It overshoots the end and settles back. It is still a
tween between two values. The tween maps 0..1 to begin..end, and the curve
only changes how fast the 0..1 value moves. A curve output above 1 makes the
tween go past `end`. (`bounceOut` bounces off the end but stays within 0..1.)


## Part 3: Explicit, staggered, physics

**1. Dispose commented out, then going back**
The console shows an error: "_ExplicitDemoState was disposed with an active
Ticker." The animation was still running when the screen closed.
The missing line is `_controller.dispose()` in `dispose()`.

**2. damping 12 vs 30**
- With 12 the card goes past the centre and wobbles before it stops.
- With 30 the card does not wobble. It slides back slowly.
- The border value is 2 * sqrt(180 * 1) = 26.8.
- Damping of 26.8 or more means no wobble. Exactly 26.8 is the fastest way
  to stop without wobbling.

**3. Staggered animation overlap**
- Width and border radius run at the same time between 0.5 and 0.6.
- Border radius and colour run at the same time between 0.75 and 0.8.
- To run them one after another, I used these intervals:
  opacity 0.0-0.25, width 0.25-0.5, radius 0.5-0.75, colour 0.75-1.0.

**4. AnimatedBuilder vs setState in a listener**
- `setState` in a listener rebuilds the whole screen on every frame.
- `AnimatedBuilder` rebuilds only the small part that changes.
- The physics demo uses `setState` because the whole body moves with the card.

## Part 4: Hero, Material motion, lists

**1. Two Heroes with the same tag on one screen**
Error: "There are multiple heroes that share the same tag within a
subtree." It appears when the navigation starts (when I tap), not when the
screen is built. Flutter collects the Heroes only at that moment, and it
needs exactly one per tag to know where to fly.

**2. Why removeItem needs a builder**
The item is already gone from `_items`, but it must stay visible while it
animates out. The list has no data to draw it from anymore, so removeItem
asks me to build the removed item one last time.

**3. FadeThrough vs SharedAxis**
SharedAxisTransition tells the user two screens are next to each other in
space (forward and back along an axis). FadeThroughTransition is for
screens that are not related to each other.
- SharedAxis in my app: onboarding steps, a checkout flow, settings pages.
- FadeThrough in my app: bottom navigation tabs (Inbox / Starred).

**Shopping grid (AnimatedGrid)**
Changed: key type GlobalKey<AnimatedGridState>, AnimatedList -> AnimatedGrid,
added a gridDelegate with 2 columns, and SizeTransition -> ScaleTransition.
Grid cells have a fixed size, so a height shrink does not move the other
cells smoothly. insertItem and removeItem stayed the same.