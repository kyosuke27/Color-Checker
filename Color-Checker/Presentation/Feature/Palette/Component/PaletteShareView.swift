import SwiftUI

/// 共有する画像の内容
struct PaletteShareView: View {
    /// 共有するパレット
    let palette: Palette

    /// 色と色コードを並べた画像
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(palette.name)
                .font(.system(size: 22, weight: .bold))
                .lineLimit(1)
            HStack(spacing: 0) {
                ForEach(Array(palette.colors.enumerated()), id: \.offset) { item in
                    VStack(spacing: 8) {
                        item.element.color
                            .frame(height: 160)
                        Text(item.element.hexCode)
                            .font(.system(size: 13, design: .monospaced))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
            Text("Palette Box")
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding(20)
        .frame(width: 400)
        // 端末の表示設定にかかわらず、同じ見た目の画像にする
        .foregroundColor(.black)
        .background(Color.white)
    }
}
