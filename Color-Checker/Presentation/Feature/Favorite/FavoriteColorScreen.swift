import SwiftUI
import UIKit

/// 保存した色とパレットの一覧画面
struct FavoriteColorScreen: View {
    /// 一覧に表示するもの
    private enum Mode {
        /// 1色ずつの色
        case colors
        /// 複数の色を組にしたパレット
        case palettes
    }

    /// 案内から色を作る画面へ移る処理
    var onCreateTap: () -> Void = {}
    /// 色のリポジトリ
    let repository: FavoriteColorRepository = FavoriteColorRepositoryImpl()
    /// タグのリポジトリ
    let tagRepository: TagRepository = TagRepositoryImpl()
    /// パレットのリポジトリ
    let paletteRepository: PaletteRepository = PaletteRepositoryImpl()
    /// 色を並べる2列の指定
    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    /// 表示中の一覧
    @State private var mode = Mode.colors
    /// 表示する色（絞り込み後）
    @State private var colorsData: [ColorData] = []
    /// 色の読み込みに失敗したか
    @State private var isColorLoadFailed = false
    /// 保存済みのタグ
    @State private var tagData: [Tag] = []
    /// 保存済みのパレット
    @State private var palettes: [Palette] = []
    /// 絞り込み中のタグの識別子。絞り込まないときは空文字
    @State private var selectedTagId = ""
    /// パレットに入れる色を選んでいる最中か
    @State private var isSelecting = false
    /// パレットに入れる色。選んだ順に並ぶ
    @State private var selectedColors: [ColorData] = []
    /// パレットの名前の入力を出すか
    @State private var isNameInputShown = false
    /// 入力中のパレットの名前
    @State private var paletteName = ""
    /// 表示中のお知らせ
    @State private var toastType: ToastType?
    /// お知らせを一定時間後に消す処理
    @State private var toastTask: Task<Void, Never>?
    @EnvironmentObject var appSettings: AppSettings

    /// 選択中のテーマ
    private var theme: Theme {
        appSettings.themeColor.stringValue
    }

