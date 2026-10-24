//
//  ContentView.swift
//  MiniChat
//

import FirebaseAuth
import FirebaseDatabase
import SwiftUI

struct ContentView: View {
    @State private var messages: [Message] = []
    @State private var draft = ""
    @State private var status = ""
    @State private var uid: String?

    // データベースの「messages」の場所。この下に 1 件ずつメッセージが入る
    private let messagesRef = Database.database().reference().child("messages")

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(messages) { message in
                            bubble(for: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) {
                    // 新しいメッセージが来たら一番下へ
                    if let last = messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }
            .navigationTitle("ミニチャット")
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 4) {
                    HStack {
                        TextField("メッセージ", text: $draft)
                            .textFieldStyle(.roundedBorder)
                        Button("送信") {
                            send()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(draft.isEmpty || uid == nil)
                    }
                    Text(status)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .background(.bar)
            }
        }
        .task {
            await signIn()
            listen()
        }
    }

    /// 自分のメッセージは右、ほかの人のは左
    private func bubble(for message: Message) -> some View {
        let isMine = message.uid == uid
        return HStack {
            if isMine { Spacer(minLength: 60) }
            Text(message.text)
                .padding(10)
                .background(isMine ? .blue : .gray.opacity(0.2))
                .foregroundStyle(isMine ? .white : .primary)
                .clipShape(.rect(cornerRadius: 12))
            if !isMine { Spacer(minLength: 60) }
        }
    }

    /// ルールで「ログインした人だけ」にするために、まず匿名ログイン
    private func signIn() async {
        do {
            let result = try await Auth.auth().signInAnonymously()
            uid = result.user.uid
            status = "ログインしました"
        } catch {
            status = "ログインできませんでした: \(error.localizedDescription)"
        }
    }

    /// 1 件送る。childByAutoId で時刻順に並ぶキーが付き、sentAt はサーバーの時刻になる
    private func send() {
        guard let uid else { return }
        messagesRef.childByAutoId().setValue([
            "text": draft,
            "uid": uid,
            "sentAt": ServerValue.timestamp()
        ])
        draft = ""
    }

    /// 「子が追加された」と「子が消えた」を見張る。自分が送ったものも、ほかの端末が送ったものも、同じ道で届く
    private func listen() {
        let query = messagesRef.queryLimited(toLast: 50)
        query.observe(.childAdded) { snapshot in
            if let message = Message(id: snapshot.key, value: snapshot.value) {
                messages.append(message)
            }
        }
        // 「子が消えた」は別のイベント。見張らないと、コンソールで消しても画面に残る
        query.observe(.childRemoved) { snapshot in
            messages.removeAll { $0.id == snapshot.key }
        }
    }
}

#Preview {
    ContentView()
}
