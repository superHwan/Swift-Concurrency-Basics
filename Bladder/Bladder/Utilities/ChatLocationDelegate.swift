//
//  ChatLocationDelegate.swift
//  Bladder
//
//  Created by Sanny on 2026/5/22.
//
// 委托模式，供续体改写为现代化 async/await 函数

import CoreLocation
import Foundation

class ChatLocationDelegate: NSObject, CLLocationManagerDelegate {
    typealias LocationContinuation = CheckedContinuation<CLLocation, Error>
    private var continuation: LocationContinuation? // 接收到位置/异常前，一直持有续体
    
    init(manager: CLLocationManager, continuation: LocationContinuation) {
        self.continuation = continuation
        super.init()
        manager.delegate = self // 设置委托为自身
        manager.requestWhenInUseAuthorization() // 请求当前授权状态
    }
    
    deinit {
        continuation?.resume(throwing: CancellationError()) // 旧对象无返回 + 创建新对象：销毁旧续体
    }
    
    /// 位置权限更新时执行
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined: // 未授权，对应首次进入 app
            break
        case .authorizedAlways, .authorizedWhenInUse: // 已授权
            manager.startUpdatingLocation() // 开启获取定位信息
        default: // 拒绝（restricted，denied）
            continuation?.resume(throwing: CLError(.denied))
            continuation = nil
        }
    }
    
    /// 定位信息更新时执行
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            return
        }
        continuation?.resume(returning: location)
        continuation = nil
    }
    
    /// 处理异常
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}
