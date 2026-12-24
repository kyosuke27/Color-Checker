import XCTest
@testable import Color_Checker

/// 保存した色のデータ（ColorData）の単体テスト
@MainActor
final class ColorDataTests: XCTestCase {

    /// テスト用の色データを作る
    /// - Parameter hexColor: 保存済みの色コード
    /// - Returns: RGBが10・20・30の色データ
    private func makeColor(hexColor: String) -> ColorData {
        ColorData(id: "a", red: 10, green: 20, blue: 30, alpha: 1.0,
                  hexColor: hexColor, memo: "", tagId: "")
    }

    /// コピーする色コードが、#付きの6桁になることを確認する
    func testHexCodeHasSharpAndSixDigits() {
        XCTAssertEqual(makeColor(hexColor: "0A141E").hexCode, "#0A141E")
    }

    /// 色コードがずれて保存された色でも、RGBに合う値になることを確認する
    func testHexCodeUsesRGBWhenSavedCodeIsWrong() {
        XCTAssertEqual(makeColor(hexColor: "FFFFFF").hexCode, "#0A141E")
    }
}
