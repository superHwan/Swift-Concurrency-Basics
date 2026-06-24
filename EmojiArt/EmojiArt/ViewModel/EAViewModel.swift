//
//  EAViewModel.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
import Combine
import Foundation

actor EAViewModel: ObservableObject {
    @Published @MainActor var imageFeed: [ImageFile] = []
    
    /// 验证计数器
    private(set) var verifiedCount: Int = 0
    
    /// 验证 imageFeed 所有元素的 checksum 属性
    func verifiedImages() async throws {
        try await withThrowingTaskGroup(of: Void.self) { group in // 非 actor EAViewModel 域，内部需 await 切域
            await imageFeed.forEach { imgfile in
                group.addTask {
                    try await Checksum.verify(imgfile.checksum)
                    await self.increaseVerifiedCount()
                }
            }
            
            try await group.waitForAll() // 等待所有任务完成
        }
    }
    
    private func increaseVerifiedCount() {
        verifiedCount += 1
    }
    
    // actor EAViewModel 域，不涉及可变状态
    nonisolated func loadImages() async throws {
        // 切 MainActor 域
        await MainActor.run {
            imageFeed.removeAll()
        }
        // 切 MainActor 域
        guard let url = await EmojiArtAPI.EndPoint.images.url else {
            throw URLError(.badURL)
        }
        
        let (data, urlResponse) = try await URLSession.shared.data(from: url)
        
        // 验证网络响应
        guard let response = urlResponse as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 解码数据
        guard let decodedData = try? JSONDecoder().decode([ImageFile].self, from: data) else {
            throw URLError(.cannotDecodeRawData)
        }
        
        await MainActor.run {
            imageFeed = decodedData
        }
    }
    
    // actor EAViewModel 域，不涉及可变状态
    nonisolated func downloadImage(_ image: ImageFile) async throws -> Data {
        // 切 MainActor 域
        guard let url = await EmojiArtAPI.EndPoint.image(image.url).url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // 验证网络响应
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return data
    }
}
