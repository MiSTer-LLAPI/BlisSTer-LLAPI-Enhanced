# Controller Lab クイックスタート

日本語 | 2026年12月9日

**公開版は1.1.2、開発版は1.1.3です。** 2026年12月9日に確認した公開パッケージは1.1.2です。新しいメインメニューと`INSERT CONTROLLER`画面は、まだ公開パッケージとして提供されていない1.1.3の機能です。以下では両方のメニュー位置を示します。

## 1. インストールして起動

1. [公式配布先](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)の公開パッケージを、対応するUpdate AllチャンネルまたはSDカードのルートへの完全展開でインストールします。ゲームROMとSDRAMは不要です。
2. **SNAC+LLAPI Enhanced → Utilities → Controller Lab**を開きます。
3. USBキーボードの`F12`でメニューを開き、接続方式を選びます。入力の反応を確認するときはメニューを閉じます。

## 2. 接続方式を選ぶ

![コントローラーの接続方式](../assets/connections-ja.png)

| 接続方式 | 設定と使用できる入力 |
| --- | --- |
| **USB** | 通常のUSBポートへ接続。プレイヤーの入力を`USB (MiSTer)`に設定し、必要なら`Define joystick buttons`で割り当てます。 |
| **BlisSTer** | 専用USER I/Oへ接続。ネイティブ方式を`LLAPI`、アダプターを`BlisSTer 2P`に設定。ネイティブP1/P2を使えます。 |
| **GamerPro Advanced** | 指定のレベルシフターと配線でUSER I/Oへ接続。`LLAPI`と`GPA Adv. 1P`を選び、ネイティブ入力にはP1を使用。P2はUSBにできます。 |
| **SNAC** | 対応するインターフェースをUSER I/Oへ接続。`SNAC`を選び、システムとアダプターを一致させます。クラシック方式の1ポートアダプターでは`Classic 1P`。専用4ポートN64は`Ports 1-2`／`Ports 3-4`を選択。 |

**ネイティブ接続は1つの端子を共有します。** USER I/O上でLLAPIとSNACを同時に動作させることはできません。USBはどちらとも併用できます。USB形状のUSER I/O端子は通常のUSBポートではなく、HDMI形状のコントローラー端子はHDMI映像端子ではありません。

## 3. お使いのバージョンで設定する

| 設定する項目 | 公開版1.1.2 | 開発版1.1.3 |
| --- | --- | --- |
| ネイティブ方式 | `Connections → User port` | メインメニューの`User port mode` |
| プレイヤーの入力元 | `Controllers → Edit port → Source: User port / MiSTer USB` | メインメニューの`P1 input`／`P2 input` |
| アダプターとSNAC方式 | `Connections`内。SNAC方式は`Protocol` | `LLAPI / SNAC setup`内。SNAC方式は`SNAC system` |
| 各テスト | `Analog`／`Autofire`／`Rumble` | `Analog calibration`／`Autofire tests`／`Rumble tests` |

## 4. テストする

1. **ボタン：**各方向とボタンを1つずつ押し、離すと表示が消えるかを確認します。名前が合わなくてもRAWが反応する場合は、まずボタンマッピングを確認します。
2. **スティック：**全範囲を動かし、中心に戻してからメニューを開きます。`Capture center`を実行し、`Display: Calibrated`で比較します。調整されるのはController Lab内の表示です。
3. **連射：**対象の`Raw bit`、`Generator: Hold`、5～30 Hzの対応する`Rate`を選びます。ボタンを一度離し、押し直して保持します。終了時は`Off`に戻します。
4. **振動：**`Test port 1`／`Test port 2`を使い、`Stop both tests`で要求を停止します。N64にはRumble Pakが必要です。USBではMiSTer Mainと機器の振動対応が必要で、ネイティブSNACの振動は未実装です。

## 表示を確認する

**P2がグレー：**ネイティブ構成のポート数を確認します。必要ならP2をUSBにします。**USBが反応しない：**メニューを閉じ、ボタン割り当てを確認します。

**1.1.3でINSERT CONTROLLERが表示：**正常なLLAPIレポートを待っています。ケーブルと接続を確認してください。USBは汎用の図、受動型SNACは選択したプロトコルの図を表示し、図だけでは物理的な接続有無を判定できません。

**測定値の意味：**レポート間隔は入力から画面表示までの遅延ではなく、振動の送信表示はモーターの動作確認ではありません。通常のテストにファームウェア更新は不要です。

## 詳しい説明とサポート

[日本語の完全版マニュアル](Controller-Lab-Manual-ja.pdf)には、全メニュー、SNACの対応範囲、ボタンマッピング、実験段階のファームウェア機能を掲載しています。[サポートへの連絡](https://ultimatemister.com/contact-us/)には、バージョン、接続方式、コントローラーとアダプター、設定、画面全体の写真を添えてください。

2026年12月9日、最新の1.1.3開発版に合わせて更新。確認済みの公開パッケージは引き続き1.1.2です。MiSTer画面の項目を見つけやすいよう、メニュー名は英語のまま記載しています。図はプレビューまたはシミュレーションであることを明記しています。互換性は、実際に使用するコントローラー、アダプター、ケーブル、ファームウェアの組み合わせによって異なります。
