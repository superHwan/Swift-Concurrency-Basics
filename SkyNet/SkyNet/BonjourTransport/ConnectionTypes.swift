//
//  ConnectionTypes.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/21.
//

import Network

/// Constants for Bonjour service discovery.
public enum NetworkServiceConstants {
    /// Bonjour service type: `_skynet_nw`(ALPN) + `._tcp` (transport protocol).
    public static let serviceType = "_skynet_nw._tcp"
    
    /// TXT record key for filtering endpoints by matching the device ID.
    public static let deviceIdentifier = "device-identifier"
    
    /// UserDefaults local persistent key
    public static let localDeviceNameStorageKey = "LocalDeviceUniqueName"
}
