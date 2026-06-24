//
//  SSAPI.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
import Foundation

struct SSAPI {
    enum EndPoint {
        case list
        case status
        case download(String)
        
        static let baseURL = URL(string: "http://localhost:8080/files")
        
        var url: URL? {
            switch self {
            case .list: //http://localhost:8080/files/list
                return EndPoint.baseURL?.appending(path: "/list")
            case .status: //http://localhost:8080/files/status
                return EndPoint.baseURL?.appending(path: "/status")
            case .download(let fileName): //http://localhost:8080/files/download?=fileName（vapor 能将 = 去掉）
                return EndPoint.baseURL?.appending(path: "/download").appending(queryItems: [URLQueryItem(name: "", value: fileName)])
            }
        }
    }
}
/*
 list 值的样式：JSON
 [{"name":"graphics-project-ver-1.tiff","size":53773578,"date":797231880.670372},
 {"name":"graphics-project-ver-1.jpeg","size":2471978,"date":797231880.670475},
 {"name":"graphics-project-ver-2.tiff","size":53773578,"date":797329080.67056},
 {"name":"graphics-project-ver-2.jpeg","size":2471978,"date":797329080.670627},
 {"name":"graphics-project-ver-3.tiff","size":53773578,"date":797426280.670694},
 {"name":"graphics-project-ver-3.jpeg","size":2471978,"date":797426280.670756}]
 
 status 值的样式：纯文本
 Using 48% of available spaces, 724 duplicate files.
 
 download 值的样式：流
 图片数据（tiff/jpeg）
 -> 通过 UIImage(data:) 可得到图片
 */
