import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Strips EXIF metadata from image data before it leaves the device.
///
/// iOS photos carry GPS coordinates, capture timestamps, device make/
/// model, and lens metadata by default. Uploading them raw exposes
/// precise location to anyone who downloads the photo and runs exiftool,
/// which is both a privacy leak and a privacy-policy violation (our
/// policy promises "we do not track your location"). Stripping EXIF
/// at the client layer is the cleanest fix — server-side stripping
/// is possible but adds a Supabase Edge Function dependency and
/// creates a window where the raw file sits in storage with GPS intact.
///
/// This implementation uses Image I/O to re-encode the image without
/// metadata. It preserves pixel data, color space, and orientation,
/// but drops every EXIF, GPS, TIFF, IPTC, and maker-note key.
enum PhotoSanitizer {

    /// Re-encodes JPEG data without EXIF/GPS/maker metadata. If anything
    /// fails, returns the original data so the upload still succeeds
    /// (fail-open rather than fail-closed — the alternative is a broken
    /// photo upload, which users would experience as a mysterious bug).
    static func stripEXIF(_ data: Data, compressionQuality: Double = 0.85) -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source) else {
            return data
        }

        let outputData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            outputData,
            type,
            1,
            nil
        ) else {
            return data
        }

        // Metadata keys to explicitly zero out. Setting each to
        // kCFNull in the destination properties dictionary removes
        // the corresponding dictionary from the output.
        let scrubbedProperties: [CFString: Any] = [
            kCGImagePropertyExifDictionary: kCFNull as Any,
            kCGImagePropertyExifAuxDictionary: kCFNull as Any,
            kCGImagePropertyGPSDictionary: kCFNull as Any,
            kCGImagePropertyTIFFDictionary: kCFNull as Any,
            kCGImagePropertyIPTCDictionary: kCFNull as Any,
            kCGImagePropertyJFIFDictionary: kCFNull as Any,
            kCGImagePropertyMakerAppleDictionary: kCFNull as Any,
            kCGImagePropertyMakerCanonDictionary: kCFNull as Any,
            kCGImagePropertyMakerNikonDictionary: kCFNull as Any,
            kCGImagePropertyMakerMinoltaDictionary: kCFNull as Any,
            kCGImagePropertyMakerFujiDictionary: kCFNull as Any,
            kCGImagePropertyMakerOlympusDictionary: kCFNull as Any,
            kCGImagePropertyMakerPentaxDictionary: kCFNull as Any,
            // Drop thumbnail too — thumbnails sometimes carry their own
            // GPS dict.
            kCGImagePropertyThumbnailImages: kCFNull as Any,
            // Keep orientation so re-encoded photo displays correctly.
            // kCGImagePropertyOrientation is intentionally not scrubbed.
            kCGImageDestinationLossyCompressionQuality: compressionQuality,
        ]

        CGImageDestinationAddImageFromSource(
            destination,
            source,
            0,
            scrubbedProperties as CFDictionary
        )

        guard CGImageDestinationFinalize(destination) else {
            return data
        }

        return outputData as Data
    }
}
