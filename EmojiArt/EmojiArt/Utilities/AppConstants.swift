//
//  AppConstants.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
import Foundation
struct AppConstants {
    struct Data {
        static var viewBearFace = ImageFile(name: "Bear Face", url: "/gallery/image?8", price: 438.22, checksum: UUID().uuidString)
        static var viewDogFace = ImageFile(name: "Dog Face", url: "/gallery/image?6", price: 43.22, checksum: UUID().uuidString)
        static var viewSBS = ImageFile(name: "Soccer Ballvariation Selector16", url: "/gallery/image?18", price: 38.22, checksum: UUID().uuidString)
        static var viewFoxFace = ImageFile(name: "Fox Face", url: "/gallery/image?11", price: 992.22, checksum: UUID().uuidString)
        static var viewTRAB = ImageFile(name: "Tennis Racquet And Ball", url: "/gallery/image?23", price: 99.22, checksum: UUID().uuidString)
        static var viewPC = ImageFile(name: "Personal Computer", url: "/gallery/image?33", price: 993.22, checksum: UUID().uuidString)
        
        static var localImg = "bearface"
    }
}
