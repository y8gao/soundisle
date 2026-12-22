---
name: SoundIsle
description: A quiet native macOS local-music player with an artwork-tinted glass backdrop.
colors:
  accent-celadon-light: "#2F7D6A"
  accent-celadon-dark: "#4FB89A"
  accent-deep-blue-light: "#3E6FE0"
  accent-deep-blue-dark: "#7AA2FF"
  accent-morning: "#C2703D"
  accent-ink-amber: "#F5B942"
  accent-berry: "#B48CF2"
  accent-sea-salt: "#3E8FB0"
  light-bg-top: "#E7F2ED"
  light-bg-middle: "#D9EAE3"
  light-bg-bottom: "#F4FAF7"
  dark-bg-top: "#0C1716"
  dark-bg-middle: "#142724"
  dark-bg-bottom: "#0F1F1C"
  light-text: "#1B1F27"
  dark-text: "#EDF0FA"
  light-warning: "#A65F00"
  dark-warning: "#FFB766"
typography:
  headline:
    fontFamily: "System (SF Pro), sans-serif"
    fontSize: "20px"
    fontWeight: 600
  title:
    fontFamily: "System (SF Pro), sans-serif"
    fontSize: "16px"
    fontWeight: 600
  body:
    fontFamily: "System (SF Pro), sans-serif"
    fontSize: "12.5px"
    fontWeight: 400
  label:
    fontFamily: "System (SF Pro), sans-serif"
    fontSize: "10.5px"
    fontWeight: 500
  numeric:
    fontFamily: "System monospaced digits"
    fontSize: "10px"
    fontWeight: 400
rounded:
  xs: "4px"
  sm: "7px"
  md: "10px"
  lg: "16px"
  capsule: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "18px"
  xl: "22px"
components:
  button-primary:
    backgroundColor: "{colors.accent-celadon-light}"
    textColor: "#FFFFFF"
    rounded: "{rounded.capsule}"
    height: "28px"
  button-secondary:
    backgroundColor: "raised-fill"
    textColor: "{colors.accent-celadon-light}"
    rounded: "{rounded.capsule}"
    height: "24px"
  icon-button:
    backgroundColor: "transparent"
    textColor: "{colors.accent-celadon-light}"
    rounded: "{rounded.sm}"
    size: "24px"
  sidebar-row:
    backgroundColor: "transparent"
    textColor: "{colors.light-text}"
    rounded: "{rounded.sm}"
    height: "30px"
  input-search:
    backgroundColor: "raised-fill"
    textColor: "{colors.light-text}"
    rounded: "{rounded.sm}"
    height: "26px"
  cover-art:
    rounded: "{rounded.md}"
    size: "42px"
---

# Design System: SoundIsle

## 1. Overview

**Creative North Star: "The Quiet Glass Record Shelf"**

SoundIsle is a native macOS utility that should feel calm while music plays. The interface is built around one shared window backdrop: the current song's album artwork, cropped, downsampled, blurred, and passed through a theme-colored veil that keeps text readable. The theme supplies the type color, accents, chrome scrims, and a graceful gradient fallback when a track has no cover. The same backdrop treatment scales down to the mini player capsule.

Controls are flat and quiet. Album artwork has no raised shadow or glossy highlight; buttons use a small family of flat fills instead of outlined pills; the top bar, sidebar, and player bar share the same translucent backdrop instead of dividing the window with lines. Depth is reserved for surfaces that genuinely float: menus, notices, the desktop lyrics controls, and transport knobs.

**Key Characteristics:**
- Artwork-tinted, blurred full-window backdrop with adaptive contrast veil.
- Six themes (celadon, deep blue, morning, ink amber, berry, sea salt), each light/dark aware.
- Flat in-content surfaces, lightweight translucent chrome, soft elevation only for floating surfaces.
- System SF Pro typography with compact sizes tuned for a 900×600 minimum window.
- Bilingual Chinese/English UI with source strings in Chinese and English localization resources.

What this system rejects: dashboard card grids, hard panel dividers, gradient text, skeuomorphic cover shadows, neon glow, and decorative borders on content buttons.

## 2. Colors

The palette comes from six complete theme skins. Celadon is the default and is the reference below; every theme resolves through `ThemePalette` in `Sources/SoundIsle/UI/ThemeEnvironment.swift`.

