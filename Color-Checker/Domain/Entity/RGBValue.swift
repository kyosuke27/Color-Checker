import Foundation

/// 0〜255に収めたRGBの組
struct RGBValue: Equatable {
    /// 赤の値（0〜255）
    let red: Int
    /// 緑の値（0〜255）
    let green: Int
    /// 青の値（0〜255）
    let blue: Int

    /// 入力欄の文字列から作る
    /// - Parameters:
    ///   - redText: 赤の入力値
    ///   - greenText: 緑の入力値
    ///   - blueText: 青の入力値
    init(redText: String, greenText: String, blueText: String) {
        red = ColorConverter.clamp(text: redText)
        green = ColorConverter.clamp(text: greenText)
        blue = ColorConverter.clamp(text: blueText)
    }

    /// スライダーの値から作る
    /// - Parameters:
    ///   - redSlider: 赤のスライダーの値
    ///   - greenSlider: 緑のスライダーの値
    ///   - blueSlider: 青のスライダーの値
    init(redSlider: Double, greenSlider: Double, blueSlider: Double) {
        red = ColorConverter.clamp(Int(redSlider))
        green = ColorConverter.clamp(Int(greenSlider))
        blue = ColorConverter.clamp(Int(blueSlider))
    }

    /// 同じRGBから作った16進数の色コード（例：0A141E）
    var hexColor: String {
        ColorConverter.hex(red: red, green: green, blue: blue)
    }
}
