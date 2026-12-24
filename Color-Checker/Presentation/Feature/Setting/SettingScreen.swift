import SwiftUI

struct SettingScreen: View {
    @State var selectedImageType: SettingImageType = .defaultImage
    @EnvironmentObject var appSettings: AppSettings
    let appSettingReposiroty: AppSettingsRepository = AppSettingsRepositoryImpl()
    var body: some View {
        ScrollView {
            VStack {
                menuItemHeader("テーマカラー")
                colorItemRowView()
            }
            .padding()
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.extendedColors.component.borderColor, lineWidth: 1)
            )
            // テーマの選択と離すため、枠の外に置く
            InlineBannerAdView()
        }
        .onAppear {
            selectedImageType = appSettings.themeColor
        }
        .padding()
        .background(
            Image(appSettings.themeColor.stringValue.id)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
    }
    
    func menuItemHeader(_ title: String) -> some View {
        VStack(alignment: .leading) {
            HStack(alignment: .center) {
                Text(title)
                    .foregroundStyle(appSettings.themeColor.stringValue.fontColor)
                    .fontWeight(.bold)
                
            }
            Divider()
                .background(.white)
        }
        .frame(maxWidth: .infinity)
    }
    
    func colorItemRowView() -> some View {
        HStack {
            ForEach(SettingImageType.allCases, id: \.rawValue) {setting in
                SettingImageCardView(selectedSetingImagType: selectedImageType, settingImageType: setting, side: 45, onTap: {
                    selectedImageType = setting
                    appSettings.themeColor = setting
                    appSettingReposiroty.save(appSettings)
                })
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
}

#Preview {
    let appSetting = AppSettings(id: "1234", themeColor: SettingImageType.blueColor)
    SettingScreen()
        .environmentObject(appSetting)
        .environmentObject(AdStartManager())
}
