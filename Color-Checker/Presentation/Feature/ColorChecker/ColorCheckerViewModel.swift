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
    /// タグの削除処理
    private let deleteTagUseCase = DeleteTagUseCase()
    /// 保存回数に応じて、保存後にすることを決める処理
    private let afterSaveUseCase = AfterSaveUseCase()
    /// お知らせを一定時間後に消す処理
    private var toastTask: Task<Void, Never>?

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

        case let .useColor(color):
            useColor(color)

        case let .showError(message):
            showToast(.error(message))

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

        case .reviewRequested:
            state.isReviewRequested = false

        case .paletteSaved:
            showToast(.success)

        case .saveTag:
            saveTag()

        case let .deleteTag(tag):
            deleteTag(tag: tag)
        }
        
    }
    
    // MARK: Event Function
    
    private func onAppear() {
        loadTags()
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
    
    /// 写真や色コードから取り出した色を、入力中の色にする
    /// - Parameter color: 使う色
    private func useColor(_ color: RGBValue) {
        state.red = color.red
        state.green = color.green
        state.blue = color.blue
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

    /// お知らせを表示し、一定時間後に消す
    /// - Parameter type: 表示するお知らせ
    private func showToast(_ type: ToastType) {
        state.toastType = type
        // 続けて表示したときに、前のお知らせの終了で早く消えないようにする
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            state.toastType = nil
        }
    }

    /// 入力中の色を検証し、お気に入りに保存する
    private func saveColor() {
        if let message = ColorInputValidator.rgbError([state.red, state.green, state.blue])
            ?? ColorInputValidator.memoError(state.memoText) {
            showToast(.error(message))
            return
        }
        let color = ColorData(
            id: UUID().uuidString,
            red: ColorConverter.clamp(state.red),
            green: ColorConverter.clamp(state.green),
            blue: ColorConverter.clamp(state.blue),
            alpha: ColorConverter.roundedAlpha(state.opacity),
            hexColor: ColorConverter.hex(red: state.red, green: state.green, blue: state.blue),
            memo: state.memoText,
            tagId: state.isSelectedTagId
        )
        do {
            try favoriteColorRepository.saveColor(favoriteColorRepository.getColor() + [color])
        } catch {
            showToast(.error(ToastType.saveFailedMessage))
            return
        }
        showToast(.success)
        switch afterSaveUseCase.execute() {
        case .none:
            break

        case .showAd:
            interstitialViewModel.showAd()

        case .requestReview:
            state.isReviewRequested = true
        }
    }

    /// 入力中の名前でタグを保存する
    private func saveTag() {
        if state.tagName.isEmpty {
            return
        }
        let tag = Tag(id: UUID().uuidString, tagName: state.tagName)
        do {
            // 画面の一覧ではなく保存済みの一覧に足し、読み込めなかったタグを消さないようにする
            try tagRepository.save(tagRepository.readAll() + [tag])
            state.tagsData = try tagRepository.readAll()
        } catch {
            showToast(.error(ToastType.saveFailedMessage))
        }
    }

    /// タグを削除し、選択中なら選択を外す
    /// - Parameter tag: 削除するタグ
    private func deleteTag(tag: Tag) {
        do {
            try deleteTagUseCase.execute(tag)
            loadTags()
        } catch {
            showToast(.error(ToastType.deleteFailedMessage))
        }
    }

    /// タグを読み込み、なくなったタグの選択を外す
    private func loadTags() {
        do {
            state.tagsData = try tagRepository.readAll()
            if !state.tagsData.contains(where: { $0.id == state.isSelectedTagId }) {
                state.isSelectedTagId = ""
            }
        } catch {
            showToast(.error(ToastType.loadFailedMessage))
        }
    }
}
