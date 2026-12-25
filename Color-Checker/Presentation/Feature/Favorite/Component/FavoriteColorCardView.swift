import SwiftUI

/// お気に入りの色1件を表示するカード
struct FavoriteColorCardView: View {
    /// 表示する色
    let colorData: ColorData
    /// 色コードが押されたときの処理
    let onCopyTap: () -> Void
    /// 削除ボタンが押されたときの処理
    let onDeleteTap: () -> Void
    let height: CGFloat
    let background: Color
    let shadowColor: Color
    let fontColor: Color

    func numToPercent(fNum: Float) -> Int {
        return Int((fNum * 100).rounded())
    }

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .center) {
                        ColorCardView(color: Color.rgba(r: Double(colorData.red), g: Double(colorData.green), b: Double(colorData.blue)), side: height)
                }
                Spacer(minLength: 0)
                // 押しやすいよう、RGBと色コードの範囲全体をコピーボタンにする
                Button {
                    onCopyTap()
                } label: {
                    VStack(alignment: .leading) {
                        Text("\(colorData.red),\(colorData.green),\(colorData.blue)")
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        HStack(spacing: 4) {
                            Text(colorData.hexCode)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 12))
                        }
                    }
                    // 幅の狭い端末の2列表示でも、色コードが省略されない大きさにする
                    .font(.system(size: 14))
                    .foregroundStyle(fontColor)
                    .frame(height: height)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel("色コード \(colorData.hexCode) をコピー")
                .padding(.trailing, 4)
                Spacer(minLength: 0)
                Button {
                    onDeleteTap()
                } label: {
                    Image(systemName: "xmark")
                        .tint(fontColor)
                        .frame(width: 12, height: 12)
                }
            }
            Divider()
                .background(Color.extendedColors.component.borderColor)
            Text("透明度 \(numToPercent(fNum: colorData.alpha))%")
                .font(.system(size: 14))
                .minimumScaleFactor(0.6)
                .foregroundStyle(fontColor)
            Text("メモ：\(colorData.memo)")
                .font(.system(size: 14))
                .minimumScaleFactor(0.6)
                .foregroundStyle(fontColor)

        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(background)
                .shadow(color: shadowColor, radius: 2, x: 2, y: 2)
        )
    }
}

#Preview {
    let colorData: ColorData = ColorData(id: UUID().uuidString, red: 100, green: 100, blue: 100, alpha: 0.5, hexColor: "FFFFFF", memo: "Test", tagId: "")
    VStack {
        HStack {
            FavoriteColorCardView(colorData: colorData, onCopyTap: {}, onDeleteTap: {}, height: 50, background: .black.opacity(0.8), shadowColor: .black.opacity(0.2), fontColor: .black)
            FavoriteColorCardView(colorData: colorData, onCopyTap: {}, onDeleteTap: {}, height: 50, background: .black.opacity(0.8), shadowColor: .black.opacity(0.2), fontColor: .black)
        }
        FavoriteColorCardView(colorData: colorData, onCopyTap: {}, onDeleteTap: {}, height: 50, background: .black.opacity(0.8), shadowColor: .black.opacity(0.2), fontColor: .black)
    }
}
