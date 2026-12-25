import Foundation

/// 0〜255に収めたRGBの組
struct RGBValue: Codable, Hashable {
    /// 赤の値（0〜255）
    let red: Int
    /// 緑の値（0〜255）
    let green: Int
    /// 青の値（0〜255）
    let blue: Int

    /// RGBの値から作る
    /// - Parameters:
    ///   - red: 赤の値
    ///   - green: 緑の値
    ///   - blue: 青の値
    init(red: Int, green: Int, blue: Int) {
        self.red = ColorConverter.clamp(red)
        self.green = ColorConverter.clamp(green)
        self.blue = ColorConverter.clamp(blue)
    }

    /// 16進数の色コードから作る。6桁の色コードでなければnil
    /// - Parameter hex: 色コード（#はあってもなくてもよい）
    init?(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") {
            text.removeFirst()
        }
        // Int の変換は「+」なども受け付けるため、先に文字を確認する
        let digits = Set("0123456789abcdefABCDEF")
        guard text.count == 6, text.allSatisfy({ digits.contains($0) }), let value = Int(text, radix: 16) else {
            return nil
        }
        self.init(red: value >> 16, green: (value >> 8) & 0xFF, blue: value & 0xFF)
    }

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

    /// ほかのアプリで使える、#付きの色コード
    var hexCode: String {
        "#" + hexColor
    }
}
