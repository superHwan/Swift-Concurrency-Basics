//
//  GalleryTests.swift
//  VprServer
//
//  Created by Sanny on 2026/5/29.
//
@testable import VprServer
import VaporTesting
import Testing

@Suite("App Tests")
struct GalleryTests {
    @Test("Test Hello World Route")
    func helloWorld() async throws {
        try await withApp(configure: configure) { app in
            try await app.testing().test(.GET, "hello", afterResponse: { res async in
                #expect(res.status == .ok)
                #expect(res.body.string == "Hello, world!")
            })
        }
    }
    
    // 测试链接是否有效
    @Test("Test /gallery/images")
    func testImages() async throws {
        try await withApp(configure: configure) { app in
            try await app.testing().test(.GET, "gallery/images") { res async in
                #expect(res.status == .ok)
            }
        }
    }
}
