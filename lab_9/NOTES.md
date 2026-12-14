# Lab 9 - One Cart, Four Ways

## Part 1 - Shared code

**Why is CartLine immutable with a copyWith instead of a mutable qty field? Which of the
four styles would still "work" with mutation, and why is that a trap?**

Immutable means a line never changes. When the quantity changes, we make a new line with
copyWith. Then the app can see that something changed by comparing the old state with the
new one, and the old states are still there for undo.
Only setState would still "work" with mutation, because setState does not compare
anything, it just redraws the screen. That is a trap: the same code would silently fail in
Riverpod, Cubit and Bloc, because they skip the update when the new state is the same
object as the old one.

**Why does CartBody take callbacks rather than importing a provider or a bloc directly?**

So the same screen can be used in all four styles. CartBody only gets data and callbacks,
and it does not know how the state is managed. If it imported a provider, it could only
work with Riverpod.

## Part 2 - setState

**T3: why would storing total as a field be a bug waiting to happen?**

The total can always be calculated from the lines and the coupon. If we store it too, we
have two copies of the same information, and every place that changes the cart must
remember to update the total. If one place forgets, the screen shows a wrong total with no
error. A getter calculates the total again every time, so it is always correct.

**T4: what happens without `if (!mounted) return;` after the await?**

Checkout takes 1.5 seconds. If the user leaves the page during that time, the State is
removed. Without the check, the code after the await calls setState on a removed State
and crashes with "setState() called after dispose()".

**T6: how much of the test is about finding widgets?**

Almost all of it: building the page, finding the button, tapping, typing. The cart logic is
only one line, the final expect. With setState the logic is inside the widget, so we
cannot test it without drawing the widgets.

**After T4, how would a second page (order history) read the cart? What would you change?**

It could not, because the cart belongs to one page's State and is deleted when the page
closes. I would have to move the cart up above both pages and pass it down through
constructors, or move it out of the widgets into something shared like a provider.

**After T5, where does _history live? What happens on hot reload and hot restart?**

_history is a field in the same State as the cart. Hot reload keeps it. Hot restart creates
everything again, so the history and the cart are lost. They are also lost when the page
is closed.

## Part 3 - Riverpod

**T2: does `state = state.copyWith(coupon: code)` notify if the code is unchanged?**

Without == and hashCode on CartState: yes. copyWith always creates a new object, and
without a value equality override two CartStates are only equal if they are the same
object, so Riverpod sees a "different" state and notifies. My ref.listen printed
"state changed" twice when I applied SAVE10 twice. With == and hashCode overridden the
second state equals the first, Riverpod skips the notification and it printed once.

**T3: why does the summary card rebuild less often than in the setState version?**

In the setState version, setState re-runs the whole page build, so the card is rebuilt on
every change, even a coupon error that changes none of its numbers. In the Riverpod
version, RiverpodSummary watches only a selected record of the four numbers it displays
and Riverpod rebuilds it only when that selection changes. In my test an invalid coupon
did not print "RiverpodSummary rebuilt" but changing a quantity did.

**T4: why is no mounted check needed in the page?**

The cart state lives in the provider container, not in the page, so leaving the page does
not dispose it and the checkout can finish safely. The page uses ref.listen for the
snackbar, and a listener belongs to the widget, so it is removed automatically when the
widget is disposed and can never use a dead context. (ref.mounted would only matter if
the provider itself was disposed, for example with autoDispose.)

**T5: where does _history live, and what happened with autoDispose?**

_history is a private field of the CartNotifier. canUndoProvider has to watch the state
as well as the notifier, because the history is a plain field nobody can observe, so it
would never recompute. With autoDispose, leaving the page and coming back showed an
empty cart and no history: when no widget listens, the provider's state is discarded, and
a new notifier (with a new empty _history) is created on the next use. canUndoProvider
had to be autoDispose as well, otherwise it kept the cart alive.

**Name the places you used ref.read and ref.watch and justify each.**

ref.watch (in build, to display and rebuild): cartProvider.select for lines, couponError,
status and checkoutError in the page, canUndoProvider, the record select in
RiverpodSummary; inside canUndoProvider (it must recompute when the state changes).
ref.read (one-off, no subscription): ref.read(cartProvider.notifier) to get the notifier
for callbacks, ref.read(cartProvider).orderId inside the listen callback, and
ref.read(checkoutApiProvider) inside the notifier's checkout method.

**T6: the Riverpod tests**

Both tests use a ProviderContainer, so no widget is built or pumped: the first checks the
total after two adds and a coupon, the second overrides checkoutApiProvider with a mock
that fails and checks the status is failure and the lines are kept. The cart logic is
tested directly, unlike the setState test, where most of the code was about finding
widgets.