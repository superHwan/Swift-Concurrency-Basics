//
//  LJAPI.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/29.
//
import Foundation

struct LJAPI {
    enum EndPoint {
        case symbols
        case ticker(String)
        
        static let baseURL = URL(string: "http://localhost:8080/littlejohn")
        
        var url: URL? {
            switch self {
            case .symbols: // http://localhost:8080/littlejohn/symbols
                return EndPoint.baseURL?.appending(path: "/symbols")
            case .ticker(let selected): // http://localhost:8080/littlejohn/ticker?BABA,AAPL
                return EndPoint.baseURL?.appending(path: "/ticker").appending(queryItems: [URLQueryItem(name: selected, value: nil)])
            }
        }
    }
}
/*
 symbols 的值样式：
  ["AAPL", "MSFT", "NVDA", "AMZN", "META", "BIDU", "PDD", "NTES", "TSM", "INTC", "QCOM", "ADBE", "ORCL", "IBM", "PLTR", "AMD", "SNDL", "HOOD", "NOK", "TSLA", "PFE", "BABA"]
  
 ticker 的值样式：
 [{"AAPL": 102.86}, {"BABA": 23.43}]
 // .. waits a bit ...
 [{"AAPL": 103.45}, {"BABA": 23.08}]
 // .. waits some more ...
 [{"AAPL": 103.67}, {"BABA": 22.10}]
 // .. waits even some more ...
 [{"AAPL": 104.01}, {"BABA": 22.17}]
 */
