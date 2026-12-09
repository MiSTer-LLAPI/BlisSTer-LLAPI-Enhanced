# Controller Lab 操作マニュアル

日本語 | 2026年12月9日

USB、LLAPI、SNACから接続方式を選び、ボタンやスティックの動作とテスト結果の見方を確認します。まず接続方式を設定してから、必要なテストを順に実行してください。

**1.1.3の開発版に合わせて更新したガイドです。** 2026年12月9日に確認した公開ダウンロードは、引き続き**1.1.2**です。このガイドで紹介するメインメニューの入力元選択、`INSERT CONTROLLER`画面、改訂されたN64の図は1.1.3の機能であり、1.1.3は所定の検証を通過した公開パッケージとしてはまだ提供されていません。1.1.2をお使いの場合は、以下のメニュー名の対応表をご覧ください。

## 1.1.3で変わる点

- **メインメニューで入力元を選択：** `User port mode`、`P1 input`、`P2 input`により、USB、LLAPI、SNACの選択が分かりやすくなります。
- **選択した入力元を画面で確認：** ヘッダーには各プレイヤーの入力元と、該当する場合はネイティブ接続のアダプターが表示されます。
- **LLAPIコントローラーの入力待ちを表示：** 有効なLLAPI入力で正常なレポートを受信していない間は、図の代わりに`INSERT CONTROLLER`が表示されます。
- **N64の図を改訂：** 中央のグリップを長く、左右のグリップを短くし、スティックのガイドを八角形にしたことで、コントローラーの形状が分かりやすくなります。ボタンと軸のテストの意味は変わりません。

最新の改訂ではN64の図を調整しています。サターンの図と、USB、LLAPI、SNACのテスト動作に変更はありません。

## 1. Controller Labをインストールして起動する

Controller Labは、画面上に2つのコントローラー入力枠を備えた、実験段階の独立したMiSTerコアです。ゲームROMやSDRAMは必要ありません。

1. [公式配布先](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)から、所定の検証を通過した最新のController Labパッケージをインストールします。現在確認できている公開パッケージは[1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)です。対応するUpdate Allチャンネルをすでに使用している場合は、そのチャンネルを更新してください。手動でインストールする場合は、フォルダー構成を維持したまま、[1.1.2のSDルート展開用パッケージ](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip)全体をMiSTerのSDカードのルートに展開します。
2. **SNAC+LLAPI Enhanced → Utilities → Controller Lab**を開きます。
3. 通常のUSBキーボードを接続しておきます。`F12`を押すとMiSTerのメニューが開きます。
4. 以下の手順から接続方式を選びます。ボタンやスティックの反応を確認するときは、メニューを閉じてください。

コアのファイルは`_SNAC+LLAPI Enhanced/_Utilities/`にインストールされます。Controller Labをインストールしたり起動したりしても、アダプターのファームウェアは更新されません。

## 現在提供されている1.1.2パッケージをお使いの場合

公開中の1.1.2パッケージでは、以下の旧メニュー名が使われています。入力元の選択は`Connections`と`Controllers`の中にあります。新しいメインメニューの選択項目と`INSERT CONTROLLER`画面には、1.1.3が必要です。

| インストール済みの1.1.2のメニュー | この1.1.3ガイドでの表記 |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | メインメニューの`User port mode` |
| `Controllers → Edit port → Source: User port / MiSTer USB` | メインメニューの`P1 input`／`P2 input`で、`LLAPI`または`SNAC`と`USB (MiSTer)`を選択 |
| `Connections → Protocol` | `SNAC system` |
| `Controllers` | `Controller settings` |
| `Guide` | `Diagram` |
| `Driver` | `LLAPI driver` |
| `Version` | `Driver version` |
| `Polling` | `Polling mode` |
| `ACK` | `ACK mode` |
| `Autofire` | `Autofire tests` |
| `Analog` | `Analog calibration` |
| `Rumble` | `Rumble tests` |
| `Options` | `General options` |
| `Firmware` | `BlisSTer firmware` |

## 2. コントローラーの接続方式を選ぶ

メニューの最初のグループはUSB / LLAPI / SNACです。User port modeでネイティブ接続の方式を選び、P1 inputとP2 inputで画面上の各入力枠の入力元を選びます。USBは、どちらのプレイヤーでも個別に選択できます。

