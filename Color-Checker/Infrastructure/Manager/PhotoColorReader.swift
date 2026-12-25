import CoreGraphics
import Foundation
import ImageIO

/// 写真の指定した場所の色を読み取る部品
struct PhotoColorReader: Identifiable {
    /// 写真ごとの識別子
    let id = UUID()
    /// 向きを直し、sRGBにそろえた写真
    let image: CGImage

    /// 1画素あたりのバイト数（赤・緑・青・余白）
    private static let bytesPerPixel = 4
    /// 1画素ずつの色。左上から右下へ並ぶ
    private let pixels: [UInt8]

    /// 写真のデータから作る。画像として読めなければnil
    /// - Parameters:
    ///   - data: 写真のデータ
    ///   - maxPixelSize: 長い辺の上限。大きな写真でメモリーを使いすぎないようにする
    init?(data: Data, maxPixelSize: Int = 1600) {
        // 縦向きの写真でも見た目どおりの位置になるよう、向きを反映して読み込む
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let original = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        self.init(image: original)
    }

    /// 向きが正しい画像から作る
    /// - Parameter image: 元の画像
    init?(image original: CGImage) {
        let width = original.width
        let height = original.height
        var buffer = [UInt8](repeating: 255, count: width * height * Self.bytesPerPixel)
        // 広い色域の写真でも、画面と保存する値の基準がそろうようsRGBに直す
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let context: CGImage? = buffer.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(
                data: bytes.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * Self.bytesPerPixel,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else {
                return nil
            }
            context.draw(original, in: CGRect(x: 0, y: 0, width: width, height: height))
            return context.makeImage()
        }
        guard let converted = context else { return nil }
        image = converted
        pixels = buffer
    }

    /// 指定した場所の色を返す
    /// - Parameter point: 写真の左上を(0,0)、右下を(1,1)とした位置。外側は端の色とする
    /// - Returns: その場所の色
    func color(at point: CGPoint) -> RGBValue {
        let centerX = min(max(Int(point.x * CGFloat(image.width)), 0), image.width - 1)
        let centerY = min(max(Int(point.y * CGFloat(image.height)), 0), image.height - 1)
        // 写真のざらつきで値がぶれないよう、周りを含む3×3画素を平均する
        var total = (red: 0, green: 0, blue: 0)
        var count = 0
        for y in max(centerY - 1, 0)...min(centerY + 1, image.height - 1) {
            for x in max(centerX - 1, 0)...min(centerX + 1, image.width - 1) {
                let index = (y * image.width + x) * Self.bytesPerPixel
                total.red += Int(pixels[index])
                total.green += Int(pixels[index + 1])
                total.blue += Int(pixels[index + 2])
                count += 1
            }
        }
        return RGBValue(red: total.red / count, green: total.green / count, blue: total.blue / count)
    }
}
