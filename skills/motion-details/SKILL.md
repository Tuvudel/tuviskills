---
name: motion-details
description: Use alongside better-ui when building or reviewing animation, toasts, drawers, popovers, or tooltips. Adds easing, the 300ms cap, origin-aware overlays, keyboard motion, and gesture details that better-ui does not cover.
---

# Motion details

Local companion to `better-ui`. Do not edit `better-ui` for these rules; it comes from upstream and a re-import would overwrite a patch. Load this skill whenever you animate UI or build a toast, drawer, popover, or tooltip.

`better-ui` and `better-accessibility` still own press scale, interruptible transitions, reduced motion, hover-paused toasts, and enter/exit recipes. This file only adds what they lack.

## Keep these values

- Press scale stays `0.96` from `better-ui`. Do not switch to 0.97.
- Icon swaps keep the `0.25` start scale in `better-ui/icon-transitions.md`. The 0.9+ rule below is for surfaces (popovers, dropdowns), not icons.
- Toast auto-dismiss: `better-accessibility` wins. Floor is 5 seconds. Action, error, or undo toasts do not auto-dismiss. Do not use Sonner's 4 second default.
- App UI stays under 300ms. The 400ms stagger example in `better-ui/enter-exit.md` is too long; cap those too. Exception: a drawer that deliberately mimics an iOS sheet may use 500ms and `cubic-bezier(0.32, 0.72, 0, 1)` ([Vaul](https://emilkowal.ski/ui/building-a-drawer-component)).

## Easing and duration

- Never use `ease-in` for UI. Prefer a custom ease-out over the weak built-in curves. Use a custom ease-in-out when something already on screen is moving. `ease` is fine for a simple hover color change. ([7 Practical Animation Tips](https://emilkowal.ski/ui/7-practical-animation-tips), [Good vs Great Animations](https://emilkowal.ski/ui/good-vs-great-animations))
- Cap app UI motion under 300ms. Marketing pages may be slower. A 180ms dropdown feels faster than a 400ms one; a faster spinner also feels like faster loading. ([You Don't Need Animations](https://emilkowal.ski/ui/you-dont-need-animations), [7 Practical Animation Tips](https://emilkowal.ski/ui/7-practical-animation-tips), [Great Animations](https://emilkowal.ski/ui/great-animations))
- If the main thread may be busy (navigation, heavy work), use CSS or WAAPI, not `requestAnimationFrame` or JS-driven shared layout. ([Great Animations](https://emilkowal.ski/ui/great-animations))
- Decorative pointer-linked visuals should be sprung, not 1:1 with the cursor. Skip animation on functional or data-critical charts. ([Good vs Great Animations](https://emilkowal.ski/ui/good-vs-great-animations))
- `@starting-style` can replace a "mounted" flag for enter transitions. ([Building a Toast Component](https://emilkowal.ski/ui/building-a-toast-component))

## Overlays

- Don't enter a popover or dropdown from `scale(0)`. Start at 0.9+ (examples use 0.93 and 0.97). ([7 Practical Animation Tips](https://emilkowal.ski/ui/7-practical-animation-tips))
- Set `transform-origin` to the trigger, not `center`. Radix: `--radix-popover-content-transform-origin` or `--radix-dropdown-menu-content-transform-origin`. Base UI: `--transform-origin`. ([7 Practical Animation Tips](https://emilkowal.ski/ui/7-practical-animation-tips), [Good vs Great Animations](https://emilkowal.ski/ui/good-vs-great-animations))
- Delay the first tooltip. Once one is open, later ones in the group open with 0ms delay and 0ms animation: `[data-instant] { transition-duration: 0ms; }`. A working example is 125ms ease-out from `scale(0.97)`. ([You Don't Need Animations](https://emilkowal.ski/ui/you-dont-need-animations), [7 Practical Animation Tips](https://emilkowal.ski/ui/7-practical-animation-tips))
- Never animate keyboard-initiated actions. ([You Don't Need Animations](https://emilkowal.ski/ui/you-dont-need-animations), [Great Animations](https://emilkowal.ski/ui/great-animations))
- For a moving tab highlight, use `clip-path` so the text color travels with the pill. A separate color fade desyncs; slow motion in the Animations panel is how you catch it. ([Good vs Great Animations](https://emilkowal.ski/ui/good-vs-great-animations))

## Toasts

- Pause the auto-dismiss timer while `document.hidden`. Hover and focus pause is already in `better-accessibility`. ([Building a Toast Component](https://emilkowal.ski/ui/building-a-toast-component))
- Stack with `position: absolute`, `translateY` by gap × index, and scale down by 0.05 per index. In the collapsed stack, make every toast the height of the front one. ([Building a Toast Component](https://emilkowal.ski/ui/building-a-toast-component))
- Enter and exit in the same direction as the swipe-to-dismiss gesture. ([You Don't Need Animations](https://emilkowal.ski/ui/you-dont-need-animations), [Building a Toast Component](https://emilkowal.ski/ui/building-a-toast-component))
- Dismiss on distance or velocity (`|delta| / elapsed`; Sonner uses `> 0.11`). Damp movement past the bound instead of a hard stop. Use pointer capture for the whole swipe. Fill gaps between toasts with `::after` so hover is not lost. ([Building a Toast Component](https://emilkowal.ski/ui/building-a-toast-component))

## Drawers

- During drag, set `transform` on the element itself. An inheritable CSS variable on a parent forces style recalc on every child and drops frames once the content is large. ([Building a Drawer Component](https://emilkowal.ski/ui/building-a-drawer-component))
- Flick-to-close on distance or velocity. Damp drag past the top. Only start a drag when scrolled to the top, then apply a ~100ms lockout so a fast fling does not close the drawer. Ignore extra touches mid-drag so it does not jump. ([Building a Drawer Component](https://emilkowal.ski/ui/building-a-drawer-component))
- Handle the virtual keyboard with the Visual Viewport API (resize and reposition the drawer). Do not let the browser scroll it out of view. ([Building a Drawer Component](https://emilkowal.ski/ui/building-a-drawer-component))
- Optional iOS-sheet behavior: snap points as a fraction or px (momentum may skip); `scaleBackground` can track wrapper scale and radius to drag progress. ([Building a Drawer Component](https://emilkowal.ski/ui/building-a-drawer-component))
