import SwiftUI
import UIKit

struct EditFavoriteColorScreen: View {
    // FavoriteScreenからの受け渡し値
    @State var selectedColor: ColorData
    @State var red: String
    @State var green: String
    @State var blue: String
    @State var redSlider: Double
    @State var greenSlider: Double
    @State var blueSlider: Double
    @State var color: Color = .white
    @State var opacity: Float = 1.0
    @State var isShowToastType: ToastType?
    /// お知らせを一定時間後に消す処理
    @State private var toastTask: Task<Void, Never>?
    @State var memoText: String = ""
    @State var tagSelectedIndex: String = ""
    @State var tagData: [Tag] = []
    @State var checkerType: ColorCheckerType = .Input
    @State var isResetting: Bool = false
    @EnvironmentObject var appSettitngs: AppSettings
    
    let reposiroty: FavoriteColorRepository = FavoriteColorRepositoryImpl()
    let tagReposiroty: TagRepository = TagRepositoryImpl()
    
    init(selectedColor: ColorData) {
        self._selectedColor = State(initialValue: selectedColor)
        // RGB を文字列で初期化
        self._red = State(initialValue: String(selectedColor.red))
        self._green = State(initialValue: String(selectedColor.green))
        self._blue = State(initialValue: String(selectedColor.blue))
        // Slider
        self._redSlider = State(initialValue: Double(selectedColor.red))
        self._greenSlider = State(initialValue: Double(selectedColor.green))
        self._blueSlider = State(initialValue: Double(selectedColor.blue))
        self._tagSelectedIndex = State(initialValue: String(selectedColor.tagId))
        
        // Color と opacity を初期化
        self._opacity = State(initialValue: selectedColor.alpha)
        self._color = State(initialValue:
                                Color.rgba(
                                    r: Double(selectedColor.red),
                                    g: Double(selectedColor.green),
                                    b: Double(selectedColor.blue),
                                    a: Double(selectedColor.alpha)
                                )
        )
        
        // メモを初期化
        self._memoText = State(initialValue: selectedColor.memo)
    }
    
    /// 表示中の入力方法（入力欄またはスライダー）で指定しているRGB
    private var currentRGB: RGBValue {
        if checkerType == .Input {
            return RGBValue(redText: red, greenText: green, blueText: blue)
        }
        return RGBValue(redSlider: redSlider, greenSlider: greenSlider, blueSlider: blueSlider)
    }

    /// 指定中のRGBと不透明度から表示用の色を作る
    /// - Returns: 表示用の色
    private func RGBtoColor() -> Color {
        let rgb = currentRGB
        return Color.rgba(r: Double(rgb.red), g: Double(rgb.green), b: Double(rgb.blue), a: Double(opacity))
    }

    /// 入力方法を切り替えたときに、直前の色を切り替え先へ引き継ぐ
    /// - Parameter newType: 切り替え先の入力方法
    private func syncInputs(to newType: ColorCheckerType) {
        if newType == .Slider {
            let rgb = RGBValue(redText: red, greenText: green, blueText: blue)
            redSlider = Double(rgb.red)
            greenSlider = Double(rgb.green)
            blueSlider = Double(rgb.blue)
        } else {
            let rgb = RGBValue(redSlider: redSlider, greenSlider: greenSlider, blueSlider: blueSlider)
            red = String(rgb.red)
            green = String(rgb.green)
            blue = String(rgb.blue)
        }
    }

    /// スライダーのRGBと不透明度から表示用の色を作る
    /// - Parameters:
    ///   - r: 赤の値
    ///   - g: 緑の値
    ///   - b: 青の値
    /// - Returns: 表示用の色
    private func RGBtoColor(r: Double, g: Double, b: Double) -> Color {
        return Color.rgba(r: r, g: g, b: b, a: Double(opacity))
    }
    
    /// 入力を確認し、編集中の内容でお気に入りの色を更新する
    private func updateColor() {
        if let message = inputError ?? ColorInputValidator.memoError(memoText) {
            showToast(.error(message))
            return
        }
        // RGBと色コードがずれないよう、同じ値から両方を作る
        let rgb = currentRGB
        let saveColorData = ColorData(
            id: selectedColor.id,
            red: rgb.red,
            green: rgb.green,
            blue: rgb.blue,
            alpha: ColorConverter.roundedAlpha(opacity),
            hexColor: rgb.hexColor,
            memo: memoText,
            tagId: tagSelectedIndex
        )
        do {
            var colors = try reposiroty.getColor()
            guard let index = colors.firstIndex(where: { $0.id == selectedColor.id }) else {
                showToast(.error(ToastType.saveFailedMessage))
                return
            }
            colors[index] = saveColorData
            try reposiroty.saveColor(colors)
            showToast(.update)
        } catch {
            showToast(.error(ToastType.saveFailedMessage))
        }
    }

    /// 入力欄のRGBのエラーメッセージ。スライダーの場合や、問題がない場合はnil
    private var inputError: String? {
        guard checkerType == .Input else { return nil }
        return ColorInputValidator.rgbError([red, green, blue].map { $0.stringToInt() })
    }

    /// タグを読み込み、なくなったタグの選択を外す
    private func loadTags() {
        do {
            tagData = try tagReposiroty.readAll()
            if !tagData.contains(where: { $0.id == tagSelectedIndex }) {
                tagSelectedIndex = ""
            }
        } catch {
            showToast(.error(ToastType.loadFailedMessage))
        }
    }

