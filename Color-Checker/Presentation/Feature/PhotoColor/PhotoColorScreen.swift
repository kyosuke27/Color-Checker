import SwiftUI

/// 写真に触れて色を取り、作成画面で使うかパレットとして保存する画面
struct PhotoColorScreen: View {
    /// 色を読み取る写真
    let reader: PhotoColorReader
    /// 見た目のテーマ
    let theme: Theme
    /// 「この色を使う」が押されたときの処理
    let onUse: (RGBValue) -> Void
    /// パレットを保存したときの処理
    let onPaletteSaved: () -> Void
    /// パレットのリポジトリ
    let paletteRepository: PaletteRepository = PaletteRepositoryImpl()

    /// 触れている位置（写真の左上を(0,0)、右下を(1,1)とする）
    @State private var point = CGPoint(x: 0.5, y: 0.5)
    /// パレットに入れる色
    @State private var pickedColors: [RGBValue] = []
    /// パレットの名前の入力を出すか
    @State private var isNameInputShown = false
    /// 入力中のパレットの名前
    @State private var paletteName = ""
    /// 保存に失敗したことを知らせるか
    @State private var isSaveErrorShown = false
    /// この画面を閉じる処理
    @Environment(\.dismiss) private var dismiss

    /// 触れている位置の色
    private var currentColor: RGBValue {
        reader.color(at: point)
    }

    /// 写真と、取った色の操作
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("写真に触れて色を選びます")
                    .font(.footnote)
                photo
                currentColorRow
                pickedColorsRow
                HStack(spacing: 12) {
                    actionButton("この色を使う") {
                        onUse(currentColor)
                        dismiss()
                    }
                    actionButton("パレットに保存") {
                        isNameInputShown = true
                    }
                    .disabled(!Palette.colorCountRange.contains(pickedColors.count))
                    .opacity(Palette.colorCountRange.contains(pickedColors.count) ? 1 : 0.4)
                }
            }
            .foregroundStyle(theme.fontColor)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Image(theme.id)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
        // 写真をなぞる操作で、画面が閉じないようにする
        .interactiveDismissDisabled()
        .alert("パレットの名前", isPresented: $isNameInputShown) {
            TextField(Palette.defaultName, text: $paletteName)
            Button("保存", action: savePalette)
            Button("キャンセル", role: .cancel) {}
        }
        .alert(ToastType.saveFailedMessage, isPresented: $isSaveErrorShown) {
            Button("OK", role: .cancel) {}
        }
    }

    /// 触れた位置に印を付ける写真
    private var photo: some View {
        Image(decorative: reader.image, scale: 1)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    ZStack {
                        Color.clear
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { movePoint(to: $0.location, in: geometry.size) }
                            )
                        // 明るい写真でも暗い写真でも見えるよう、白と黒の輪を重ねる
                        Circle()
                            .stroke(Color.white, lineWidth: 3)
                            .background(Circle().stroke(Color.black, lineWidth: 5))
                            .frame(width: 28, height: 28)
                            .position(x: point.x * geometry.size.width, y: point.y * geometry.size.height)
                            .allowsHitTesting(false)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 触れている色と、パレットに加えるボタン
    private var currentColorRow: some View {
        HStack(spacing: 12) {
            ColorCardView(color: currentColor.color, side: 52)
            VStack(alignment: .leading) {
                Text(currentColor.hexCode)
                    .fontWeight(.semibold)
                Text("\(currentColor.red),\(currentColor.green),\(currentColor.blue)")
                    .font(.footnote)
            }
            Spacer()
            Button {
                pickedColors.append(currentColor)
            } label: {
                Label("加える", systemImage: "plus.circle.fill")
                    .frame(minHeight: 44)
            }
            .disabled(pickedColors.count >= Palette.colorCountRange.upperBound)
        }
    }

    /// パレットに加えた色。押すと外れる
    private var pickedColorsRow: some View {
        HStack(spacing: 8) {
            if pickedColors.isEmpty {
                Text("2〜5色を加えると、パレットとして保存できます")
                    .font(.footnote)
            }
            ForEach(Array(pickedColors.enumerated()), id: \.offset) { item in
                Button {
                    pickedColors.remove(at: item.offset)
                } label: {
                    ColorCardView(color: item.element.color, side: 44)
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "xmark.circle.fill")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .black)
                                .offset(x: 5, y: -5)
                        }
                }
                .accessibilityLabel("\(item.element.hexCode) を外す")
            }
            Spacer(minLength: 0)
        }
        .frame(height: 52)
    }

    /// 画面下のボタン
    /// - Parameters:
    ///   - title: ボタンの文字
    ///   - action: 押されたときの処理
    /// - Returns: 横幅いっぱいのボタン
    private func actionButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(theme.registerButtonColor.registerButtonFontColor)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.registerButtonColor.registerButtonBackgroundColor)
                )
        }
    }

    /// 触れた位置を、写真の中の割合に直して覚える
    /// - Parameters:
    ///   - location: 触れた位置
    ///   - size: 表示中の写真の大きさ
    private func movePoint(to location: CGPoint, in size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        point = CGPoint(
            x: min(max(location.x / size.width, 0), 1),
            y: min(max(location.y / size.height, 0), 1)
        )
    }

    /// 加えた色をパレットとして保存し、画面を閉じる
    private func savePalette() {
        do {
            try paletteRepository.add(Palette(name: paletteName, colors: pickedColors))
            onPaletteSaved()
            dismiss()
        } catch {
            isSaveErrorShown = true
        }
    }
}
