import Foundation
import Combine
import SwiftUI

class ColorCheckerViewModel: ObservableObject {
    @Published var state: ColorCheckerState
    // viewModel
    let interstitialViewModel: InterstitialViewModel
    // reposiroty
    let favoriteColorRepository: FavoriteColorRepository = FavoriteColorRepositoryImpl()
    let tagRepository: TagRepository = TagRepositoryImpl()
    // log const
    private let TAG: String = "ColorCheckerViewModel"

    init(interStitialViewModel: InterstitialViewModel) {
        self.state = ColorCheckerState(
            red: 0,
            green: 0,
            blue: 0,
            opacity: 1.0,
            memoText: "",
            toastType: nil,
            colorCheckerType: .Slider,
            isTagModal: false,
            tagName: "",
            tagsData: [],
            isSelectedTagId: "",
        )
        self.interstitialViewModel = interStitialViewModel
    }
    
    func onEvent(event: ColorCheckerEvent) {
        switch event {
        case .onAppear:
            onAppear()

        case .clearAll:
            clearAll()
            
        case let .changeColor(colorSettingType, value):
            changeColor(type: colorSettingType, value: value)

        case let .changeMemoText(text):
            changeMemoText(text: text)

        case let .changeOpacity(value):
            changeOpacity(value: value)
        
        case let .changeToastType(type):
            changeToastType(type: type)
        
        case .changeTagModal:
            changeShowTagModal()
        
        case let .changeTagText(text):
            changeTagNameText(tagNameText: text)

        case let .selectTagId(tagId):
            selectedTagId(tagId: tagId)

        case let .changePickerType(type):
            changePickerType(type: type)

        case .saveData:
            saveColor()

        case .saveTag:
            saveTag()

        case let .deleteTag(tag):
            deleteTag(tag: tag)
        }
        
    }
    
    // MARK: Event Function
    
    private func onAppear() {
        state.tagsData = tagRepository.readAll()
    }
    
    private func changeColor(type: ColorSettingType, value: Int) {
            switch type {
            case .red:
                state.red = value
                
            case .green:
                state.green = value
                
            case .blue:
                state.blue = value
            }
        }
    
    private func changeMemoText(text: String) {
        state.memoText = text
    }
    
    private func changeToastType(type: ToastType?) {
        state.toastType = type
    }
    
    private func changeTagNameText(tagNameText: String) {
        state.tagName = tagNameText
    }
    
    private func changeShowTagModal() {
        state.isTagModal.toggle()
    }
    
    private func selectedTagId(tagId: String) {
        state.isSelectedTagId = tagId
    }
    
    private func changePickerType(type: ColorCheckerType) {
        state.colorCheckerType = type
    }
    
    private func clearAll() {
        state.red = 0
        state.green = 0
        state.blue = 0
        state.opacity = 0.5
        state.memoText = ""
    }
        
        private func changeOpacity(value: Double) {
            state.opacity = value
        }
        
        private func clearState() {
            state.red = 0
            state.green = 0
            state.blue = 0
            state.memoText = ""
        }
        
        // MARK: エラーチェック
    
        // 入力されたRGBチェック
        private func checkRGB(red: Int, green: Int, blue: Int) -> String? {
            let UPPER_LIMIT = 255
            let LOWER_LIMIT = 0
            if  state.red > UPPER_LIMIT || state.green > UPPER_LIMIT || state.blue > UPPER_LIMIT {
                let message = "入力値は255以下にしてください。"
                return message
            }
            if state.red < LOWER_LIMIT || state.green < LOWER_LIMIT || state.blue < LOWER_LIMIT {
                let message = "入力値は0以上にしてください。"
                return message
            }
            
            return nil
        }
    
        // メッセージの長さをチェック
        private func checkMessageLimit(messageText: String) -> String? {
            let MESSAGE_LIMIT = 20
            
            if state.memoText.count > MESSAGE_LIMIT {
                let message = "入力値は20文字以下にしてください。"
                return message
            }
            return nil
        }
    
    private func delayChangeToastNil() {
        Task {
            try await Task.sleep(nanoseconds: 3_000_000_000)
            changeToastType(type: nil)
        }
    }
    
    /// 入力中の色を検証し、お気に入りに保存する
    private func saveColor() {
        // RGB範囲チェック
        if let valid = checkRGB(red: state.red, green: state.green, blue: state.blue) {
            state.toastType = .error(valid)
            delayChangeToastNil()
            return
        }
        // メッセージの長さをチェック
        if let valid = checkMessageLimit(messageText: state.memoText) {
            state.toastType = .error(valid)
            delayChangeToastNil()
            return
        }
        var colorsData = favoriteColorRepository.getColor()
        // Add New Favorite Data
        let saveColorData = ColorData(
            id: UUID().uuidString,
            red: ColorConverter.clamp(state.red),
            green: ColorConverter.clamp(state.green),
            blue: ColorConverter.clamp(state.blue),
            alpha: ColorConverter.roundedAlpha(state.opacity),
            hexColor: ColorConverter.hex(red: state.red, green: state.green, blue: state.blue),
            memo: state.memoText,
            tagId: state.isSelectedTagId
        )
        colorsData.append(saveColorData)
        // Save Favorite Colors Data
        favoriteColorRepository.saveColor(colorsData)
        state.toastType = .success
        delayChangeToastNil()
        self.interstitialViewModel.showAd()
    }
    
    private func saveTag() {
        if state.tagName.isEmpty {
            return
        }
        // Create Tag
        let tag = Tag(id: UUID().uuidString, tagName: state.tagName)
        state.tagsData.append(tag)
        print("state.tagsData \(state.tagsData)")
        tagRepository.save(state.tagsData)
        state.tagsData = tagRepository.readAll()
    }
    
    private func deleteTag(tag: Tag?) {
        guard let deleteTag = tag else {
            return
        }
        tagRepository.delete(deleteTag)
        state.tagsData = tagRepository.readAll()
    }
}
