//
//  Message.swift
//  MiniChat
//

import Foundation

/// チャットの 1 件。Realtime Database では JSON のかたまりとして入る
struct Message: Identifiable {
    let id: String          // Realtime Database が付けたキー（時刻順に並ぶ）
    let text: String        // 本文
    let uid: String         // 送った人のユーザー ID
    let sentAt: Date        // サーバーの時刻

    /// Realtime Database の JSON（[String: Any]）から作る。足りないものがあれば nil
    init?(id: String, value: Any?) {
        guard let dict = value as? [String: Any],
              let text = dict["text"] as? String,
              let uid = dict["uid"] as? String,
              let millis = dict["sentAt"] as? Double else { return nil }
        self.id = id
        self.text = text
        self.uid = uid
        self.sentAt = Date(timeIntervalSince1970: millis / 1000)
    }
}
