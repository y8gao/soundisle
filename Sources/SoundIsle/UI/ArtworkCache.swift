import AppKit
import CoreImage
import ImageIO
import SoundIsleCore

/// One backdrop resource shared by the main window and the mini player: a
/// downsampled cover already blurred in its own small pixel grid, plus the
/// average colour used by the adaptive contrast veil.
struct ArtworkBackdropResource {
    let image: CGImage
    let average: ThemeRGB
}

private final class ArtworkBackdropBox: NSObject {
    let resource: ArtworkBackdropResource

    init(_ resource: ArtworkBackdropResource) {
        self.resource = resource
    }
}

private final class ArtworkImageBox: NSObject {
    let image: CGImage

    init(_ image: CGImage) {
        self.image = image
    }
}

/// Process-wide artwork decode cache. Covers are decoded as thumbnails sized
/// to their consumer and blurred once at thumbnail resolution, so neither the
/// main window nor the mini player ever decodes or blurs a full-resolution
/// image on every track change.
final class ArtworkCache {
    static let shared = ArtworkCache()

    private let thumbnails = NSCache<NSString, ArtworkImageBox>()
    private let backdrops = NSCache<NSString, ArtworkBackdropBox>()
    private let context = CIContext()

    private init() {
        thumbnails.countLimit = 80
        backdrops.countLimit = 24
    }

    /// A sharp thumbnail for a cover view (`size` is its point size; 2x is
    /// kept so Retina displays stay crisp).
    func thumbnail(url: URL, maxPixelSize: Int) -> CGImage? {
        let key = "\(url.path)|\(maxPixelSize)" as NSString
        if let cached = thumbnails.object(forKey: key) {
            return cached.image
        }
        guard let image = Self.loadImage(url: url, maxPixelSize: maxPixelSize) else {
            return nil
        }
        thumbnails.setObject(ArtworkImageBox(image), forKey: key)
        return image
    }

    /// A small pre-blurred backdrop. `blurRadius` is expressed in the
    /// thumbnail's pixels (the display blows it up to the full window/capsule).
    func backdrop(url: URL, blurRadius: Double) -> ArtworkBackdropResource? {
        let key = "\(url.path)|bg|\(blurRadius)" as NSString
        if let cached = backdrops.object(forKey: key) {
            return cached.resource
        }
        guard let source = Self.loadImage(url: url, maxPixelSize: 192) else {
            return nil
        }
        let average = Self.averageColor(of: source)
            ?? ThemeRGB(red: 0.5, green: 0.5, blue: 0.5)
        let blurred = self.blurred(source, radius: blurRadius) ?? source
        let resource = ArtworkBackdropResource(image: blurred, average: average)
        backdrops.setObject(ArtworkBackdropBox(resource), forKey: key)
        return resource
    }

    // MARK: - Decode

    private static func loadImage(url: URL, maxPixelSize: Int) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            return nil
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private static func averageColor(of image: CGImage) -> ThemeRGB? {
        let side = 8
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(
                data: raw.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }

        var red = 0.0
        var green = 0.0
        var blue = 0.0
        var count = 0.0
        for index in stride(from: 0, to: pixels.count, by: 4) {
            let alpha = Double(pixels[index + 3]) / 255
            guard alpha > 0.01 else { continue }
            red += Double(pixels[index]) / 255
            green += Double(pixels[index + 1]) / 255
            blue += Double(pixels[index + 2]) / 255
            count += 1
        }
        guard count > 0 else { return nil }
        return ThemeRGB(
            red: min(red / count, 1),
            green: min(green / count, 1),
            blue: min(blue / count, 1)
        )
    }

    private func blurred(_ image: CGImage, radius: Double) -> CGImage? {
        guard radius > 0.1 else { return image }
        let extent = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        let input = CIImage(cgImage: image)
        let output = input
            .clampedToExtent()
            .applyingGaussianBlur(sigma: radius)
            .cropped(to: extent)
        return context.createCGImage(output, from: extent)
    }
}
