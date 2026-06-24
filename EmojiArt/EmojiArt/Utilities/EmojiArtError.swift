//
//  EmojiArtError.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/4.
//
import Foundation

enum EmojiArtError: Error, LocalizedError {
    case downloadFailed
    case openFolderFailed
    case failedToGeneratePNGData(String)
    case fileDoesNotPersisted
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .downloadFailed:
            return "Download failed."
        case .openFolderFailed:
            return "Couldn't open the application support folder."
        case .failedToGeneratePNGData(let key):
            return "Couldn't save image \(key)."
        case .fileDoesNotPersisted:
            return "Image not persisted."
        case .invalidData:
            return "Invalid image data."
        }
    }
}
