import Foundation

/// タグを削除し、そのタグが付いていた色をタグなしに戻す処理
struct DeleteTagUseCase {
    /// 色のリポジトリ
    let colorRepository: FavoriteColorRepository
    /// タグのリポジトリ
    let tagRepository: TagRepository

    /// 使うリポジトリを受け取る（テストでは差し替える）
    /// - Parameters:
    ///   - colorRepository: 色のリポジトリ
    ///   - tagRepository: タグのリポジトリ
    init(
        colorRepository: FavoriteColorRepository = FavoriteColorRepositoryImpl(),
        tagRepository: TagRepository = TagRepositoryImpl()
    ) {
        self.colorRepository = colorRepository
        self.tagRepository = tagRepository
    }

    /// タグを削除する。色は消さず、タグなしに戻す
    /// - Parameter tag: 削除するタグ
    /// - Throws: 読み込みや保存に失敗した場合は `FileException`
    func execute(_ tag: Tag) throws {
        let colors = try colorRepository.getColor()
        // 存在しないタグを指す色を残さないよう、先に色からタグを外す
        if colors.contains(where: { $0.tagId == tag.id }) {
            try colorRepository.saveColor(colors.map { $0.tagId == tag.id ? $0.removingTag() : $0 })
        }
        try tagRepository.delete(tag)
    }
}
