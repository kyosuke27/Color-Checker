import SwiftUI
import UIKit
import PhotosUI
import StoreKit

/// 色を作って保存する画面
struct ColorCheckerScreen: View {
    @EnvironmentObject var appSettitngs: AppSettings
    @EnvironmentObject var interstitialViewModel: InterstitialViewModel
    let onEvent: (ColorCheckerEvent) -> Void
    var state: ColorCheckerState
    /// 選んだ写真
    @State private var photoItem: PhotosPickerItem?
    /// 写真を読み込んでいる最中か
    @State private var isPhotoLoading = false
    /// 色を取る写真
    @State private var photoReader: PhotoColorReader?
    /// アプリの評価をお願いする処理
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        ScrollView {
            ZStack {
                VStack(spacing: 8) {
                    Picker("Screentype",
                           selection: Binding<ColorCheckerType>(
                            get: { state.colorCheckerType },
                            set: {newValue in
                                onEvent(.changePickerType(newValue))
                            }
                           )
                    ) {
                        Image(systemName: "slider.horizontal.3")
                            .tag(ColorCheckerType.Slider)
                        Image(systemName: "numbers.rectangle")
                            .tag(ColorCheckerType.Input)
                    }
                    .background(appSettitngs.themeColor.stringValue.pickerColor.pickerBackground)
                    .pickerStyle(.segmented)
                    .cornerRadius(16)
                    if state.colorCheckerType == .Input {
                        RGBRow(
                            red: Binding<String>(
                                get: { String(state.red) },
                                set: { newValue in
                                    onEvent(.changeColor(.red, newValue.stringToInt()))
                                }
                            ),
                            green: Binding<String>(
                                get: { String(state.green) },
                                set: { newValue in
                                    onEvent(.changeColor(.green, newValue.stringToInt()))
                                }
                            ),
                            blue: Binding<String>(
                                get: { String(state.blue) },
                                set: { newValue in
                                    onEvent(.changeColor(.blue, newValue.stringToInt()))
                                }
                            ),
                            onCopy: { onEvent(.colorCopied) },
                            borderColor: appSettitngs.themeColor.stringValue.borderColor,
                            background: appSettitngs.themeColor.stringValue.textFieldColor.textBackgroundColor,
                            rgbRowBackground: appSettitngs.themeColor.stringValue.rgbArea.background,
                        )
                        .padding(.top, 12)
                        HexInputRow(
                            theme: appSettitngs.themeColor.stringValue,
                            onColor: { onEvent(.useColor($0)) },
                            onError: { onEvent(.showError("6桁の色コードを入力してください。")) }
                        )
                    } else if state.colorCheckerType == .Slider {
                        VStack {
                            SliderView(
                                redSlider: Binding<Double>(
                                    get: {
                                        state.red.intToDouble()
                                    },
                                    set: {newValue in
                                        onEvent(.changeColor(ColorSettingType.red, newValue.doubleToInt()))
                                    }
                                ),
                                greenSlider: Binding<Double>(
                                    get: {
                                        state.green.intToDouble()
                                    },
                                    set: {newValue in
                                        onEvent(.changeColor(ColorSettingType.green, newValue.doubleToInt()))
                                    }
                                ),
                                blueSlider: Binding<Double>(
                                    get: {
                                        state.blue.intToDouble()
                                    },
                                    set: {newValue in
                                        onEvent(.changeColor(ColorSettingType.blue, newValue.doubleToInt()))
                                    }
                                ),
                                background: appSettitngs.themeColor.stringValue.rgbArea.background
                            )
                            
                        }
                    }
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Group {
                            // iCloudの写真は取得に時間がかかるため、読み込み中だと分かるようにする
                            if isPhotoLoading {
                                ProgressView()
                            } else {
                                Label("写真から色を取る", systemImage: "photo")
                            }
                        }
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(appSettitngs.themeColor.stringValue.fontColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(appSettitngs.themeColor.stringValue.borderColor, lineWidth: 1)
                            )
                    }
                    .disabled(isPhotoLoading)
                    ColorArea(
                        color:
                            Binding<Color>(
                                get: {
                                    state.color
                                },
                                set: {_ in
                                    
                                }
                            ), height: 180
                    )
                    // 押す部品ではない色の見本の下に置き、誤タップを防ぐ
                    InlineBannerAdView()
                    VStack {
                        // メモ入力欄
                        BaseTextField(
                            inputString:
                                Binding<String>(
                                    get: {
                                        state.memoText
                                    },
                                    set: {newValue in
                                        onEvent(.changeMemoText(newValue))
                                    }
                                ),
                            width: .infinity,
                            height: 0,
                            type: .imageTextField,
                            image: Image(systemName: "bubble.left"),
                            imageColor: appSettitngs.themeColor.stringValue.textFieldColor.textFieldIconColor,
                            borderColor: appSettitngs.themeColor.stringValue.borderColor,
                            backgroundColor: appSettitngs.themeColor.stringValue.textFieldColor.textBackgroundColor,
                            fontColor: appSettitngs.themeColor.stringValue.fontColor
                        )
                        HStack {
                            ScrollView(.horizontal) {
                                HStack {
                                    ForEach(state.tagsData) { tag in
                                        TagView(
                                            isSelectedIndex: Binding<String>(
                                                get: { state.isSelectedTagId },
                                                set: { _ in }
                                            ),
                                            themeColor: appSettitngs.themeColor.stringValue,
                                            tag: tag,
                                            onTap: {
                                                onEvent(.selectTagId(tag.id))
                                            },
                                            onDeleteTap: {
                                                onEvent(.deleteTag(tag))
                                            },
                                        )
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                            .scrollIndicators(.hidden)
                            BaseButton(text: "＋",
                                       width: 40,
                                       bodyColor: appSettitngs.themeColor.stringValue.tagButtonColor.tagButtonColor,
                                       borderColor: appSettitngs.themeColor.stringValue.borderColor,
                                       fontColor: appSettitngs.themeColor.stringValue.fontColor,
                                       onTap: {
                                            onEvent(.changeTagModal)
                                        }
                            )
                            
                        }
                        .frame(maxWidth: .infinity)
                    }
                    HStack {
                        Text("A : \(String(format: "%.2f", state.opacity))")
                            .foregroundStyle(appSettitngs.themeColor.stringValue.fontColor)
                        Slider(value: Binding<Double>(
                            get: {
                                state.opacity
                            },
                            set: { newValue in
                                onEvent(.changeOpacity(newValue))
                            }
                        ), in: 0...1)
                    }
                    HStack {
                        BaseButton(
                            text: "リセット",
                            width: 360,
                            bodyColor: appSettitngs.themeColor.stringValue.resetButtonColor.resetButtonBackground,
                            borderColor: appSettitngs.themeColor.stringValue.borderButtonColor,
                            fontColor: appSettitngs.themeColor.stringValue.resetButtonColor.resetButtonFontColor,
                            onTap: {
                            onEvent(.clearAll)
                        })
                    }
                    HStack {
                        BaseButton(text: "保存", width: 360, bodyColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonBackgroundColor, borderColor: appSettitngs.themeColor.stringValue.borderButtonColor, fontColor: appSettitngs.themeColor.stringValue.registerButtonColor.registerButtonFontColor, onTap: {
                            onEvent(.saveData)
                        })
                    }
                    Spacer()
                }
                .onAppear {
                    onEvent(.onAppear)
                }
                .alert("タグ入力",
                       isPresented: Binding<Bool>(
                        get: { state.isTagModal },
                        set: { _ in onEvent(.changeTagModal) }
                       ),
                       actions: {
                    TextField("タグを入力",
                              text: Binding<String>(
                                get: {
                                    state.tagName
                                },
                                set: {newValue in
                                    onEvent(.changeTagText(newValue))
                                }
                              )
                    )
                    Button {
                        onEvent(.saveTag)
                        onEvent(.changeTagModal)
                    } label: {
                        Text("OK")
                    }
                    Button {
                        onEvent(.changeTagModal)
                    } label: {
                        Text("Cancel")
                    }
                })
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
            }
        }
        // スクロールの位置にかかわらず見えるよう、画面の上端に重ねる
        .overlay(alignment: .top) {
            if let type = state.toastType {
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
        .onChange(of: photoItem) { item in
            guard let item else { return }
            Task {
                await loadPhoto(item)
            }
        }
        .onChange(of: state.isReviewRequested) { isRequested in
            guard isRequested else { return }
            requestReview()
            onEvent(.reviewRequested)
        }
        .sheet(item: $photoReader) { reader in
            PhotoColorScreen(
                reader: reader,
                theme: appSettitngs.themeColor.stringValue,
                onUse: { onEvent(.useColor($0)) },
                onPaletteSaved: { onEvent(.paletteSaved) }
            )
        }
    }

    /// 選んだ写真を読み込み、色を取る画面を開く
    /// - Parameter item: 選んだ写真
    private func loadPhoto(_ item: PhotosPickerItem) async {
        isPhotoLoading = true
        defer { isPhotoLoading = false }
        let data = try? await item.loadTransferable(type: Data.self)
        // 同じ写真をもう一度選べるよう、選択を戻す
        photoItem = nil
        guard let data, let reader = PhotoColorReader(data: data) else {
            onEvent(.showError("写真を読み込めませんでした。"))
            return
        }
        photoReader = reader
    }
}

#Preview {
    let appSetting = AppSettings(id: "1234", themeColor: SettingImageType.blueColor)
    let interstitialViewModel = InterstitialViewModel()
    let viewModel = ColorCheckerViewModel(interStitialViewModel: interstitialViewModel)
    ColorCheckerScreen(
        onEvent: { viewModel.onEvent(event: $0) },
        state: viewModel.state)
    .environmentObject(appSetting)
    .environmentObject(AdStartManager())
}