**ネイティブ接続は1つの端子を共有します。** USER I/O上でLLAPIとSNACを同時に動作させることはできません。USBはどちらとも併用できます。USB形状のUSER I/O端子は通常のUSBポートではなく、HDMI形状のコントローラー端子はHDMI映像端子ではありません。

![コントローラーの接続方式](../assets/connections-ja.png)

## USBコントローラーまたはUSBアダプター

1. USBコントローラーまたはアダプターを、MiSTerの通常のUSBポートまたはUSBハブに接続します。
2. `P1 input`または`P2 input`を`USB (MiSTer)`に設定します。
3. 必要に応じて、MiSTerの`Define joystick buttons`で論理ボタンの割り当てを設定します。
4. メニューを閉じ、各ボタンを押します。

USBでは常に汎用ゲームパッドの図が表示されます。Controller Labが受け取るのはMiSTerで割り当て済みの入力値なので、USB機器のモデルを識別したり、操作されていないUSBコントローラーが接続中かどうかを確認したりすることはできません。メニューを開いている間は、USB入力の観測が一時停止します。

## BlisSTerを使ったLLAPI接続

1. BlisSTerのハードウェアガイドに従い、MiSTerの専用USER I/O端子にBlisSTerを接続します。コントローラーには、対応するBlisSTer用コントローラーケーブルを使用してください。
2. `User port mode: LLAPI`に設定し、使用する`P1 input`および／または`P2 input`を`LLAPI`にします。
3. `LLAPI / SNAC setup`を開き、`LLAPI adapter: BlisSTer 2P`を選びます。
4. まずは`Diagram: Auto`とEnhanced 1.2の初期設定で試します。メニューを閉じ、検出されたコントローラーの種別と入力の反応を確認してください。

BlisSTerでは2つのネイティブLLAPI入力を使用できます。一方をLLAPI、もう一方をUSBにすることもできます。

## GamerPro Advancedを使ったLLAPI接続

