import Foundation
import Vapor

struct ServerStatus: Content {
    let activeUsers: Int
}

struct Message: Content {
    let id: UUID
    let user: String?
    let message: String
    var date: Date
}

// 用 queue.sync {...} 串行队列进行保护
fileprivate let queue = DispatchQueue(label: "sync")

nonisolated(unsafe) var responseUUID = UUID()

nonisolated(unsafe) fileprivate var messages: [Message] = []

nonisolated(unsafe) fileprivate var users = [String : Date]()

func countActiveUsers() -> Int {
    // 5分钟内发送过信息的用户
    return users.values
        .filter { $0 > Date().addingTimeInterval(-300) }
        .count
}

struct Bladder {
    /// 日期格式：无日期，仅时间（16:09:31）
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }
    
    static let encoder = JSONEncoder()
    
    static func routes(_ app: Application) throws {
        // /chat/say
        // 客户端向服务器提交数据，客户端访问 并发送数据是，服务器执行下面的代码
        /// 登记客户端发送的 Message 类型的数据
        app.post("chat", "say") { req -> String in
            if let bodyData = req.body.data,
               var newMessage = try? bodyData.getJSONDecodable(Message.self, at: 0, length: bodyData.readableBytes) {
                newMessage.date = Date()
                queue.sync {
                    if let user = newMessage.user {
                        users[user] = Date()
                        bot(last: newMessage)
                    }
                    messages.append(newMessage)
                }
            }
            return "OK"
        }
        
        // /chat/room?\(用户名)
        /// 发送内容：活跃用户数量（单条） + 活跃用户的信息（可能多条），且每行为一个完整的数据
        app.get("chat", "room") { req -> Response in
            let context = StreamContext()
            context.currentIndex = queue.sync {
                max(messages.count - 3, 0)
            }
            
            let response = Response(body: .init(stream: { writer in
                guard let user = try? req.query.decode(String.self) else { return }
                queue.async {
                    users[user] = Date()
                }
                
                // 返回：服务器状态
                let status = ServerStatus(activeUsers: countActiveUsers())
                let data = try! encoder.encode(status) + "\r\n".data(using: .utf8)!
                writer.write(.buffer(.init(data: data)), promise: nil)
                
                // 返回：实时检查是否有新输入的信息，如果有，则发送回复
                // 用串行队列进行保护
                req.eventLoop.scheduleRepeatedTask(initialDelay: .zero, delay: .seconds(1)) { task in
                    
                    let (buffer, currentIndexValue, hasPrintConnectionMessageValue) = queue.sync {
                        (messages, context.currentIndex, context.hasPrintConnectionMessage)
                    }
                    
                    if buffer.count > currentIndexValue {
                        for message in buffer[currentIndexValue..<buffer.count] {
                            let data = try! encoder.encode(message) + "\r\n".data(using: .utf8)!
                            writer.write(.buffer(.init(data: data)), promise: nil)
                        }
                        
                        queue.sync {
                            context.currentIndex = buffer.count
                        }
                    }
                    
                    if !hasPrintConnectionMessageValue {
                        queue.sync {
                            let message = Message(id: UUID(), user: nil, message: "\(user) connected", date: Date())
                            messages.append(message)
                        }
                    }
                    queue.sync {
                        context.hasPrintConnectionMessage = true
                    }
                }
            }))
            
            response.headers.add(name: .contentType, value: "applicaiton/octet-stream")
            return response
        }
    }
    
    static let botMessage: [String] = [
        "I'm also here, in case you need to talk",
        "🍦🦕🥳",
        "Something, something, this way comes 🤫",
        "Today's lottery numbers are: 4, 8, 15, 16, 23, 42",
        "Hey hey hey",
        "I wish it was taco Tuesday today 🥺",
        "Sorry for jumping in but how do I turn on my camera in this chat?",
        "parrot"
    ]
    
    static func bot(last: Message) {
        let newUUID = UUID()
        responseUUID = newUUID
        DispatchQueue.global().asyncAfter(deadline: .now() + 5) {
            if responseUUID == newUUID {
                queue.sync {
                    let text = botMessage.randomElement()!
                    if text == "parrot" {
                        messages.append(Message(id: UUID(), user: "Bottley", message: last.message, date: Date()))
                    } else {
                        messages.append(Message(id: UUID(), user: "Bottley", message: text, date: Date()))
                    }
                }
            }
        }
    }
}
// 自行确保该类的访问的线程安全，此处通过 queue.sync {...} 串行队列来确保
final class StreamContext: @unchecked Sendable {
    var currentIndex: Int = 0
    var hasPrintConnectionMessage: Bool = false
}
/*
 
 {"activeUsers": 4}
 ...
 {"id": "...", "message": "Mr Anderson connected", "date": "..."}
 ...
 {"id": "...", "user": "Mr Anderson", "message": "Knock knock...", "date": "..."}
 */
