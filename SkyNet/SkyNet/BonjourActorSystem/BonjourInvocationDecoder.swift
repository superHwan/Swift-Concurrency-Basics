//
//  BonjourInvocationDecoder.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/18.
//

import Foundation
import Distributed

struct BonjourInvocationDecoder: DistributedTargetInvocationDecoder {
    typealias SerializationRequirement = BonjourActorSystem.SerializationRequirement
    
    private var message = InvocationMessage()
    private let decoder = JSONDecoder()
    
    init(data: Data) {
        if let message = try? JSONDecoder().decode(InvocationMessage.self, from: data) {
            self.message = message
        }
    }
    
    mutating func decodeGenericSubstitutions() throws -> [any Any.Type] {
        []
    }
    
    mutating func decodeNextArgument<Argument: SerializationRequirement>() throws -> Argument {
        try decoder.decode(Argument.self, from: message.arguments.removeFirst())
    }
    
    mutating func decodeErrorType() throws -> (any Any.Type)? {
        InvocationMessage.typeWithName(message.errorType)
    }
    
    mutating func decodeReturnType() throws -> (any Any.Type)? {
        InvocationMessage.typeWithName(message.returnType)
    }
}
