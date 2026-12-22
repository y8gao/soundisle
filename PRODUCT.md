# Product

## Register

product

## Users

People who listen to their own local music library on a Mac while working. They start playback and then keep it out of the way: browsing files in Finder, writing, coding, or moving between apps. Many libraries contain downloaded or hand-organised files with imperfect tags, missing album art, or formats macOS does not play natively.

## Product Purpose

SoundIsle is a native macOS music player built for background listening during work. It opens quickly, stays light on CPU and memory, and keeps the main window quiet while offering four surfaces around the same playback session: the main window, the menu bar item, the mini player, and desktop lyrics. It also repairs the library around the listening experience: scanning folders, editing tags, fixing mojibake, organising files by tags, and transcoding non-native formats through local ffmpeg.

Success looks like a player that feels present when you glance at it and invisible when you stop looking: playback continues, the current song is recognisable, lyrics are readable, and library chores are available without turning the window into a media-management dashboard.

## Brand Personality

Quiet, warm, native. The voice is plain and practical; the interface uses the current song's artwork as its atmosphere while keeping text legible and controls understated. Chinese and English are first-class, including a manual language override.

## Anti-references

- Dashboard-style media managers with dense toolbars, card grids, and promotional chrome.
- Generic AI SaaS styling: gradient text, neon glows, oversized rounded cards, decorative glass cards without purpose.
- Skeuomorphic album tiles with drop shadows or glossy highlights.
- Hover-only interactions that exclude keyboard and VoiceOver users.
- Heavy borders and hard divider lines that chop the window into separate panels.
- Loud, oversized playback controls that compete with lyrics and library content.

## Design Principles

1. **The song sets the atmosphere, the theme keeps the text readable.** Artwork is an ambient, blurred backdrop; theme tokens and an adaptive contrast veil keep text and controls usable on any cover, with a theme-gradient fallback when there is no cover.
2. **Flat by default, elevated only when floating.** Covers, buttons, and content pills sit flat on the shared window backdrop. Shadows belong to surfaces that actually float above the window or desktop.
3. **One surface, no panel seams.** The top bar, sidebar, player bar, and content area share the window backdrop at the same opacity. Separation comes from spacing and type hierarchy, not from divider lines.
4. **Playback is one system across four surfaces.** Main window, menu bar, mini player, and desktop lyrics agree on what is playing, what is visible, and what the current state is. The mini player follows the main window's artwork treatment at capsule scale.
5. **Native, accessible, and fast by default.** Prefer system controls and standard keyboard shortcuts, keep icon controls labelled, respect Reduced Motion, and avoid expensive per-frame work on high-frequency playback updates.

## Accessibility & Inclusion

Target WCAG AA for text contrast in both light and dark modes. The artwork backdrop uses an adaptive veil computed from the cover's average colour so the theme text stays at least 4.5:1 against black, grey, saturated, and white covers; secondary text has explicit opacity floors. Interactive targets should be at least 24×24pt where practical. All custom rows and icon buttons need accessible names, keyboard focus, and an activation path; decorative images are hidden from assistive access. Reduced Motion removes hover, scroll, page-transition, and overlay animations.
