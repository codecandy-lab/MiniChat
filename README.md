# MiniChat

CodeCandyTutor 実践「Firebase」コース（5 Realtime Database）の最小アプリ。
Realtime Database で、送ったメッセージがほかの端末にもすぐ出るチャット。

## 動かすには
1. Firebase コンソールで iOS アプリを登録する（Bundle ID: `com.ticklecode.MiniChat`）
2. ダウンロードした `GoogleService-Info.plist` を `MiniChat/` フォルダに入れる（Xcode にドラッグ）
3. Xcode で ▶ 実行

plist が無いと起動時に止まります（`FirebaseApp.configure()`）。

このリポジトリに入っている `GoogleService-Info.plist` は、教材の撮影用の Firebase プロジェクトのものです。
自分のアプリを作るときは、自分の Firebase プロジェクトで登録してダウンロードした plist に差し替えてください。
教材で見せるコードは `MiniChat/ContentView.swift` の 1 ファイルです。
