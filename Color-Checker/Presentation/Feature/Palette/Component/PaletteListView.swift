import SwiftUI

/// 保存したパレットの一覧
struct PaletteListView: View {
    /// 表示するパレット
    let palettes: [Palette]
    /// 見た目のテーマ
    let theme: Theme

    /// パレットの一覧。0件なら作り方を案内する
    var body: some View {
        ScrollView(showsIndicators: false) {
            if palettes.isEmpty {
                EmptyGuideView(
                    systemImage: "swatchpalette",
                    message: "パレットはまだありません。\n「色」の「パレットを作る」か、写真から2〜5色を選んで作れます。",
                    theme: theme
                )
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(palettes) { palette in
                        NavigationLink {
                            PaletteDetailScreen(palette: palette)
                        } label: {
                            card(palette)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                InlineBannerAdView()
            }
        }
    }

    /// パレット1つ分のカード
    /// - Parameter palette: 表示するパレット
    /// - Returns: 名前と色の帯
    private func card(_ palette: Palette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(palette.name)
                .lineLimit(1)
                .foregroundStyle(theme.fontColor)
            PaletteStripView(colors: palette.colors, height: 56)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(theme.tagColor.tagBackground)
                .shadow(color: theme.borderButtonColor, radius: 2, x: 2, y: 2)
        )
        .contentShape(Rectangle())
    }
}
