import SwiftUI

/// 一覧が空のときに、次にすることを案内する表示
struct EmptyGuideView: View {
    /// 案内の印
    let systemImage: String
    /// 案内の文
    let message: String
    /// ボタンの文字。nilならボタンを出さない
    var buttonText: String?
    /// 見た目のテーマ
    let theme: Theme
    /// ボタンが押されたときの処理
    var onTap: () -> Void = {}

    /// 印と文とボタン
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
            Text(message)
                .multilineTextAlignment(.center)
            if let buttonText {
                BaseButton(
                    text: buttonText,
                    width: 200,
                    bodyColor: theme.registerButtonColor.registerButtonBackgroundColor,
                    borderColor: theme.borderButtonColor,
                    fontColor: theme.registerButtonColor.registerButtonFontColor,
                    onTap: onTap
                )
            }
        }
        .foregroundStyle(theme.fontColor)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 64)
        .padding(.horizontal, 24)
    }
}
