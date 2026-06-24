[![Swift 6.0+](https://img.shields.io/badge/Swift-6.0+-green.svg)](https://swift.org) [![iOS18.5+](https://img.shields.io/badge/iOS-18.5+-green)](https://developer.apple.com) [![Vapor 4](https://img.shields.io/badge/Vapor-4-blue)](https://github.com/vapor/vapor)

# Description
LittleJohn project demonstrates the `async/await` syntax and coordination logic for asynchronous execution.
SuperStorage project covers defining and invoking async functions, plus iteration over asynchronous sequences.
Blabber project explores building custom asynchronous sequences with `AsyncStream`, and bridging legacy asynchronous callback patterns to `async/await` via `CheckedContinuation`.
EmojiArt project implements two caching layers: an in-memory cache protected by a thread-safe Actor to avoid concurrent state mutation, and an on-disk cache leveraging a Global Actor for persistent image storage.
Sky project utilizes `TaskGroup` to execute multiple scan operations concurrently in parallel.
SkyNet project introduces Distributed Actors via networking APIs, enabling the application to run simultaneously across separate devices/machines.

# Running the VprServer
You need to run the VprServer in the background at all times while working throught Bladder, SuperStorage, EmojiArt, LittleJohn, to fetch JSON data, download images and more.
* **Step 1**: Open the VaporServer folder manually, then double-click Package.swift.
    Xcode will launch the project and automatically download all Swift Package Manager dependencies.
* **Step 2**: Select the target My Mac, then click the Run button to build and launch the server.
    The Xcode console will appear at the bottom of the window, showing the following log when startup succeeds:
    ```plainText
    [ INFO ] Server starting on http://127.0.0.1:8080
For further reference, see the official Vapor documentation: https://docs.vapor.codes/getting-started/hello-world/

# Note
Bladder - Location Simulation: When sending location data, you need to enable the `Simulate Location` option. If operating within the Chinese Mainland, set the simulated location to Hong Kong, China.