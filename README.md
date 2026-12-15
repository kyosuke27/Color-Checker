# Palette Box

色を作り、メモとタグを付けて保存する iPhone・iPad 向けアプリです。

## はじめて開くとき

Xcode 26.2 以上を使います。初回は広告ライブラリ（Google Mobile Ads）の取得にネットワーク接続が必要です。

1. 設定ファイルの見本をコピーします。すでにファイルがある場合は、上書きしないでください（`-n` は上書きしない指定です）。

   ```sh
   cp -n Config.example.xcconfig Color-Checker/Config-debug.xcconfig
   cp -n Config.example.xcconfig Color-Checker/Config-prod.xcconfig
   ```

   見本の値はテスト用の広告IDです。公開する版を作る前に、`Config-prod.xcconfig` を本番のIDに置き換えてください。
2. `Color-Checker.xcodeproj` を Xcode で開きます。

## テストを実行する

Xcode のメニューで **Product → Test**（⌘U）を選びます。

ターミナルで実行する場合は、`端末名` をお使いの Mac にあるシミュレーター名に置き換えます。

```sh
xcodebuild -project Color-Checker.xcodeproj -scheme Color-Checker \
  -destination 'platform=iOS Simulator,name=端末名' test
```

端末名は `xcrun simctl list devices available` で調べられます。テストの実行には iOS 26.2 以上のシミュレーターが必要です（アプリ自体は iOS 16.6 以上で動きます）。
