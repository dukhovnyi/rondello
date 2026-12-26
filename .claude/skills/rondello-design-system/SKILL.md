---
name: rondello-design-system
description: Rondello design system for SwiftUI - three-layer color tokens (primitive, semantic, component), typography (Fraunces display, SF Pro UI, SF Pro Expanded Heavy metrics), spacing, radii, category glyphs and reusable components; and how to turn a Figma frame into SwiftUI. Use for any UI work, styling, new component, or implementing a screen from Figma.
---

# Rondello design system in SwiftUI

Source of truth: Figma file `j8nOyHmiruPngx6FZJaB4C` (variables collection `Color`, pages
"DS / Foundations & Controls", "DS / Product components", "Screens — Light"). Notes: `docs/brand-and-figma-notes.md`.
If code and Figma disagree, ask; do not silently pick one.

## Token layers (mirror Figma exactly)

1. **Primitives** — raw ramps: `red/50…900`, `yellow/*`, `green/*`, `neutral/*`. Only referenced by semantic tokens.
2. **Semantic** — roles: `bg/*`, `text/*`, `brand/primary` (red/500 `#D7261E`), `brand/secondary` (yellow/400 `#FFC533`),
   `brand/dark` (`#141414`), `state/success` (green/500 `#16A66A`), `state/danger` (red/700 `#951812`).
3. **Component** — `button/*`, `chip/*`, `control/*`, `field/*`, `card/*`, `tabbar/*`, `tag/*`, `day/*`, `set/*`, `logo/*`.

Code rules:
- Features use **semantic or component** tokens only: `Color.ds.text.primary`, `Color.ds.button.primary.bg`.
  Never primitives, never hex, never `Color.red`/`.black`.
- Components inside `DesignSystem` use component tokens.
- Colors live in `DesignSystem/Resources/Colors.xcassets` with Light (and later Dark) appearances so that
  adding the Figma `Dark` mode is an asset change, not a code change. Names follow the Figma path
  (`button/primary/bg` → asset `button.primary.bg`).
- Prefer generating tokens from Figma variables (Figma MCP `get_variable_defs`) instead of typing them by hand.

```swift
public extension Color {
  enum ds {
    public enum bg { public static let canvas = Color("bg.canvas", bundle: .module) /* … */ }
    public enum text { public static let primary = Color("text.primary", bundle: .module) /* … */ }
    public enum button { public enum primary { public static let bg = Color("button.primary.bg", bundle: .module) } }
  }
}
```

## Typography

| Role | Font | Notes |
|---|---|---|
| Display 44/34/26/20 | Fraunces Bold / SemiBold (OFL, bundled in `DesignSystem`) | `Font.custom(_, size:, relativeTo:)` for Dynamic Type |
| UI text | SF Pro (system) | text styles: `.body`, `.subheadline`, … |
| Metrics (timer, weights, reps) | SF Pro, `.fontWidth(.expanded)`, `.weight(.heavy)`, `.monospacedDigit()` | Figma uses Inter Black as a stand-in |
| Labels 11–13 pt | SF Pro, uppercase, wide tracking | `DSLabel` |

Expose as `Font.ds.display1…4`, `Font.ds.body`, `Font.ds.metric(size:)`, plus `View.dsLabelStyle()`.
Register Fraunces once at app launch via `DesignSystem.registerFonts()`.

## Spacing, shape

- Screen margin 24 pt: `CGFloat.ds.spacing.margin`. Scale: `xs 4, s 8, m 12, l 16, xl 24, xxl 32`.
- Radius: button 4, card 6, chip = `Capsule()`.
- Primary CTA: full-width black block, uppercase label, trailing arrow (`DSPrimaryButton`). Red = accent (`DSAccentButton`).

## Category glyphs

| Category | Glyph | Color token |
|---|---|---|
| Strength | horizontal bar | `brand/dark` |
| Metcon | X | `brand/secondary` (yellow) |
| Engine | ring (open center) | `brand/primary` (red) |

Single `CategoryGlyph(_ category: TrainingCategory)` view drawn with `Shape`s, not images.
The DesignSystem module does not import `Models`; it defines its own `DSCategory` and features map to it.

## Movement glyphs

- Every exercise and drill has its own glyph: Figma page "Equipment", frame "Movement glyphs", component `Movement/<id>` =
  asset `exercise-<id>` in `PlanFeature` (48 pt grid, 2.5 pt stroke, round caps, template image).
- A new exercise or drill ships with a glyph, a one or two sentence `summary` and a `guide` (steps, standard, mistakes, easier); tests fail without them.

## Component rules

- Name `DS<Thing>`: `DSPrimaryButton`, `DSCard`, `DSChip`, `DSStepper`, `DSSetRow`, `DSDayPill`, `DSWorkoutAccessory`.
- The tab bar is the system one (`TabView`, tint `tabbar/active`); pinned views over scrolling content use `DSEdgeFade` / `dsStatusBarFade()`.
- Stateless where possible; take values + closures, never view models.
- Each component has `#Preview` with all states and a snapshot test (light, then dark when added; large Dynamic Type).
- Accessibility: min hit target 44×44, labels on icon-only buttons, `accessibilityValue` for steppers/timers,
  respect Reduce Motion for timer animations.
- Haptics through a `HapticsClient` dependency, not direct `UIImpactFeedbackGenerator` in views.

## Figma → SwiftUI workflow

1. Get the frame via Figma MCP (`get_design_context` / `get_screenshot`) for the node the user names.
2. Map every visual element to an existing `DS*` component and token. Treat generated code as a reference only.
3. If something has no component: build it in `DesignSystem` first (with preview + snapshot), then use it.
4. Map Figma variable names to token names 1:1. If a raw hex appears in Figma, flag it to the owner.
5. Placeholder imagery and € prices in Figma are placeholders: prices always come from `PurchasesClient`.

## Brand guardrails

- No "CrossFit"/"HYROX" in app name, icon, wordmark, or brand assets.
- Logo: "RONDELLO" in Inter Black with a normal O; red ring as a separate mark.
