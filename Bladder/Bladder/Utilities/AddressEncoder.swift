//
//  AddressEncoder.swift
//  Bladder
//
//  Created by Sanny on 2026/5/24.
//
import MapKit
import CoreLocation
import Contacts

enum AddressEncoder {
    // 基于可逃逸闭包的异步操作，供给续体转换为 async/await 形式
    /// 提升地址的易读性
    static func addressFor(location: CLLocation, completion: @escaping (String?, Error?) -> Void) {
        
        if #available(iOS 26.0, *) { // MapKit
            Task {
                do {
                    guard let request = MKReverseGeocodingRequest(location: location),
                          let mapitem = try await request.mapItems.first,
                          let address = mapitem.address else {
                        completion(nil, MKError(.placemarkNotFound))
                        return
                    }
                    completion(address.fullAddress, nil) // 中国香港特别行政区中西区林士街2号
                } catch {
                    completion(nil, error)
                }
            }
        } else { // CoreLocation
            // Fallback on earlier versions
            let geocoder = CLGeocoder()
            
            Task {
                do {
                    guard let placemark = try await geocoder.reverseGeocodeLocation(location).first,
                          let address = placemark.postalAddress else {
                        completion(nil, CLError(.geocodeFoundNoResult))
                        return
                    }
                    completion(CNPostalAddressFormatter.string(from: address, style: .mailingAddress), nil) // 中国香港特别行政区中西区林士街2号
                } catch {
                    completion(nil, error)
                }
            }
        }
    }
}
