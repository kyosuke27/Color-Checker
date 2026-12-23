import SwiftUI

struct FavoriteColorScreen: View {
    @State var colorsData: [ColorData] = []
    @State var tagData: [Tag] = []
    @State var isSelectedIndex: String = ""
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
            .background {
                Image(appSettings.themeColor.stringValue.id)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                }
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    let appSetting = AppSettings(id: "1234", themeColor: SettingImageType.blueColor)
    FavoriteColorScreen()
        .environmentObject(appSetting)
        .environmentObject(AdStartManager())
}
