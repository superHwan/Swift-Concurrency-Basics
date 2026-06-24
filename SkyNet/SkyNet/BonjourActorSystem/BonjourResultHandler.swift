//
//  BonjourResultHandler.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/18.
//
import Foundation
import Distributed

actor BonjourResultHandler: DistributedTargetInvocationResultHandler {
    typealias SerializationRequirement = BonjourActorSystem.SerializationRequirement
    
    private(set) var result: Result<Data?, any Error>?
    
    func onReturnVoid() async throws {
        result = .success(nil)
    }
    
    func onThrow<Err>(error: Err) async throws where Err : Error {
        result = .failure(error)
    }
    
    func onReturn<Success: SerializationRequirement>(value: Success) async throws {
        result = Result { try JSONEncoder().encode(value) }
    }
}