### Primary
- **Celadon Accent Light** (`#2F7D6A`): primary icon, link, selected-row, and lyric color in light mode.
- **Celadon Accent Dark** (`#4FB89A`): the same role in dark mode; `AccentContrast` selects black or white text on top of the resolved accent.
- **Theme Accent Family**: deep blue (`#3E6FE0` / `#7AA2FF`), morning (`#C2703D`), ink amber (`#F5B942`), berry (`#B48CF2`), sea salt (`#3E8FB0`).

### Secondary
- **Accent Light / Accent Soft**: lighter or darker derivatives of the theme accent for secondary text and pills; never a second unrelated hue.
- **Warning** (`#A65F00` light / `#FFB766` dark): missing files and recovery notices only.

### Neutral
- **Light backdrop** (`#E7F2ED`, `#D9EAE3`, `#F4FAF7`): top/middle/bottom of the light theme gradient.
- **Dark backdrop** (`#0C1716`, `#142724`, `#0F1F1C`): top/middle/bottom of the dark theme gradient.
- **Ink** (`#1B1F27` light / `#EDF0FA` dark): primary text.
- **Hairline** (`#000000` or `#FFFFFF` at 9%): thin borders only on floating surfaces and inputs.
- **Raised fill** (black 5.5% light / white 7% dark): neutral pill, hover, and secondary-button fill.
- **Slider track** (black 13% light / white 15% dark): progress and slider tracks.

**The Artwork Veil Rule.** The cover artwork is never painted directly behind text at full strength. An adaptive veil derived from the cover's average colour keeps the composited background at or below luminance 0.06 in dark mode and at or above 0.60 in light mode, so primary text keeps at least 4.5:1 contrast. Without artwork, the theme gradient is the default background.

**The Muted Text Floor Rule.** Secondary text uses `theme.mutedText(...)` with an opacity floor of 0.68 in dark mode and 0.70 in light mode; do not hand-roll lower-opacity gray text on the window backdrop.

## 3. Typography

**Display Font:** System (SF Pro), sans-serif  
**Body Font:** System (SF Pro), sans-serif  
**Label/Mono Font:** System monospaced digits for times and numbers

**Character:** Native and quiet. Type does the hierarchy work: song titles are semibold, metadata is small and muted, and controls stay compact enough to leave the artwork as the visual anchor.

### Hierarchy
- **Headline** (semibold, 20px): song title on the lyrics page and empty-state headings.
- **Title** (semibold, 16–18px): page titles, brand wordmark, section headers in sheets.
- **Body** (regular, 12.5px): list rows, sidebar labels, and controls.
- **Label** (medium/semibold, 10–11.5px): badges, metadata, column headers, and button captions.
- **Numeric** (monospaced digits, 9.5–10.5px): playback times and positions.

**The Compact Chrome Rule.** Text in the 900px content area stays between 9.5px and 13px except for page/section headings and the brand. Long strings truncate or use `ScrollingText` on the lyrics page instead of wrapping the layout. Fixed-size typography is the current baseline; dynamic-type scaling is a planned follow-up and should be verified against fixed-height controls before migration.

## 4. Elevation

**Flat by default.** Album covers, buttons, badges, content rows, and lyric lines sit optically flat on the shared window backdrop. Album artwork has no drop shadow and no glossy radial highlight. The top bar, sidebar, and player bar have no separate background panel and no divider lines; they share the backdrop at the same opacity.

Depth appears only for surfaces that float above the window or desktop:
- **Overlay shadow** (`Color.black` at 45% dark / 16% light, radius 5, y 2): popover menus and app notices.
- **Floating shadow** (`Color.black` at 28% dark / 14% light, radius 6–10): desktop lyrics chrome and locked lyrics capsule.
- **Knob shadow** (`Color.black` at 35% dark / 28% light, radius 2, y 1): progress and volume knobs.
- **Lyric shadow** (`Color.black` at 26% dark / 18% light, radius 2–2.5): lyric text halo over arbitrary desktop wallpapers.

All four live on `ThemePalette` as `overlayShadow`, `floatingShadow`, `knobShadow`, and `lyricShadow`. Do not add raw `.shadow(color: .black.opacity(...))` values in views.

## 5. Components

