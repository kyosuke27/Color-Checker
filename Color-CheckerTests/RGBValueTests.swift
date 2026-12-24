import XCTest
@testable import Color_Checker

/// 編集画面で使うRGBの組（RGBValue）の単体テスト
@MainActor
final class RGBValueTests: XCTestCase {

    /// スライダーの値と色コードが同じ色になることを確認する
    func testSliderValueMatchesHexColor() {
        let value = RGBValue(redSlider: 10.9, greenSlider: 20, blueSlider: 255)

        XCTAssertEqual([value.red, value.green, value.blue], [10, 20, 255])
        XCTAssertEqual(value.hexColor, "0A14FF")
    }

    /// 入力欄の範囲外の値を収めたRGBと、色コードが一致することを確認する
    func testTextValueMatchesHexColor() {
        let value = RGBValue(redText: "300", greenText: "20", blueText: "abc")

        XCTAssertEqual([value.red, value.green, value.blue], [255, 20, 0])
        XCTAssertEqual(value.hexColor, "FF1400")
    }

    /// 同じ色なら、入力欄とスライダーのどちらから作っても等しいことを確認する
    func testTextAndSliderMakeSameValue() {
        XCTAssertEqual(
            RGBValue(redText: "10", greenText: "20", blueText: "30"),
            RGBValue(redSlider: 10, greenSlider: 20, blueSlider: 30)
        )
    }
}
