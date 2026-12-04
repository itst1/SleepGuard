# SleepGuard

**MacBook を閉じてもスリープしない**ようにする、無料のメニューバーアプリです。

[English](README.md)

<img src="docs/screenshot-ja.png" width="360" alt="SleepGuard のメニュー">

Caffeine や KeepingYouAwake などの「スリープ防止アプリ」の多くは、蓋が開いている間しか効きません。
SleepGuard は macOS の `pmset disablesleep` を切り替えるので、**外部ディスプレイ・キーボード・充電器なしでも、閉じたまま動き続けます。**

## できること

- メニューバーから時間を選ぶだけ：**30分 / 1時間 / 2時間 / 4時間 / 8時間 / 無期限**
- 時間が来たら自動で元に戻る（「元に戻す」でいつでも解除）
- 有効中はアイコンが ☕ になり、残り時間を表示
- バッテリー残量を表示し、充電器なしのときは警告
- ログイン時に自動起動
- Apple シリコン / Intel 両対応、macOS 13 Ventura 以降
- 日本語 / 英語 表示

## インストール

1. [最新リリース](https://github.com/itst1/SleepGuard/releases/latest) から `SleepGuard.zip` をダウンロードして解凍
2. `SleepGuard.app` を「アプリケーション」フォルダへ移動
3. Apple の公証を受けていないため、初回は開けません。次のどちらかをしてください
   - **システム設定 → プライバシーとセキュリティ** で「このまま開く」を押す
   - ターミナルで 1 回だけ実行：
     ```bash
     xattr -dr com.apple.quarantine /Applications/SleepGuard.app
     ```

スリープ設定の変更には管理者権限が必要なため、切り替えのたびにパスワードを聞かれます。

## ソースからビルド

Xcode コマンドラインツール（`xcode-select --install`）が必要です。

```bash
git clone https://github.com/itst1/SleepGuard.git
cd SleepGuard
./build.sh            # ~/Applications/SleepGuard.app ができます
```

## 仕組み

| 操作 | 管理者権限で実行するコマンド |
|---|---|
| 開始 | `pmset -a disablesleep 1` のあと、指定時間後に `pmset -a disablesleep 0` を実行するタイマーをバックグラウンドで起動 |
| 元に戻す | タイマーを止めて `pmset -a disablesleep 0` |

補助スクリプトは [`sleepguard.sh`](sleepguard.sh)、アプリ本体は [`main.swift`](main.swift) の 1 ファイルだけです。

## 注意

- 閉じたまま動かすと熱がこもります。カバンなどに入れないでください
- 時間指定中に再起動するとタイマーが消えます。「元に戻す」を選ぶか `sudo pmset -a disablesleep 0` を実行してください

## ライセンス

[MIT](LICENSE)
