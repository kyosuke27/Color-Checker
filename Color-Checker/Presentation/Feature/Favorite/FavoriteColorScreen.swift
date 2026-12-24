import SwiftUI
import UIKit

/// 保存した色の一覧画面
struct FavoriteColorScreen: View {
    @State var colorsData: [ColorData] = []
    @State var tagData: [Tag] = []
    @State var isSelectedIndex: String = ""
    /// 表示中のお知らせ
    @State private var toastType: ToastType?
    /// お知らせを一定時間後に消す処理
    @State private var toastTask: Task<Void, Never>?
    @EnvironmentObject var appSettings: AppSettings
    let repository = FavoriteColorRepositoryImpl()
    let tagReposiroty = TagRepositoryImpl()
    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(tagData) { tag in
                                TagView(
                                    isSelectedIndex: $isSelectedIndex,
                                    themeColor: appSettings.themeColor.stringValue,
                                    tag: tag,
                                    onTap: {
                                    if isSelectedIndex.isEmpty {
                                        self.isSelectedIndex = tag.id
                                    } else {
                                        self.isSelectedIndex = ""
                                    }
                                }, onDeleteTap: {
                                    tagReposiroty.delete(tag)
                                    tagData = tagReposiroty.readAll()
                                })
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onChange(of: isSelectedIndex) {newValue in
                    if self.isSelectedIndex.isEmpty {
                        self.colorsData = repository.getColor()
                        print("colorData \(self.colorsData)")
                    } else {
                        self.colorsData = repository.searchByTagId(newValue)
                    }
                }
                .frame(maxWidth: .infinity)
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 20) {
                        ForEach(colorsData) { color in
                            NavigationLink {
                                EditFavoriteColorScreen(selectedColor: color)
                            }label: {
                                FavoriteColorCardView(
                                    colorData: color,
                                    onCopyTap: { copyColorCode(of: color) },
                                    onDeleteTap: {
                                        repository.deleteColor(color.id)
                                        colorsData = repository.getColor()
                                    },
                                    height: 45,
                                    background: appSettings.themeColor.stringValue.tagColor.tagBackground,
                                    shadowColor: appSettings.themeColor.stringValue.borderButtonColor,
                                    fontColor: appSettings.themeColor.stringValue.fontColor
                                )
                                .padding(.horizontal, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .onAppear {
                        colorsData = repository.getColor()
                        tagData = tagReposiroty.readAll()
                    }
                    // 一覧の操作を邪魔しないよう最後に置き、色がないときは広告だけの画面にしない
                    if !colorsData.isEmpty {
                        InlineBannerAdView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            // 一覧の上に重ね、表示中もカードを操作できるようにする
            .overlay(alignment: .top) {
                if let toastType {
                    ToastView(toastType: toastType)
                        .padding()
                        .allowsHitTesting(false)
                }
            }
            .background {
                Image(appSettings.themeColor.stringValue.id)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                }
        }
        .navigationViewStyle(.stack)
    }

    /// 色コードをコピーし、コピーしたことを知らせる
    /// - Parameter color: コピーする色
    private func copyColorCode(of color: ColorData) {
        UIPasteboard.general.string = color.hexCode
        toastType = .copySuccess
        // 続けてコピーしたときに、前のお知らせの終了で早く消えないようにする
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
