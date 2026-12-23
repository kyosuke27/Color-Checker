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
    
    /// 編集中の内容でお気に入りの色を更新して保存する
    private func updateColor() {
        // Get Favorite Colors Data
        
        var colorsData: [ColorData] = reposiroty.getColor()
        // Add New Favorite Data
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
        if let index = colorsData.firstIndex(where: { $0.id == selectedColor.id }) {
            colorsData[index] = saveColorData
            reposiroty.saveColor(colorsData)
            return
        } else {
            return
        }
    }
    
    private func getColor() {
        let colorsData: [ColorData] = reposiroty.getColor()
        print("colorsData : \(colorsData)")
        colorsData.forEach { color in
            print(color)
        }
    }
    
    /// RGB入力値の範囲エラーを返す（0〜255に収めた後で判定するため、現状は常にnil）
    /// - Parameters:
    ///   - red: 赤の入力値
    ///   - green: 緑の入力値
    ///   - blue: 青の入力値
    /// - Returns: エラーメッセージ。問題なければnil
    private func isValidRGB(red: String, green: String, blue: String) -> String? {
        let upperLimit = 255
        let r = ColorConverter.clamp(text: red)
        let g = ColorConverter.clamp(text: green)
        let b = ColorConverter.clamp(text: blue)
        if r > upperLimit || g > upperLimit || b > upperLimit {
            return "入力値は255以下にしてください。"
        }
        return nil
    }
    
    private func isValidMessage(messageText: String) -> String? {
        let messageLimit = 20
        
        if memoText.count > messageLimit {
            let message = "入力値は20文字以下にしてください。"
            return message
        }
        return nil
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
                            isShowToastType: $isShowToastType,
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
                            print("isResetting \(isResetting)")
                            print("red: \(redSlider) green: \(greenSlider) blue: \(blueSlider)")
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
                                            onDeleteTap: { tagReposiroty.delete(tag)
                                            tagData = tagReposiroty.readAll()
                                        })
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
                            if let valid = isValidRGB(red: red, green: green, blue: blue) {
                                self.isShowToastType = .error(valid)
                                Task {
                                    try await Task.sleep(nanoseconds: 3_000_000_000)
                                    self.isShowToastType = nil
                                }
                                return
                            } else {
                                color = RGBtoColor()
                            }
                        })
                    }
                    HStack {
                        BaseButton(text: "更新", width: 360, bodyColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonBackgroundColor, borderColor: appSettitngs.themeColor.stringValue.borderButtonColor, fontColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonFontColor, onTap: {
                            if checkerType == .Input {
                                if let valid = isValidRGB(red: red, green: green, blue: blue) {
                                    self.isShowToastType = .error(valid)
                                    Task {
                                        try await Task.sleep(nanoseconds: 3_000_000_000)
                                        self.isShowToastType = nil
                                    }
                                    return
                                }
                                if let valid = isValidMessage(messageText: memoText) {
                                    self.isShowToastType = .error(valid)
                                    Task {
                                        try await Task.sleep(nanoseconds: 3_000_000_000)
                                        self.isShowToastType = nil
                                    }
                                    return
                                }
                            }
                            updateColor()
                            self.isShowToastType = .update
                            Task {
                                try await Task.sleep(nanoseconds: 3_000_000_000)
                                self.isShowToastType = nil
                            }
                        })
                    }
                    Spacer()
                    
                }
                .onAppear {
                    tagData = tagReposiroty.readAll()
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
                if let type = isShowToastType {
                    VStack {
                        ToastView(toastType: type)
                        Spacer()
                    }
                    .padding()
                }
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
