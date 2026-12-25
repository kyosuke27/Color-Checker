import CoreGraphics
import ImageIO
import XCTest
@testable import Color_Checker

/// 写真からの色の読み取り（PhotoColorReader）と、色コードの読み取りの単体テスト
@MainActor
final class PhotoColorReaderTests: XCTestCase {

    /// 上半分が赤、下半分が青の画像を作る
    /// - Returns: 10×20画素の画像
    private func makeImage() throws -> CGImage {
        let colorSpace = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try XCTUnwrap(CGContext(
            data: nil, width: 10, height: 20, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        // CGContextは左下が原点のため、上半分は y が大きい側になる
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 10, width: 10, height: 10))
        context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        return try XCTUnwrap(context.makeImage())
    }

    /// 見た目の上下と同じ位置の色を返すことを確認する
    func testReadsColorAtPosition() throws {
        let image = try makeImage()
        let reader = try XCTUnwrap(PhotoColorReader(image: image))

        XCTAssertEqual(reader.color(at: CGPoint(x: 0.5, y: 0.2)), RGBValue(red: 255, green: 0, blue: 0))
        XCTAssertEqual(reader.color(at: CGPoint(x: 0.5, y: 0.8)), RGBValue(red: 0, green: 0, blue: 255))
    }

    /// 画像の端と外側でも、端の色を返すことを確認する
    func testReadsEdgeColorOutsideImage() throws {
        let image = try makeImage()
        let reader = try XCTUnwrap(PhotoColorReader(image: image))

        XCTAssertEqual(reader.color(at: CGPoint(x: -1, y: -1)), RGBValue(red: 255, green: 0, blue: 0))
        XCTAssertEqual(reader.color(at: CGPoint(x: 1, y: 2)), RGBValue(red: 0, green: 0, blue: 255))
    }

    /// 横倒しで記録された写真でも、見た目どおりの位置の色を返すことを確認する
    func testAppliesPhotoOrientation() throws {
        let data = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil))
        // 180度回して表示する指定（EXIFの3）なので、上が青、下が赤に見える
        let properties = [kCGImagePropertyOrientation: 3] as CFDictionary
        CGImageDestinationAddImage(destination, try makeImage(), properties)
        XCTAssertTrue(CGImageDestinationFinalize(destination))

        let reader = try XCTUnwrap(PhotoColorReader(data: data as Data))

        XCTAssertEqual(reader.color(at: CGPoint(x: 0.5, y: 0.2)), RGBValue(red: 0, green: 0, blue: 255))
        XCTAssertEqual(reader.color(at: CGPoint(x: 0.5, y: 0.8)), RGBValue(red: 255, green: 0, blue: 0))
    }

    /// 画像ではないデータは読み込まないことを確認する
    func testRejectsInvalidData() {
        XCTAssertNil(PhotoColorReader(data: Data("text".utf8)))
    }

    /// #の有無や大文字小文字にかかわらず、6桁の色コードを読めることを確認する
    func testReadsHexCode() {
        XCTAssertEqual(RGBValue(hex: "#0A141E"), RGBValue(red: 10, green: 20, blue: 30))
        XCTAssertEqual(RGBValue(hex: " ff8000 "), RGBValue(red: 255, green: 128, blue: 0))
    }

    /// 6桁の色コードではない文字を受け付けないことを確認する
    func testRejectsInvalidHexCode() {
        for text in ["", "#FFF", "GG0000", "+12345", "#1234567"] {
            XCTAssertNil(RGBValue(hex: text), text)
        }
    }
}
