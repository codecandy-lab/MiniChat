//
//  MiniChatApp.swift
//  MiniChat
//
//  Firebase の部品コース「Realtime Database」の最小アプリ。
//  送ったメッセージが、ほかの端末にもすぐ出る。
//

import FirebaseCore
import SwiftUI

@main
struct MiniChatApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
