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