### Buttons
- **Shape:** secondary and primary actions use capsules (`999px`); player-bar and mini-player icon buttons use rounded squares (`8px`).
- **Primary:** flat solid theme accent with `onAccent` text/icon. No shadow, no gradient. Used for app notices and the empty-state retry action.
- **Secondary / neutral:** `raisedFill` capsule or rounded square, no stroke on content surfaces. Text uses `accentLight`.
- **Ghost / icon:** transparent at rest; `raisedFill` on hover; active state uses `accent.opacity(0.18)` background with accent icon.
- **Hover:** `Animation.themeHover` (`0.14s ease-out`) everywhere: sidebar rows, player bar, lyric page, mini player, menu rows, track rows.
- **Focus:** `themeFocusRing(cornerRadius:)` draws a 1px accent stroke at 75% opacity only while keyboard-focused.
- **Accessibility:** icon-only controls carry both `.help` and `.accessibilityLabel`; selected toggles add `.isSelected`.

### Chips and badges
- **Style:** content badges such as the lyrics source badge are neutral `raisedFill` capsules with no stroke; the update pill in the top bar keeps a soft accent tint or solid accent fill, also without a conflicting outline.
- **Behavior:** a badge that opens a menu shows a `raisedFill` hover background and `accentLight` text.

### Cards / Containers
- **Corner Style:** settings/section cards `10px`; lyrics overlay `16px`; menus `10px`; floating capsules are fully rounded.
- **Background:** floating surfaces use `panelTint` plus `ultraThinMaterial`; main-window surfaces use the shared artwork/theme backdrop with no individual panel fill.
- **Border:** hairline stroke only on floating surfaces and inputs.
- **Internal Padding:** 14–22px in sheets and cards; 8–10px in rows and compact controls.

### Inputs / Fields
- **Style:** `raisedFill` background, `7px` radius, 0.5px hairline border, height 26px for the top-bar search field.
- **Focus:** native text-field focus plus accent tint; search field carries an explicit accessibility label matching its placeholder.
- **Disabled:** controls use 0.45 opacity and remain readable; destructive or destructive-adjacent actions live in menus/alerts rather than content chrome.

### Navigation
- **Sidebar:** 190px fixed column; rows 30px high with `7px` radius. Selected rows use `accent.opacity(0.16)` and semibold accent-light text; hover uses `raisedFill` with a 0.14s fade. No trailing divider line.
- **Top bar:** 46px; brand mark uses the theme accent and aligns with the sidebar's 19px content inset; search sits on the right with update pill and settings.
- **Player bar:** 84px, borderless, same shared backdrop; cover on the left, transport centered, utilities right; 3pt progress line along the top edge grows on hover.
- **Mini player:** 480×66 capsule (`rounded 32px`), same artwork backdrop scaled to the capsule with a tighter pre-blur (8px on the 192px thumbnail) and the same adaptive veil; theme-tinted frosted capsule is the no-artwork fallback. All icons use the theme accent; active toggles use the same 18% accent background as the main player bar.
- **Desktop lyrics:** transparent text-first overlay with a hover-revealed control capsule; text halo uses `lyricShadow`; no artwork background because it sits over arbitrary desktop content.

### Artwork and backdrop
- **Cover views:** `TrackCoverView` uses cached downsampled thumbnails, continuous corners (`8px` player bar, `10px` mini, `20px` lyrics page), placeholder theme gradient with note glyph, no shadow and no gloss overlay.
- **Window backdrop:** `ArtworkBackdrop` uses an `ArtworkCache` 192px thumbnail pre-blurred at 20px for the full window; cover opacity 0.80 in both modes; adaptive veil uses `ArtworkBackdropContrast.scrimAlpha`.
- **Motion:** theme/layout transitions respect `accessibilityReduceMotion`; hover is always `Animation.themeHover`.

## 6. Do's and Don'ts

**Do**
- Keep the window as one surface: no separate background panels or divider lines between top bar, sidebar, player bar, and content.
- Let artwork set the atmosphere through the adaptive backdrop; keep text contrast inside the tested luminance bounds.
- Use flat `accent` fills for primary controls and `raisedFill` for neutral controls.
- Use `ThemePalette` tokens for colors, shadows, hairlines, and text opacity floors.
- Keep interactive targets at least 24×24pt and give icon-only controls accessible names and focus rings.
- Gate hover, scroll, transition, and overlay animations on `accessibilityReduceMotion`.

**Don't**
- Don't add drop shadows, glossy highlights, or raised-card treatment to album artwork.
- Don't put hairline outlines on content buttons or badges; reserve strokes for floating surfaces and input fields.
- Don't hard-code black/white shadow opacities or colors in views.
- Don't use dim text below the muted-text opacity floor over the window backdrop.
- Don't rely on hover alone for actions or selections; keyboard focus and VoiceOver activation must exist.
- Don't use gradient text, neon glows, card-grid dashboards, decorative glass cards, or oversized rounded cards.
