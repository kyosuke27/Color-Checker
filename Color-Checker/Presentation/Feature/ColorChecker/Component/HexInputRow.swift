import SwiftUI

/// 16進数の色コードを入力する欄
struct HexInputRow: View {
    /// 入力中の文字
    @State private var text = ""
    /// 見た目のテーマ
    let theme: Theme
    /// 正しい色コードが入力されたときの処理
    let onColor: (RGBValue) -> Void
    /// 色コードとして読めないときの処理
    let onError: () -> Void

    /// 入力欄と反映ボタン
    var body: some View {
        HStack {
            TextField("色コード", text: $text, prompt: Text("#0A141E").foregroundColor(theme.fontColor.opacity(0.3)))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .submitLabel(.done)
                .onSubmit(apply)
                .foregroundStyle(theme.fontColor)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.textFieldColor.textBackgroundColor.opacity(0.9))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.borderColor, lineWidth: 1)
                )
            BaseButton(
                text: "反映",
                width: 64,
                bodyColor: theme.tagButtonColor.tagButtonColor,
                borderColor: theme.borderColor,
                fontColor: theme.fontColor,
                onTap: apply
            )
        }
    }

    /// 入力された色コードを読み取り、結果を伝える
    private func apply() {
        guard let color = RGBValue(hex: text) else {
            onError()
            return
        }
        onColor(color)
    }
}