    /// タグを削除する
    /// - Parameter tag: 削除するタグ
    private func deleteTag(_ tag: Tag) {
        do {
            try DeleteTagUseCase(colorRepository: reposiroty, tagRepository: tagReposiroty).execute(tag)
            loadTags()
        } catch {
            showToast(.error(ToastType.deleteFailedMessage))
        }
    }

    /// お知らせを表示し、一定時間後に消す
    /// - Parameter type: 表示するお知らせ
    private func showToast(_ type: ToastType) {
        isShowToastType = type
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            isShowToastType = nil
        }
    }

    var body: some View {
        ScrollView {
            ZStack {
                VStack(spacing: 8) {
                    Picker("Screentype", selection: $checkerType) {
                        Text("Input")
                            .tag(ColorCheckerType.Input)
                        Text("Slider")
                            .tag(ColorCheckerType.Slider)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: checkerType) { newType in
                        syncInputs(to: newType)
                        color = RGBtoColor()
                    }
                    if checkerType == .Input {
                        RGBRow(
                            red: $red,
                            green: $green,
                            blue: $blue,
                            onCopy: { showToast(.copySuccess) },
                            borderColor: appSettitngs.themeColor.stringValue.borderColor,
                            background: appSettitngs.themeColor.stringValue.textFieldColor.textBackgroundColor,
                            rgbRowBackground: appSettitngs.themeColor.stringValue.rgbArea.background
                        )
                        .padding(.top, 12)
                    } else if checkerType == .Slider {
                        VStack {
                            SliderView(redSlider: $redSlider, greenSlider: $greenSlider, blueSlider: $blueSlider, background: appSettitngs.themeColor.stringValue.rgbArea.background)
                            
                        }
                        .onChange(of: [redSlider, greenSlider, blueSlider]) { _ in
                            // isResettingがtrueの際に呼び出される
                            guard !isResetting else {
                                isResetting = false
                                return
                            }
                            self.color = RGBtoColor(r: redSlider, g: greenSlider, b: blueSlider)
                        }
                    }
                    ColorArea(color: $color, height: 180)
                    VStack {
                        BaseTextField(inputString: $memoText, width: .infinity, height: 0, type: .imageTextField, image: Image(systemName: "bubble.left"), imageColor: appSettitngs.themeColor.stringValue.textFieldColor.textFieldIconColor, borderColor: appSettitngs.themeColor.stringValue.borderColor, backgroundColor: appSettitngs.themeColor.stringValue.textFieldColor.textBackgroundColor, fontColor: appSettitngs.themeColor.stringValue.fontColor)
                        HStack {
                            ScrollView(.horizontal) {
                                HStack {
                                    ForEach(tagData) { tag in
                                        TagView(
                                            isSelectedIndex: $tagSelectedIndex,
                                            themeColor: appSettitngs.themeColor.stringValue,
                                            tag: tag,
                                            onTap: { tagSelectedIndex = tag.id },
                                            onDeleteTap: { deleteTag(tag) })
                                    }
                                }
                            }
                            .scrollIndicators(.hidden)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    HStack {
                        Text("A : \(String(format: "%.2f", opacity))")
                            .foregroundStyle(appSettitngs.themeColor.stringValue.fontColor)
                        Slider(value: $opacity, in: 0...1)
                            .onChange(of: opacity) { newValue in
                                opacity = ColorConverter.roundedAlpha(newValue)
                                color = RGBtoColor()
                            }
                    }
                    HStack {
                        BaseButton(text: "カラー表示", width: 360, bodyColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonBackgroundColor, borderColor: appSettitngs.themeColor.stringValue.borderColor, fontColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonFontColor, onTap: {
                            if let message = inputError {
                                showToast(.error(message))
                            } else {
                                color = RGBtoColor()
                            }
                        })
                    }
                    HStack {
                        BaseButton(text: "更新", width: 360, bodyColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonBackgroundColor, borderColor: appSettitngs.themeColor.stringValue.borderButtonColor, fontColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonFontColor, onTap: {
                            updateColor()
                        })
                    }
                    Spacer()
                    
                }
                .onAppear {
                    loadTags()
                }
                .toolbar {
                    ToolbarItem(placement: .keyboard) {
                        HStack {
                            Spacer()
                            Button {
                                UIApplication.shared.endEditing()
                            } label: {
                                Text("閉じる")
                            }
                            
                        }
                    }
                }
                .padding(.horizontal, 16)
                .background(
                    Image(appSettitngs.themeColor.stringValue.id)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                )
            }
        }
        // スクロールの位置にかかわらず見えるよう、画面の上端に重ねる
        .overlay(alignment: .top) {
            if let type = isShowToastType {
                ToastView(toastType: type)
                    .padding()
                    .allowsHitTesting(false)
            }
        }
        .background(
            Image(appSettitngs.themeColor.stringValue.id)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
    }
}

#Preview {
    let appSetting = AppSettings(id: "1234", themeColor: SettingImageType.blueColor)
    // 適当なダミーデータを用意
    let selectedColorData = ColorData(
        id: UUID().uuidString,
        red: 120,
        green: 180,
        blue: 240,
        alpha: 0.85,
        hexColor: "78B4F0",
        memo: "プレビュー用のメモ",
        tagId: ""
    )
    EditFavoriteColorScreen(selectedColor: selectedColorData)
        .environmentObject(appSetting)
}
