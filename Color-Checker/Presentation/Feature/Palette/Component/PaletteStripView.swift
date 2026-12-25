import SwiftUI

/// パレットの色を横に並べた帯
struct PaletteStripView: View {
    /// 並べる色
    let colors: [RGBValue]
    /// 帯の高さ
    let height: CGFloat

    /// 色の帯
    var body: some View {
        HStack(spacing: 0) {
            // 同じ色が2つ入る場合があるため、色ではなく順番で区別する
            ForEach(Array(colors.enumerated()), id: \.offset) { item in
                item.element.color
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.extendedColors.component.borderColor, lineWidth: 1)
        )
    }
}