    /// 一覧の切り替えと、色またはパレットの一覧
    var body: some View {
        NavigationView {
            VStack {
                Picker("表示", selection: $mode) {
                    Text("色").tag(Mode.colors)
                    Text("パレット").tag(Mode.palettes)
                }
                .pickerStyle(.segmented)
                .background(theme.pickerColor.pickerBackground)
                .cornerRadius(8)
                .padding(.horizontal, 12)
                if mode == .colors {
                    tagRow
                    selectionBar
                    colorList
                } else {
                    PaletteListView(palettes: palettes, theme: theme)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            // 一覧の上に重ね、表示中もカードを操作できるようにする
            .overlay(alignment: .top) {
                if let toastType {
                    ToastView(toastType: toastType)
                        .padding()
                        .allowsHitTesting(false)
                }
            }
            .background {
                Image(theme.id)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .onAppear(perform: load)
            .onChange(of: selectedTagId) { _ in
                load()
            }
            .onChange(of: mode) { _ in
                finishSelecting()
            }
            .alert("パレットの名前", isPresented: $isNameInputShown) {
                TextField(Palette.defaultName, text: $paletteName)
                Button("保存", action: savePalette)
                Button("キャンセル", role: .cancel) {}
            }
        }
        .navigationViewStyle(.stack)
    }

    /// 絞り込みに使うタグの列
    private var tagRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(tagData) { tag in
                    TagView(
                        isSelectedIndex: $selectedTagId,
                        themeColor: theme,
                        tag: tag,
                        onTap: {
                            // 選択中のタグなら解除し、別のタグならそのまま切り替える
                            selectedTagId = selectedTagId == tag.id ? "" : tag.id
                        },
                        onDeleteTap: { deleteTag(tag) }
                    )
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 4)
        }
        .frame(maxWidth: .infinity)
    }

    /// パレットに入れる色を選ぶための操作
    @ViewBuilder
    private var selectionBar: some View {
        if isSelecting {
            HStack {
                Button("やめる", action: finishSelecting)
                    .frame(minHeight: 44)
                Spacer()
                Text("2〜5色を選択（\(selectedColors.count)）")
                    .font(.footnote)
                Spacer()
                Button("作成") {
                    paletteName = ""
                    isNameInputShown = true
                }
                .frame(minHeight: 44)
                .disabled(!Palette.colorCountRange.contains(selectedColors.count))
            }
            .foregroundStyle(theme.fontColor)
            .padding(.horizontal, 16)
        } else if colorsData.count >= Palette.colorCountRange.lowerBound {
            Button {
                isSelecting = true
            } label: {
                Label("パレットを作る", systemImage: "swatchpalette")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .foregroundStyle(theme.fontColor)
        }
    }

    /// 色の一覧。0件なら次にすることを案内する
    private var colorList: some View {
        ScrollView(showsIndicators: false) {
            if colorsData.isEmpty {
                emptyGuide
            } else {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 20) {
                    ForEach(colorsData) { color in
                        if isSelecting {
                            selectableCard(color)
                        } else {
                            NavigationLink {
                                EditFavoriteColorScreen(selectedColor: color)
                            } label: {
                                card(color)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                // 一覧の操作を邪魔しないよう最後に置き、色がないときは広告だけの画面にしない
                InlineBannerAdView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// 色が0件のときの案内
    @ViewBuilder
    private var emptyGuide: some View {
        if isColorLoadFailed {
            // 色が消えたと誤解されないよう、0件の案内とは分ける
            EmptyGuideView(
                systemImage: "exclamationmark.triangle",
                message: "保存した色を読み込めませんでした。\nアプリを開き直してください。",
                theme: theme
            )
        } else if selectedTagId.isEmpty {
            EmptyGuideView(
                systemImage: "paintpalette",
                message: "保存した色が、ここに並びます。\nスライダーや写真から色を作ってみましょう。",
                buttonText: "色を作る",
                theme: theme,
                onTap: onCreateTap
            )
        } else {
            EmptyGuideView(systemImage: "tag", message: "このタグの色はありません。", theme: theme)
        }
    }

    /// 色1件のカード
    /// - Parameter color: 表示する色
    /// - Returns: コピーと削除ができるカード
    private func card(_ color: ColorData) -> some View {
        FavoriteColorCardView(
            colorData: color,
            onCopyTap: { copyColorCode(of: color) },
            onDeleteTap: { deleteColor(color) },
            height: 45,
            background: theme.tagColor.tagBackground,
            shadowColor: theme.borderButtonColor,
            fontColor: theme.fontColor
        )
        .padding(.horizontal, 4)
    }

    /// パレットに入れるかを選べるカード
    /// - Parameter color: 表示する色
    /// - Returns: 選んだ順番の印が付くカード
    private func selectableCard(_ color: ColorData) -> some View {
        let order = selectedColors.firstIndex { $0.id == color.id }
        return Button {
            toggleSelection(color)
        } label: {
            card(color)
                // 選択中は、カードの中のコピーと削除を押せないようにする
                .allowsHitTesting(false)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: order.map { "\($0 + 1).circle.fill" } ?? "circle")
                        .font(.system(size: 24))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Color.white, order == nil ? Color.white : Color.blue)
                        .padding(4)
                        .background(Circle().fill(.black.opacity(0.3)))
                        .padding(6)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(color.hexCode)
        .accessibilityAddTraits(order == nil ? [] : .isSelected)
    }

    /// 色・タグ・パレットを読み込む
    private func load() {
        isColorLoadFailed = false
        // 1つが読めなくても、ほかの一覧は表示できるように分けて読み込む
        do {
            tagData = try tagRepository.readAll()
            // ほかの画面でタグが消された場合は、絞り込みを解除する
            if !tagData.contains(where: { $0.id == selectedTagId }) {
                selectedTagId = ""
            }
        } catch {
            showToast(.error(ToastType.loadFailedMessage))
        }
        do {
            if selectedTagId.isEmpty {
                colorsData = try repository.getColor()
            } else {
                colorsData = try repository.searchByTagId(selectedTagId)
            }
        } catch {
            isColorLoadFailed = true
            showToast(.error(ToastType.loadFailedMessage))
        }
        do {
            palettes = try paletteRepository.getAll()
        } catch {
            showToast(.error(ToastType.loadFailedMessage))
        }
    }

    /// 色を削除する
    /// - Parameter color: 削除する色
    private func deleteColor(_ color: ColorData) {
        do {
            try repository.deleteColor(color.id)
            load()
        } catch {
            showToast(.error(ToastType.deleteFailedMessage))
        }
    }

    /// タグを削除する
    /// - Parameter tag: 削除するタグ
    private func deleteTag(_ tag: Tag) {
        do {
            try DeleteTagUseCase(colorRepository: repository, tagRepository: tagRepository).execute(tag)
            load()
        } catch {
            showToast(.error(ToastType.deleteFailedMessage))
        }
    }

    /// パレットに入れる色の選択を切り替える
    /// - Parameter color: 押された色
    private func toggleSelection(_ color: ColorData) {
        if let index = selectedColors.firstIndex(where: { $0.id == color.id }) {
            selectedColors.remove(at: index)
        } else if selectedColors.count < Palette.colorCountRange.upperBound {
            selectedColors.append(color)
        }
    }

    /// 選んだ色をパレットとして保存し、パレットの一覧を表示する
    private func savePalette() {
        do {
            let colors = selectedColors.map { RGBValue(red: $0.red, green: $0.green, blue: $0.blue) }
            try paletteRepository.add(Palette(name: paletteName, colors: colors))
            mode = .palettes
            load()
            showToast(.success)
        } catch {
            showToast(.error(ToastType.saveFailedMessage))
        }
    }

    /// 色の選択を終える
    private func finishSelecting() {
        isSelecting = false
        selectedColors = []
    }

    /// 色コードをコピーし、コピーしたことを知らせる
    /// - Parameter color: コピーする色
    private func copyColorCode(of color: ColorData) {
        UIPasteboard.general.string = color.hexCode
        showToast(.copySuccess)
    }

    /// お知らせを表示し、一定時間後に消す
    /// - Parameter type: 表示するお知らせ
    private func showToast(_ type: ToastType) {
        toastType = type
        // 続けて表示したときに、前のお知らせの終了で早く消えないようにする
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled else { return }
            toastType = nil
        }
    }
}

#Preview {
    let appSetting = AppSettings(id: "1234", themeColor: SettingImageType.blueColor)
    FavoriteColorScreen()
        .environmentObject(appSetting)
        .environmentObject(AdStartManager())
}
