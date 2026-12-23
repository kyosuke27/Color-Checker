import XCTest
@testable import Color_Checker

/// 色の値の変換（ColorConverter）の単体テスト
@MainActor
final class ColorConverterTests: XCTestCase {

    /// 範囲内の値はそのまま、範囲外の値は0〜255に収まることを確認する
    func testClampKeepsValueInRange() {
        XCTAssertEqual(ColorConverter.clamp(-1), 0)
        XCTAssertEqual(ColorConverter.clamp(0), 0)
        XCTAssertEqual(ColorConverter.clamp(128), 128)
        XCTAssertEqual(ColorConverter.clamp(255), 255)
        XCTAssertEqual(ColorConverter.clamp(256), 255)
    }

    /// 空文字は255、数字以外は0、数字は0〜255に収めた値になることを確認する
    func testClampTextConvertsInputText() {
        XCTAssertEqual(ColorConverter.clamp(text: ""), 255)
        XCTAssertEqual(ColorConverter.clamp(text: "abc"), 0)
        XCTAssertEqual(ColorConverter.clamp(text: "12"), 12)
        XCTAssertEqual(ColorConverter.clamp(text: "300"), 255)
        XCTAssertEqual(ColorConverter.clamp(text: "-5"), 0)
    }

    /// 16進数の色コードが大文字6桁・0埋めで作られることを確認する
    func testHexIsUppercaseSixDigits() {
        XCTAssertEqual(ColorConverter.hex(red: 10, green: 20, blue: 30), "0A141E")
        XCTAssertEqual(ColorConverter.hex(red: 0, green: 0, blue: 0), "000000")
        XCTAssertEqual(ColorConverter.hex(red: 255, green: 255, blue: 255), "FFFFFF")
    }

    /// 範囲外の値でも色コードが6桁のまま、0〜255に収めた値になることを確認する
    func testHexClampsOutOfRangeValues() {
        XCTAssertEqual(ColorConverter.hex(red: 300, green: -5, blue: 16), "FF0010")
    }

    /// 不透明度（Double）が小数第2位に丸められることを確認する
    func testRoundedAlphaFromDouble() {
        XCTAssertEqual(ColorConverter.roundedAlpha(0.456), 0.46, accuracy: 0.0001)
        XCTAssertEqual(ColorConverter.roundedAlpha(0.994), 0.99, accuracy: 0.0001)
        XCTAssertEqual(ColorConverter.roundedAlpha(0.0), 0.0, accuracy: 0.0001)
        XCTAssertEqual(ColorConverter.roundedAlpha(1.0), 1.0, accuracy: 0.0001)
    }

    /// 不透明度（Float）が小数第2位に丸められることを確認する
    func testRoundedAlphaFromFloat() {
        XCTAssertEqual(ColorConverter.roundedAlpha(Float(0.456)), 0.46, accuracy: 0.0001)
        XCTAssertEqual(ColorConverter.roundedAlpha(Float(0.5)), 0.5, accuracy: 0.0001)
    }
}
