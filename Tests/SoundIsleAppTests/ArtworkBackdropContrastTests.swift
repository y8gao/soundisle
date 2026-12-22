import XCTest
import SoundIsleCore
@testable import SoundIsle

/// The window backdrop sits behind all text. These checks keep a bright cover
/// in dark mode (and a dark cover in light mode) from dropping the theme text
/// below WCAG AA contrast.
final class ArtworkBackdropContrastTests: XCTestCase {
    private let covers = [
        ThemeRGB(red: 0, green: 0, blue: 0),
        ThemeRGB(red: 0.5, green: 0.5, blue: 0.5),
        ThemeRGB(red: 0.9, green: 0.15, blue: 0.2),
        ThemeRGB(red: 1, green: 1, blue: 1),
    ]

    private func palette(isDark: Bool) -> ThemePalette {
        ThemePalette.resolve(
            preset: .celadon,
            mode: isDark ? .dark : .light,
            customAccentHex: nil,
            systemIsDark: isDark
        )
    }

    private func finalBackground(
        palette: ThemePalette,
        cover: ThemeRGB,
        opacity: Double
    ) -> ThemeRGB {
        let base = palette.backgroundMiddle.themeRGB!
        let veil = palette.backgroundTop.themeRGB!
        let alpha = ArtworkBackdropContrast.scrimAlpha(
            cover: cover,
            base: base,
            veil: veil,
            coverOpacity: opacity,
            isDark: palette.isDark
        )
        let under = base.blended(with: cover, amount: opacity)
        return under.blended(with: veil, amount: alpha)
    }

    func testBrightCoversKeepDarkThemeTextReadable() {
        let palette = palette(isDark: true)
        let text = palette.text.themeRGB!
        for cover in covers {
            let background = finalBackground(palette: palette, cover: cover, opacity: 0.80)
            let luminance = ArtworkBackdropContrast.relativeLuminance(background)
            XCTAssertLessThanOrEqual(
                luminance,
                ArtworkBackdropContrast.darkLuminanceCeiling + 0.005,
                "cover \(cover) left the dark backdrop at luminance \(luminance)"
            )
            XCTAssertGreaterThanOrEqual(
                ArtworkBackdropContrast.contrastRatio(text, background),
                4.5
            )
            let muted = background.blended(with: text, amount: 0.68)
            XCTAssertGreaterThanOrEqual(
                ArtworkBackdropContrast.contrastRatio(muted, background),
                4.5
            )
        }
    }

    func testDarkCoversKeepLightThemeTextReadable() {
        let palette = palette(isDark: false)
        let text = palette.text.themeRGB!
        let accentLight = palette.accentLight.themeRGB!
        for cover in covers {
            let background = finalBackground(palette: palette, cover: cover, opacity: 0.80)
            let luminance = ArtworkBackdropContrast.relativeLuminance(background)
            XCTAssertGreaterThanOrEqual(
                luminance,
                ArtworkBackdropContrast.lightLuminanceFloor - 0.005,
                "cover \(cover) left the light backdrop at luminance \(luminance)"
            )
            XCTAssertGreaterThanOrEqual(
                ArtworkBackdropContrast.contrastRatio(text, background),
                4.5
            )
            XCTAssertGreaterThanOrEqual(
                ArtworkBackdropContrast.contrastRatio(accentLight, background),
                4.5
            )
            let muted = background.blended(with: text, amount: 0.70)
            XCTAssertGreaterThanOrEqual(
                ArtworkBackdropContrast.contrastRatio(muted, background),
                4.5
            )
        }
    }

    func testDarkCoverNeedsNoVeilInDarkTheme() {
        let palette = palette(isDark: true)
        let alpha = ArtworkBackdropContrast.scrimAlpha(
            cover: ThemeRGB(red: 0, green: 0, blue: 0),
            base: palette.backgroundMiddle.themeRGB!,
            veil: palette.backgroundTop.themeRGB!,
            coverOpacity: 0.80,
            isDark: true
        )
        XCTAssertEqual(alpha, 0)
    }
}
