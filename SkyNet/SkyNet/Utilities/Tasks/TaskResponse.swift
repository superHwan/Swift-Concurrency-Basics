//
//  TaskResponse.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/18.
//
import Foundation

struct TaskResponse: Codable {
    let result: Data?
    let id: UUID
}