1. 指定された[LLAPIレベルシフター](https://ultimatemister.com/product/gamerpro-level-shifter/)と対応する配線を使い、GPAとMiSTerの専用USER I/O端子を接続します。
2. `User port mode: LLAPI`および`P1 input: LLAPI`に設定します。
3. `LLAPI / SNAC setup`で、`LLAPI adapter: GPA Adv. 1P`を選びます。
4. ネイティブ接続のコントローラーにはP1を使用します。USBコントローラーも使う場合は、`P2 input: USB (MiSTer)`に設定します。

この構成でGPAが使用するネイティブLLAPIポートは1つです。P2をネイティブ入力にしている場合、そのポートは使用できないためグレー表示になります。この接続でEnhancedモードを使うと、ACKはExtended ACKになります。GPAを通常のUSBモードでテストするときは、上のUSBの手順に従ってください。

## ネイティブSNAC接続

1. アダプターの配線ガイドに従い、対応するSNACインターフェースとコントローラーアダプターをUSER I/Oに接続します。
2. `User port mode: SNAC`に設定し、使用するプレイヤーの入力を`SNAC`にします。
3. `LLAPI / SNAC setup`を開き、対応する`SNAC system`と`Adapter`を選びます。
4. クラシック方式の1ポートアダプターでは、`Classic 1P`を選びます。N64専用の4ポート配線では、使用する`N64 bank`として`Ports 1-2`または`Ports 3-4`を選びます。
5. メニューを閉じ、各操作をテストします。

読み取り方式の選択肢には、NES／ファミコン、SNES、メガドライブの3／6ボタン、マスターシステム、PCエンジンの2／6ボタン、サターンのデジタル／3D、Atari 2600／7800、PlayStation、Nintendo 64があります。配線とポート数の制限は[プロトコルとアダプターの対応表](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md)で確認してください。プロファイルを選択できることは、すべての実物のアダプターで動作が確認済みであることを意味しません。

ネイティブSNACは実験段階です。このバージョンでは、ネイティブSNACの振動、メモリーカード／Pak操作、光線銃の位置テスト、マルチタップ操作、8信号のSNAC8モードには対応していません。GameCubeやDreamcastを含め、対応表にないプロトコルは、このコアのSNAC選択肢にはありません。

## 3. 必要な設定を見つける

| メニュー | 設定できる内容 |
| --- | --- |
| `LLAPI / SNAC setup` | アダプターの種類、SNACシステム、配線、N64のポートグループ。 |
| `Controller settings` | `Edit port`で編集対象を選び、ポートの有効化、図の選択、LLAPIドライバーやボタン割り当てを設定します。 |
| `Autofire tests` | ボタンの生の入力ビット、生成モード、テスト周波数を選びます。 |
| `Analog calibration` | スティックの中心を取得し、表示上のデッドゾーン、反転、スティックの順序を調整します。 |
| `Rumble tests` | 短い振動テストを要求するか、両方のテストを停止します。 |
| `General options` | 入力の有効化、メニュー表示中のネイティブ入力の動作、LLAPIテストの同期、統計のリセット。 |
| `BlisSTer firmware` | 補助プログラムのファームウェアパッケージを確認し、別途確認操作が必要な更新手順に進みます。 |

`Edit port`は、どちらのプレイヤーの詳細設定を編集するかを切り替える項目です。USB、LLAPI、SNACの選択には、メインメニューの`P1 input`と`P2 input`を使います。

![USB、LLAPI、SNACの入力元設定を表示したController Lab 1.1.3のメニュー](../assets/menu.png)

1.1.3のメニュー定義とシミュレーションによるコントローラーデータから生成したメニュー例です。実機を撮影した画像ではありません。

## 4. コントローラー画面の見方

各パネルには、選択した入力元、コントローラーの図、ボタンの反応、アナログ値、テスト結果が表示されます。選択したマッピングで割り当てが確認されている操作部は、押すと点灯します。物理ボタンの名前が不明な場合でも、RAW表示で入力ビットを確認できます。

- **LLAPI:** Autoでは、アダプターが報告したコントローラーの種別に従って図を表示します。ケーブルの説明は対応する種別を示すものであり、受動ケーブル自体が識別情報を送っているわけではありません。
- **USB:** 図はMiSTerの論理ゲームパッド入力を表します。
- **SNAC:** 図は選択したプロトコルに従います。図が表示されているだけでは、受動型のコントローラーが接続されているとは確認できません。
- **P2のグレー表示:** 選択したネイティブ構成では、使用できるポートが1つだけです。`P2 input: USB (MiSTer)`を選ぶと、その論理USB入力枠を使用できます。

**時間の数値は入力レポートの状態を示します。** LLAPIの間隔や経過時間は、アダプターとの通信に関する値です。USBの間隔は、MiSTerの論理入力値で観測された変化の間隔です。ボタン操作から画面表示までの遅延や、USBのポーリングレートを測定した値ではありません。

![改訂されたN64の図と、両プレイヤーの正常なLLAPIレポートを表示したController Lab 1.1.3のシミュレーション画面。](../assets/dashboard.png)

最新の1.1.3開発版をテストデータで動かしたRTLシミュレーションです。両方のLLAPI入力枠が正常なレポートを受信し、改訂されたN64の図を表示しています。これはプレビューであり、MiSTer実機でのテストではありません。

## INSERT CONTROLLERの意味

1.1.3では、有効なLLAPI入力枠で正常なコントローラーレポートを受信していない場合、前のコントローラーの図が消え、`INSERT CONTROLLER`と表示されます。正常なレポートを再び受信すると、検出したコントローラーの図が戻ります。

これは、コアが正常なLLAPIレポートを待っている状態を示します。ケーブルの接触不良、通信の中断、コントローラーの取り外しなどで、この状態になることがあります。意図的な無効化、切り替え中、テストの一時停止、使用できないポートについては、それぞれ別の状態が表示されます。USBや受動型SNACでは、この表示によって物理的な接続を検出することはありません。

![前の図を消去し、コントローラーレポートを待っているLLAPIのプレイヤー1](../assets/unplug.png)

1.1.3の待機状態を示すシミュレーションです。P1が正常なLLAPIレポートを待つ間、前のコントローラーの図は表示されません。

## 改訂されたN64の図の見方

N64の図は、本体の幅を狭く、中央のグリップを長く、左右のグリップを短くしました。スティックには八角形のガイドと小さなグレーのキャップを描いています。小さな`Z`表示は、背面のトリガーを表します。

図には従来どおり14種類の標準ボタン機能と、既存の`ST-X`／`ST-Y`軸が含まれます。形状の比率を変更しても、ボタンの割り当て、キャリブレーション、互換性は変わりません。サターンの図に変更はありません。

![改訂されたN64コントローラーと、変更のないSaturn Digitalコントローラーを並べた、ソースに基づく図のプレビュー。](../assets/n64.png)

1.1.3のソースから生成した図のプレビューです。左が改訂後のN64、右が変更のないSaturn Digitalです。写真やMiSTer実機の画面キャプチャーではありません。

## 5. ボタン、スティック、連射、振動をテストする

## ボタンと方向入力

方向キーと各ボタンを1つずつ押し、その後で同時押しを試します。対応する表示が点灯し、離すと消えることを確認してください。ボタンを押すとRAWビットが変化するのに名前が合わない場合は、コントローラーの故障と判断する前にマッピングを確認します。

LLAPIでは、`Diagram`、`Button map`、`LLAPI driver`はそれぞれ独立した設定です。図が正しくても、ファームウェア用のボタン割り当てが正しいとは限りません。3.xまたは4.xのマッピングは、アダプターに適合することが分かっている場合にだけ選んでください。`Unknown`では、不確かな割り当てについて生の入力表示を維持します。マッピングを変更しても、ファームウェアは書き換えられません。

## アナログスティックとキャリブレーション

1. 各スティックを可動範囲全体でゆっくり動かし、その後で中心に戻します。生の値と変化範囲を確認してください。
2. 特にUSBでは、**メニューを開く前に**スティックを中心に戻しておきます。
3. `Analog calibration`を開き、対象のプレイヤーに対して`Capture center`を実行します。
4. `Display: Calibrated`を選びます。`Deadzone`は小さい値から試してください。選択できる値は0、2、4、8、16です。
5. 必要な場合だけ、`Invert X`、`Invert Y`、`Swap sticks`を使います。メニューを閉じ、結果を比較してください。

USBでは、メニューを開く直前に観測したスティックの値を取得します。キャリブレーションで変わるのは、Controller Lab内に表示されるスティックのX/Y値です。アダプターや他のコアを調整するものではありません。生の値は引き続き確認できます。

## 連射（Autofire）

1. RAWの反応を見て、テストするボタンのビットを確認します。
2. `Autofire tests`で該当する`Raw bit`を選び、`Generator: Hold`に設定します。
3. `Rate`を5、10、15、20、30 Hzから選びます。
4. ボタンを一度離し、改めて押し続けます。生の入力、生成された出力、パルスカウンターを比較してください。
5. 終了したら、ジェネレーターを`Off`にします。

テストの有効化、設定変更、再接続の後には、一度ボタンを離してから押し直す必要があります。これは画面で確認するためのテスト信号です。コントローラーに連射設定を書き込んだり、他のコアで連射を有効にしたりするものではありません。

## 振動（Rumble）

`Rumble tests`を開き、`Test port 1`または`Test port 2`を実行します。コアからのテスト要求を停止するには、`Stop both tests`を使います。手動テストでは、ホスト側で約250 msの短いテスト時間を設けています。

- **LLAPI:** 自動テストの`LLAPI auto PSX-N64`は初期状態で有効です。対応する識別情報を安定して受信した後、短いテストを1回要求します。N64にはRumble Pakが必要です。
- **USB:** `USB motors: Both`、`Large`、`Small`から選びます。MiSTer Main、その振動設定、接続機器のすべてが要求に対応している必要があります。
- **SNAC:** このバージョンにはネイティブ振動機能は実装されていません。

要求中または送信済みの表示は、実際にモーターが動いたことを確認するものではありません。`Duration byte`と`Level byte`はファームウェアに渡すパラメーター値であり、校正済みの物理単位ではありません。

## 6. LLAPIの詳細設定

最初の確認では、初期設定の**Enhanced 1.2 / Immediate / Extended ACK / Auto**を使用してください。動作を比較するときは、設定を1つずつ変更します。

- `Legacy + Josh`は、従来のLLAPI通信方式とJoshの振動処理を維持します。
- `Enhanced 1.2`は従来のEnhancedドライバーを維持したもので、`Enhanced 1.3 EXP`は別の実験的な通信方式です。
- ドライバーの選択とアダプターのファームウェアは独立しています。Legacyがファームウェア3.xを意味するわけでも、Enhancedがファームウェア4.xを意味するわけでもありません。
- `LLAPI sync`は、テストの同期元を選びます。映像出力を50 Hzに変更したり、15 kHzのCRTモードを作ったりするものではありません。
- `User port OSD`は、メニューを開いている間にネイティブ入力のテストを継続するか、一時停止するかを設定します。USBの観測は、これとは別にメニュー表示中に一時停止します。

設定を確認した後で新しく測定を始めるには、`Clear statistics`を使います。プロファイル一覧と図は、利用できるテスト用の参照情報です。実機で動作が確認済みのコントローラー一覧ではありません。

## 7. BlisSTerファームウェア：パッケージの確認

通常のコントローラーテストでは、ファームウェアの項目を開く必要はありません。任意で導入するファームウェア補助プログラムは**BlisSTer専用**で、GPAのファームウェア書き込みは含まれません。

完全なパッケージをインストールすると、補助プログラムのインストーラーが**Scripts → llapi_tool_firmware_install**に配置されます。補助プログラムは`CHECK-ONLY`モードで起動します。コアの起動、ファームウェアモードへの切り替え、`Check package`の実行だけでは、アダプターのファームウェアは書き換えられません。

ドキュメントで説明されているパッケージには、ファームウェアイメージ`3.0.034.1`が含まれます。この番号から、お使いのアダプターにすでに入っているバージョンを判定することはできません。実際の書き込みは、明示的に有効化した補助プログラムとRESETの確認操作を必要とする、別の実験的な手順です。実機での書き込みの検証はまだ完了していません。更新を検討する前に、[ファームウェア補助プログラムの詳細ガイド](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md)を確認してください。

## トラブルシューティング

| 症状 | 確認する内容 |
| --- | --- |
| ボタンを押しても反応しない | P1/P2 input、アダプター設定、ケーブルを確認します。USBの場合は、MiSTerのボタン割り当てを確認し、メニューを閉じてください。 |
| P2がグレー表示になる | 使用できるネイティブポート数を確認します。GPAとクラシック1P構成ではP1を使います。必要に応じてP2にUSBを選んでください。 |
| 図は正しいがボタン名が違う | LLAPIのボタンマッピングを確認します。RAWの反応で、どの入力が届いているかを特定してください。 |
| INSERT CONTROLLERが消えない | コントローラーの差し込み、正しいケーブル、アダプターモード、USER I/O接続を確認します。この表示は、正常なLLAPIレポートを受信していないことを示します。 |
| コントローラーを外してもSNACの図が残る | 図は選択したプロトコルを表します。受動型SNACでは、コントローラーの接続有無を確実に判定できません。 |
| メニュー内でUSBスティックが反応しない | メニューを閉じます。中心を取得するときは、スティックを中心に戻してからメニューを開き直してください。 |
| 連射テストが始まらない | 反応している生の入力ビットを選び、Holdを有効にしてから、ボタンを一度離して押し直します。 |
| 振動要求は出ているのに振動しない | 機器の対応状況、アクセサリー、電源、USBの振動設定などを接続方式に応じて確認します。要求はモーターからの応答ではありません。ネイティブSNACの振動機能は使用できません。 |
| メニューが違って見える | 画面に表示されたController Labのバージョンを確認します。このガイドは1.1.3を説明しています。 |

## ダウンロードと参照ガイド

- [Controller Labの公式配布先とリリース情報](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Controller Lab 1.1.3の完全な参照ドキュメント](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [アダプターとネイティブ接続のプレイヤー数の制限](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [コントローラー、ケーブル、プロファイルの対応範囲](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [SNACのチュートリアルとサポート](https://ultimatemister.com/tutorials/snac/)
- [DaemonBiteのUSB設定ガイド](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [最新の1.1.3リビジョンノートとN64の変更点](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [公開版1.1.2のリリースノートとインストールパッケージ](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## テストについてサポートが必要な場合

[Ultimate MiSTerサポートにお問い合わせください](https://ultimatemister.com/contact-us/)。Controller Labのバージョン、接続方式、アダプターとコントローラーのモデル、ケーブル、選択したP1/P2 input、および画面全体の写真を添えてください。LLAPIのマッピングに関する問題では、選択したドライバー、ID table、ボタンマッピングもお知らせください。どの操作をして、何が表示されたかを具体的に説明してください。

---

2026年12月9日、最新の1.1.3開発版に合わせて更新。確認済みの公開パッケージは引き続き1.1.2です。MiSTer画面の項目を見つけやすいよう、メニュー名は英語のまま記載しています。図はプレビューまたはシミュレーションであることを明記しています。互換性は、実際に使用するコントローラー、アダプター、ケーブル、ファームウェアの組み合わせによって異なります。
