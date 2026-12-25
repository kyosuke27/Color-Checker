import SwiftUI

extension RGBValue {
    /// 画面に表示する色
    var color: Color {
        Color.rgba(r: Double(red), g: Double(green), b: Double(blue))
    }
}
