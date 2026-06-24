//
//  AppContents.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
import Foundation
struct AppConstants {
    struct Data {
        static let viewDownloadFile = DownloadFile(name: "graphics-project-ver-1.jpeg", size: 2471978, date: Date(timeIntervalSince1970: 797231880.670475))
        
        static let emptyDownloadFile = DownloadFile(name: "", size: 0, date: Date())
        
        static let viewStatus = "Using 48% of available spaces, 724 duplicate files."
        
        static let viewDFI0Percent = DownloadFileInfo(name: "graphics-project-ver-1.tiff", progress: 0.0)
        static let viewDFI75Percent = DownloadFileInfo(name: "graphics-project-ver-1.tiff", progress: 0.75)
        static let viewDFI100Percent = DownloadFileInfo(name: "graphics-project-ver-1.tiff", progress: 1.0)
    }
}
