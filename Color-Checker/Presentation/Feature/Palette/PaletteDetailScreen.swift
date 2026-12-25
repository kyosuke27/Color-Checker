import SwiftUI
import UIKit

/// パレットの色を確認し、コピー・共有・削除する画面
struct PaletteDetailScreen: View {
    /// 表示するパレット
    let palette: Palette
    /// パレットのリポジトリ
    let repository: PaletteRepository = PaletteRepositoryImpl()
    /// 共有する画像
    @State private var shareImage: Image?
    /// 表示中のお知らせ
    @State private var toastType: ToastType?
    /// お知らせを一定時間後に消す処理
    @State private var toastTask: Task<Void, Never>?
    /// 削除の確認を出すか
    @State private var isDeleteConfirmShown = false
    @EnvironmentObject private var appSettings: AppSettings
    /// 前の画面に戻る処理
    @Environment(\.dismiss) private var dismiss

    /// 選択中のテーマ
    private var theme: Theme {
        appSettings.themeColor.stringValue
    }

    /// 色の一覧と操作ボタン
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text(palette.name)
                    .font(.title2.bold())
                    .foregroundStyle(theme.fontColor)
                ForEach(Array(palette.colors.enumerated()), id: \.offset) { item in
                    colorRow(item.element)
                }
                if let shareImage {
                    ShareLink(item: shareImage, preview: SharePreview(palette.name, image: shareImage)) {
                        Label("画像で共有", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .foregroundStyle(theme.fontColor)
                }
                Button(role: .destructive) {
                    isDeleteConfirmShown = true
                } label: {
                    Label("パレットを削除", systemImage: "trash")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .padding()
        }
        .overlay(alignment: .top) {
            if let toastType {
                ToastView(toastType: toastType)
                    .padding()
                    .allowsHitTesting(false)
            }
        }
        .background(
            Image(theme.id)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
        .confirmationDialog("このパレットを削除しますか？", isPresented: $isDeleteConfirmShown, titleVisibility: .visible) {
            Button("削除", role: .destructive, action: deletePalette)
            Button("キャンセル", role: .cancel) {}
        }
        .onAppear(perform: makeShareImage)
    }

    /// 色1つ分の行。押すと色コードをコピーする
    /// - Parameter color: 表示する色
    /// - Returns: 色の行
    private func colorRow(_ color: RGBValue) -> some View {
        Button {
            UIPasteboard.general.string = color.hexCode
            showToast(.copySuccess)
        } label: {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.color)
                    .frame(width: 72, height: 56)
                VStack(alignment: .leading) {
                    Text(color.hexCode)
                        .fontWeight(.semibold)
                    Text("\(color.red),\(color.green),\(color.blue)")
                        .font(.footnote)
                }
                Spacer()
                Image(systemName: "doc.on.doc")
            }
            .foregroundStyle(theme.fontColor)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(theme.tagColor.tagBackground)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("色コード \(color.hexCode) をコピー")
    }

    /// 共有する画像を作る
    private func makeShareImage() {
        guard shareImage == nil else { return }
        let renderer = ImageRenderer(content: PaletteShareView(palette: palette))
        // 共有先で拡大しても文字がぼやけない細かさにする
        renderer.scale = 3
        if let image = renderer.uiImage {
            shareImage = Image(uiImage: image)
        }
    }

    /// パレットを削除し、前の画面に戻る
    private func deletePalette() {
        do {
            try repository.delete(palette.id)
            dismiss()
        } catch {
            showToast(.error(ToastType.deleteFailedMessage))
        }
    }

    /// お知らせを表示し、一定時間後に消す
    /// - Parameter type: 表示するお知らせ
    private func showToast(_ type: ToastType) {
        toastType = type
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            toastType = nil
        }
    }
}
