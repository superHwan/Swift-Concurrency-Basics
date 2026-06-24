// 客户端提供股票名 + 实时价格
import Vapor
import Foundation

fileprivate let stockSymbols = ["AAPL", "MSFT", "NVDA", "AMZN", "META", "BIDU", "PDD", "NTES", "TSM", "INTC", "QCOM", "ADBE", "ORCL", "IBM", "PLTR", "AMD", "SNDL", "HOOD", "NOK", "TSLA", "PFE", "BABA"]

struct Ticker: Content {
    struct Symbol: Content {
        let name: String
        var value: Double
    }
    
    var symbols: [Symbol]
    
    mutating func enthropy() {
        symbols = symbols.map({ symbol in
            Symbol(name: symbol.name, value: max(0, symbol.value + Double.random(in: -3.14...3.14)))
        })
    }
}

struct Stocked {
    static func routes(_ app: Application) throws {
        /// 服务端发送 股票名
        app.get("littlejohn", "symbols") { request -> Response in
            let responseData = try! JSONEncoder().encode(stockSymbols)
            return Response(body: .init(data: responseData))
        }
        
        // 每次重新访问网站（刷新 / 重新请求），都会创建一个全新、独立的 Ticker 对象
        /// 服务端发送 指定股票的实时价格
        app.get("littlejohn", "ticker") { request -> Response in
            let watched = try? request.query.decode(String.self)
            let names = watched?.components(separatedBy: ",").filter(stockSymbols.contains)
            
            guard let names = names, !names.isEmpty else {
                let responseData = try! JSONSerialization.data(withJSONObject: ["error": "Not valid stock name found."],
                                                               options: .prettyPrinted)
                return Response(status: .internalServerError, body: .init(data: responseData))
            }
            
            let initalSymbols = names.map {
                Ticker.Symbol(name: $0, value: Double.random(in: 10...100))
            }
            
            // 数据：用 \n 分隔，即每行一个元素 + 流的形式
            let response = Response(body: .init(stream: { writer in
                // 第一次发送
                let initialResponse = try! JSONEncoder().encode(initalSymbols) + "\n".data(using: .utf8)! // 数据
                writer.write(.buffer(.init(data: initialResponse)), promise: nil)
                
                // 定时任务 + @Sendable 闭包内使用 var，不捕获外部var
                request.eventLoop.scheduleRepeatedTask(initialDelay: .zero, delay: .seconds(1)) { task in
                    // 创建 Ticker 实例以修改 initalSymbols
                    var currentTicker = Ticker(symbols: initalSymbols)
                    currentTicker.enthropy()
                    let updatedSymbols = currentTicker.symbols
                    
                    
                    // 再发送
                    let updateResponse = try! JSONEncoder().encode(updatedSymbols) + "\n".data(using: .utf8)! // 数据
                    writer.write(.buffer(.init(data: updateResponse)), promise: nil)
                }
            }))
            
            response.headers.add(name: .contentType, value: "application/octet-stream")
            return response
        }
        
        // actor 的写法
        app.get("littlejohnactor", "ticker") { request -> Response in
            let watched = try? request.query.decode(String.self)
            let names = watched?.components(separatedBy: ",").filter(stockSymbols.contains)
            
            guard let names = names, !names.isEmpty else {
                let responseData = try! JSONSerialization.data(withJSONObject: ["error": "Not valid stock name found."],
                                                               options: .prettyPrinted)
                return Response(status: .internalServerError, body: .init(data: responseData))
            }
            
            // 线程安全的 Actor
            actor TickerActor {
                var ticker: Ticker
                
                init(symbols: [Ticker.Symbol]) {
                    self.ticker = Ticker(symbols: symbols)
                }
                
                func enthropy() {
                    ticker.enthropy()
                }
                
                func getSymbols() -> [Ticker.Symbol] {
                    ticker.symbols
                }
            }
            
            let tickerActor = TickerActor(symbols: names.map{
                Ticker.Symbol(name: $0, value: Double.random(in: 10...100))
            })
            
            let response = Response(body: .init(stream: { writer in
                Task {
                    let symbols = await tickerActor.getSymbols()
                    let initialResponse = try! JSONEncoder().encode(symbols) + "\n".data(using: .utf8)!
                    writer.write(.buffer(.init(data: initialResponse)), promise: nil)
                }
                
                // 定时任务
                request.eventLoop.scheduleRepeatedTask(initialDelay: .zero, delay: .seconds(1)) { task in
                    Task {
                        await tickerActor.enthropy()
                        let symbols = await tickerActor.getSymbols()
                        let updatedResponse = try! JSONEncoder().encode(symbols) + "\n".data(using: .utf8)!
                        writer.write(.buffer(.init(data: updatedResponse)), promise: nil)
                    }
                }
            }))
            
            response.headers.add(name: .contentType, value: "application/octet-stream")
            return response
        }
    }
}
/*
 app.get("littlejohn", "ticker") 发送值样式：
 [{"AAPL": 102.86}, {"BABA": 23.43}]
 // .. waits a bit ...
 [{"AAPL": 103.45}, {"BABA": 23.08}]
 // .. waits some more ...
 [{"AAPL": 103.67}, {"BABA": 22.10}]
 // .. waits even some more ...
 [{"AAPL": 104.01}, {"BABA": 22.17}]
 */
