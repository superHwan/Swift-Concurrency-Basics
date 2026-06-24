import Vapor

func routes(_ app: Application) throws {

    app.get("hello") { req async -> String in
        "Hello, world!"
    }
    
    app.get("hello", "swift") { req -> String in
        "Hello Swift!"
    }
    
    try Stocked.routes(app)
    try SuperStorage.routes(app)
    try Bladder.routes(app)
    try Gallery.routes(app)
}
