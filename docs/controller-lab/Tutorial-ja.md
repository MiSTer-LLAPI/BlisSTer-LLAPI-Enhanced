# Controller Lab — チュートリアルとサポート

チュートリアルの言語: [English](Tutorial-en.md) · [Português](Tutorial-pt.md) · [Español](Tutorial-es.md) · [Français](Tutorial-fr.md) · [Deutsch](Tutorial-de.md) · [Italiano](Tutorial-it.md) · **日本語**

**MISTER FPGA · CONTROLLER LAB**

## コントローラーを接続して、すべての入力を確認。

USB、LLAPI、SNACから接続方式を選び、ボタンやスティックの動作とテスト結果の見方を確認します。まず接続方式を設定してから、必要なテストを順に実行してください。

[クイックスタート](#1-controller-labをインストールして起動する) · [接続方式を選ぶ](#2-コントローラーの接続方式を選ぶ) · [テストを実行](#5-ボタンスティック連射振動をテストする) · [トラブルシューティング](#トラブルシューティング)

<strong>1.1.3の開発版に合わせて更新したガイドです。</strong> 2026年12月9日に確認した公開ダウンロードは、引き続き<strong>1.1.2</strong>です。このガイドで紹介するメインメニューの入力元選択、<code>INSERT CONTROLLER</code>画面、改訂されたN64の図は1.1.3の機能であり、1.1.3は所定の検証を通過した公開パッケージとしてはまだ提供されていません。1.1.2をお使いの場合は、以下のメニュー名の対応表をご覧ください。

## 1.1.3で変わる点

<ul><li><strong>メインメニューで入力元を選択：</strong> <code>User port mode</code>、<code>P1 input</code>、<code>P2 input</code>により、USB、LLAPI、SNACの選択が分かりやすくなります。</li><li><strong>選択した入力元を画面で確認：</strong> ヘッダーには各プレイヤーの入力元と、該当する場合はネイティブ接続のアダプターが表示されます。</li><li><strong>LLAPIコントローラーの入力待ちを表示：</strong> 有効なLLAPI入力で正常なレポートを受信していない間は、図の代わりに<code>INSERT CONTROLLER</code>が表示されます。</li><li><strong>N64の図を改訂：</strong> 中央のグリップを長く、左右のグリップを短くし、スティックのガイドを八角形にしたことで、コントローラーの形状が分かりやすくなります。ボタンと軸のテストの意味は変わりません。</li></ul><p>最新の改訂ではN64の図を調整しています。サターンの図と、USB、LLAPI、SNACのテスト動作に変更はありません。</p>

### 現在提供されている1.1.2パッケージをお使いの場合

<p>公開中の1.1.2パッケージでは、以下の旧メニュー名が使われています。入力元の選択は<code>Connections</code>と<code>Controllers</code>の中にあります。新しいメインメニューの選択項目と<code>INSERT CONTROLLER</code>画面には、1.1.3が必要です。</p><div class="cl-table-wrap"><table><thead><tr><th>インストール済みの1.1.2のメニュー</th><th>この1.1.3ガイドでの表記</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td>メインメニューの<code>User port mode</code></td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td>メインメニューの<code>P1 input</code>／<code>P2 input</code>で、<code>LLAPI</code>または<code>SNAC</code>と<code>USB (MiSTer)</code>を選択</td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Controller Labをインストールして起動する

<p>Controller Labは、画面上に2つのコントローラー入力枠を備えた、実験段階の独立したMiSTerコアです。ゲームROMやSDRAMは必要ありません。</p><ol><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">公式配布先</a>から、所定の検証を通過した最新のController Labパッケージをインストールします。現在確認できている公開パッケージは<a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>です。対応するUpdate Allチャンネルをすでに使用している場合は、そのチャンネルを更新してください。手動でインストールする場合は、フォルダー構成を維持したまま、<a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">1.1.2のSDルート展開用パッケージ</a>全体をMiSTerのSDカードのルートに展開します。</li><li><strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>を開きます。</li><li>通常のUSBキーボードを接続しておきます。<kbd>F12</kbd>を押すとMiSTerのメニューが開きます。</li><li>以下の手順から接続方式を選びます。ボタンやスティックの反応を確認するときは、メニューを閉じてください。</li></ol><p>コアのファイルは<code>_SNAC+LLAPI Enhanced/_Utilities/</code>にインストールされます。Controller Labをインストールしたり起動したりしても、アダプターのファームウェアは更新されません。</p>

## 2. コントローラーの接続方式を選ぶ

メニューの最初のグループはUSB / LLAPI / SNACです。User port modeでネイティブ接続の方式を選び、P1 inputとP2 inputで画面上の各入力枠の入力元を選びます。USBは、どちらのプレイヤーでも個別に選択できます。

![接続経路の概要。USBはMiSTerのUSB端子へ、LLAPIはBlisSTerまたはGPA Advanced経由で、SNACは対応アダプター経由でUSER I/O端子へ接続します。](assets/connections-ja.png)

*接続経路を示す図であり、電気的なピン配置図ではありません。LLAPIとSNACは同じUSER I/O端子を切り替えて使用します。USB入力はプレイヤーごとに独立して選択できます。*

### USBコントローラーまたはUSBアダプター

<ol><li>USBコントローラーまたはアダプターを、MiSTerの通常のUSBポートまたはUSBハブに接続します。</li><li><code>P1 input</code>または<code>P2 input</code>を<code>USB (MiSTer)</code>に設定します。</li><li>必要に応じて、MiSTerの<code>Define joystick buttons</code>で論理ボタンの割り当てを設定します。</li><li>メニューを閉じ、各ボタンを押します。</li></ol><p>USBでは常に汎用ゲームパッドの図が表示されます。Controller Labが受け取るのはMiSTerで割り当て済みの入力値なので、USB機器のモデルを識別したり、操作されていないUSBコントローラーが接続中かどうかを確認したりすることはできません。メニューを開いている間は、USB入力の観測が一時停止します。</p>

### BlisSTerを使ったLLAPI接続

<ol><li>BlisSTerのハードウェアガイドに従い、MiSTerの専用USER I/O端子にBlisSTerを接続します。コントローラーには、対応するBlisSTer用コントローラーケーブルを使用してください。</li><li><code>User port mode: LLAPI</code>に設定し、使用する<code>P1 input</code>および／または<code>P2 input</code>を<code>LLAPI</code>にします。</li><li><code>LLAPI / SNAC setup</code>を開き、<code>LLAPI adapter: BlisSTer 2P</code>を選びます。</li><li>まずは<code>Diagram: Auto</code>とEnhanced 1.2の初期設定で試します。メニューを閉じ、検出されたコントローラーの種別と入力の反応を確認してください。</li></ol><p>BlisSTerでは2つのネイティブLLAPI入力を使用できます。一方をLLAPI、もう一方をUSBにすることもできます。</p>

### GamerPro Advancedを使ったLLAPI接続

<ol><li>指定された<a href="https://ultimatemister.com/product/gamerpro-level-shifter/">LLAPIレベルシフター</a>と対応する配線を使い、GPAとMiSTerの専用USER I/O端子を接続します。</li><li><code>User port mode: LLAPI</code>および<code>P1 input: LLAPI</code>に設定します。</li><li><code>LLAPI / SNAC setup</code>で、<code>LLAPI adapter: GPA Adv. 1P</code>を選びます。</li><li>ネイティブ接続のコントローラーにはP1を使用します。USBコントローラーも使う場合は、<code>P2 input: USB (MiSTer)</code>に設定します。</li></ol><p>この構成でGPAが使用するネイティブLLAPIポートは1つです。P2をネイティブ入力にしている場合、そのポートは使用できないためグレー表示になります。この接続でEnhancedモードを使うと、ACKはExtended ACKになります。GPAを通常のUSBモードでテストするときは、上のUSBの手順に従ってください。</p>

### ネイティブSNAC接続

<ol><li>アダプターの配線ガイドに従い、対応するSNACインターフェースとコントローラーアダプターをUSER I/Oに接続します。</li><li><code>User port mode: SNAC</code>に設定し、使用するプレイヤーの入力を<code>SNAC</code>にします。</li><li><code>LLAPI / SNAC setup</code>を開き、対応する<code>SNAC system</code>と<code>Adapter</code>を選びます。</li><li>クラシック方式の1ポートアダプターでは、<code>Classic 1P</code>を選びます。N64専用の4ポート配線では、使用する<code>N64 bank</code>として<code>Ports 1-2</code>または<code>Ports 3-4</code>を選びます。</li><li>メニューを閉じ、各操作をテストします。</li></ol><p>読み取り方式の選択肢には、NES／ファミコン、SNES、メガドライブの3／6ボタン、マスターシステム、PCエンジンの2／6ボタン、サターンのデジタル／3D、Atari 2600／7800、PlayStation、Nintendo 64があります。配線とポート数の制限は<a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">プロトコルとアダプターの対応表</a>で確認してください。プロファイルを選択できることは、すべての実物のアダプターで動作が確認済みであることを意味しません。</p><p>ネイティブSNACは実験段階です。このバージョンでは、ネイティブSNACの振動、メモリーカード／Pak操作、光線銃の位置テスト、マルチタップ操作、8信号のSNAC8モードには対応していません。GameCubeやDreamcastを含め、対応表にないプロトコルは、このコアのSNAC選択肢にはありません。</p>

<strong>ネイティブ接続は1つの端子を共有します。</strong> USER I/O上でLLAPIとSNACを同時に動作させることはできません。USBはどちらとも併用できます。USB形状のUSER I/O端子は通常のUSBポートではなく、HDMI形状のコントローラー端子はHDMI映像端子ではありません。

## 3. 必要な設定を見つける

![USB、LLAPI、SNACの入力元設定を表示したController Lab 1.1.3のメニュー](assets/menu.png)

*1.1.3のメニュー定義とシミュレーションによるコントローラーデータから生成したメニュー例です。実機を撮影した画像ではありません。*

<div class="cl-table-wrap"><table><thead><tr><th>メニュー</th><th>設定できる内容</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>アダプターの種類、SNACシステム、配線、N64のポートグループ。</td></tr><tr><td><code>Controller settings</code></td><td><code>Edit port</code>で編集対象を選び、ポートの有効化、図の選択、LLAPIドライバーやボタン割り当てを設定します。</td></tr><tr><td><code>Autofire tests</code></td><td>ボタンの生の入力ビット、生成モード、テスト周波数を選びます。</td></tr><tr><td><code>Analog calibration</code></td><td>スティックの中心を取得し、表示上のデッドゾーン、反転、スティックの順序を調整します。</td></tr><tr><td><code>Rumble tests</code></td><td>短い振動テストを要求するか、両方のテストを停止します。</td></tr><tr><td><code>General options</code></td><td>入力の有効化、メニュー表示中のネイティブ入力の動作、LLAPIテストの同期、統計のリセット。</td></tr><tr><td><code>BlisSTer firmware</code></td><td>補助プログラムのファームウェアパッケージを確認し、別途確認操作が必要な更新手順に進みます。</td></tr></tbody></table></div><p><code>Edit port</code>は、どちらのプレイヤーの詳細設定を編集するかを切り替える項目です。USB、LLAPI、SNACの選択には、メインメニューの<code>P1 input</code>と<code>P2 input</code>を使います。</p>

## 4. コントローラー画面の見方

<p>各パネルには、選択した入力元、コントローラーの図、ボタンの反応、アナログ値、テスト結果が表示されます。選択したマッピングで割り当てが確認されている操作部は、押すと点灯します。物理ボタンの名前が不明な場合でも、RAW表示で入力ビットを確認できます。</p><ul><li><strong>LLAPI:</strong> Autoでは、アダプターが報告したコントローラーの種別に従って図を表示します。ケーブルの説明は対応する種別を示すものであり、受動ケーブル自体が識別情報を送っているわけではありません。</li><li><strong>USB:</strong> 図はMiSTerの論理ゲームパッド入力を表します。</li><li><strong>SNAC:</strong> 図は選択したプロトコルに従います。図が表示されているだけでは、受動型のコントローラーが接続されているとは確認できません。</li><li><strong>P2のグレー表示:</strong> 選択したネイティブ構成では、使用できるポートが1つだけです。<code>P2 input: USB (MiSTer)</code>を選ぶと、その論理USB入力枠を使用できます。</li></ul><p><strong>時間の数値は入力レポートの状態を示します。</strong> LLAPIの間隔や経過時間は、アダプターとの通信に関する値です。USBの間隔は、MiSTerの論理入力値で観測された変化の間隔です。ボタン操作から画面表示までの遅延や、USBのポーリングレートを測定した値ではありません。</p>

![改訂されたN64の図と、両プレイヤーの正常なLLAPIレポートを表示したController Lab 1.1.3のシミュレーション画面。](assets/dashboard.png)

*最新の1.1.3開発版をテストデータで動かしたRTLシミュレーションです。両方のLLAPI入力枠が正常なレポートを受信し、改訂されたN64の図を表示しています。これはプレビューであり、MiSTer実機でのテストではありません。*

### INSERT CONTROLLERの意味

<p>1.1.3では、有効なLLAPI入力枠で正常なコントローラーレポートを受信していない場合、前のコントローラーの図が消え、<code>INSERT CONTROLLER</code>と表示されます。正常なレポートを再び受信すると、検出したコントローラーの図が戻ります。</p><p>これは、コアが正常なLLAPIレポートを待っている状態を示します。ケーブルの接触不良、通信の中断、コントローラーの取り外しなどで、この状態になることがあります。意図的な無効化、切り替え中、テストの一時停止、使用できないポートについては、それぞれ別の状態が表示されます。USBや受動型SNACでは、この表示によって物理的な接続を検出することはありません。</p>

![前の図を消去し、コントローラーレポートを待っているLLAPIのプレイヤー1](assets/unplug.png)

*1.1.3の待機状態を示すシミュレーションです。P1が正常なLLAPIレポートを待つ間、前のコントローラーの図は表示されません。*

### 改訂されたN64の図の見方

<p>N64の図は、本体の幅を狭く、中央のグリップを長く、左右のグリップを短くしました。スティックには八角形のガイドと小さなグレーのキャップを描いています。小さな<code>Z</code>表示は、背面のトリガーを表します。</p><p>図には従来どおり14種類の標準ボタン機能と、既存の<code>ST-X</code>／<code>ST-Y</code>軸が含まれます。形状の比率を変更しても、ボタンの割り当て、キャリブレーション、互換性は変わりません。サターンの図に変更はありません。</p>

![改訂されたN64コントローラーと、変更のないSaturn Digitalコントローラーを並べた、ソースに基づく図のプレビュー。](assets/n64.png)

*1.1.3のソースから生成した図のプレビューです。左が改訂後のN64、右が変更のないSaturn Digitalです。写真やMiSTer実機の画面キャプチャーではありません。*

## 5. ボタン、スティック、連射、振動をテストする

### ボタンと方向入力

<p>方向キーと各ボタンを1つずつ押し、その後で同時押しを試します。対応する表示が点灯し、離すと消えることを確認してください。ボタンを押すとRAWビットが変化するのに名前が合わない場合は、コントローラーの故障と判断する前にマッピングを確認します。</p><p>LLAPIでは、<code>Diagram</code>、<code>Button map</code>、<code>LLAPI driver</code>はそれぞれ独立した設定です。図が正しくても、ファームウェア用のボタン割り当てが正しいとは限りません。3.xまたは4.xのマッピングは、アダプターに適合することが分かっている場合にだけ選んでください。<code>Unknown</code>では、不確かな割り当てについて生の入力表示を維持します。マッピングを変更しても、ファームウェアは書き換えられません。</p>

### アナログスティックとキャリブレーション

<ol><li>各スティックを可動範囲全体でゆっくり動かし、その後で中心に戻します。生の値と変化範囲を確認してください。</li><li>特にUSBでは、<strong>メニューを開く前に</strong>スティックを中心に戻しておきます。</li><li><code>Analog calibration</code>を開き、対象のプレイヤーに対して<code>Capture center</code>を実行します。</li><li><code>Display: Calibrated</code>を選びます。<code>Deadzone</code>は小さい値から試してください。選択できる値は0、2、4、8、16です。</li><li>必要な場合だけ、<code>Invert X</code>、<code>Invert Y</code>、<code>Swap sticks</code>を使います。メニューを閉じ、結果を比較してください。</li></ol><p>USBでは、メニューを開く直前に観測したスティックの値を取得します。キャリブレーションで変わるのは、Controller Lab内に表示されるスティックのX/Y値です。アダプターや他のコアを調整するものではありません。生の値は引き続き確認できます。</p>

### 連射（Autofire）

<ol><li>RAWの反応を見て、テストするボタンのビットを確認します。</li><li><code>Autofire tests</code>で該当する<code>Raw bit</code>を選び、<code>Generator: Hold</code>に設定します。</li><li><code>Rate</code>を5、10、15、20、30 Hzから選びます。</li><li>ボタンを一度離し、改めて押し続けます。生の入力、生成された出力、パルスカウンターを比較してください。</li><li>終了したら、ジェネレーターを<code>Off</code>にします。</li></ol><p>テストの有効化、設定変更、再接続の後には、一度ボタンを離してから押し直す必要があります。これは画面で確認するためのテスト信号です。コントローラーに連射設定を書き込んだり、他のコアで連射を有効にしたりするものではありません。</p>

### 振動（Rumble）

<p><code>Rumble tests</code>を開き、<code>Test port 1</code>または<code>Test port 2</code>を実行します。コアからのテスト要求を停止するには、<code>Stop both tests</code>を使います。手動テストでは、ホスト側で約250 msの短いテスト時間を設けています。</p><ul><li><strong>LLAPI:</strong> 自動テストの<code>LLAPI auto PSX-N64</code>は初期状態で有効です。対応する識別情報を安定して受信した後、短いテストを1回要求します。N64にはRumble Pakが必要です。</li><li><strong>USB:</strong> <code>USB motors: Both</code>、<code>Large</code>、<code>Small</code>から選びます。MiSTer Main、その振動設定、接続機器のすべてが要求に対応している必要があります。</li><li><strong>SNAC:</strong> このバージョンにはネイティブ振動機能は実装されていません。</li></ul><p>要求中または送信済みの表示は、実際にモーターが動いたことを確認するものではありません。<code>Duration byte</code>と<code>Level byte</code>はファームウェアに渡すパラメーター値であり、校正済みの物理単位ではありません。</p>

## 6. LLAPIの詳細設定

<p>最初の確認では、初期設定の<strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong>を使用してください。動作を比較するときは、設定を1つずつ変更します。</p><ul><li><code>Legacy + Josh</code>は、従来のLLAPI通信方式とJoshの振動処理を維持します。</li><li><code>Enhanced 1.2</code>は従来のEnhancedドライバーを維持したもので、<code>Enhanced 1.3 EXP</code>は別の実験的な通信方式です。</li><li>ドライバーの選択とアダプターのファームウェアは独立しています。Legacyがファームウェア3.xを意味するわけでも、Enhancedがファームウェア4.xを意味するわけでもありません。</li><li><code>LLAPI sync</code>は、テストの同期元を選びます。映像出力を50 Hzに変更したり、15 kHzのCRTモードを作ったりするものではありません。</li><li><code>User port OSD</code>は、メニューを開いている間にネイティブ入力のテストを継続するか、一時停止するかを設定します。USBの観測は、これとは別にメニュー表示中に一時停止します。</li></ul><p>設定を確認した後で新しく測定を始めるには、<code>Clear statistics</code>を使います。プロファイル一覧と図は、利用できるテスト用の参照情報です。実機で動作が確認済みのコントローラー一覧ではありません。</p>

## 7. BlisSTerファームウェア：パッケージの確認

<p>通常のコントローラーテストでは、ファームウェアの項目を開く必要はありません。任意で導入するファームウェア補助プログラムは<strong>BlisSTer専用</strong>で、GPAのファームウェア書き込みは含まれません。</p><p>完全なパッケージをインストールすると、補助プログラムのインストーラーが<strong>Scripts → llapi_tool_firmware_install</strong>に配置されます。補助プログラムは<code>CHECK-ONLY</code>モードで起動します。コアの起動、ファームウェアモードへの切り替え、<code>Check package</code>の実行だけでは、アダプターのファームウェアは書き換えられません。</p><p>ドキュメントで説明されているパッケージには、ファームウェアイメージ<code>3.0.034.1</code>が含まれます。この番号から、お使いのアダプターにすでに入っているバージョンを判定することはできません。実際の書き込みは、明示的に有効化した補助プログラムとRESETの確認操作を必要とする、別の実験的な手順です。実機での書き込みの検証はまだ完了していません。更新を検討する前に、<a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">ファームウェア補助プログラムの詳細ガイド</a>を確認してください。</p>

## トラブルシューティング

<div class="cl-table-wrap"><table><thead><tr><th>症状</th><th>確認する内容</th></tr></thead><tbody><tr><td>ボタンを押しても反応しない</td><td>P1/P2 input、アダプター設定、ケーブルを確認します。USBの場合は、MiSTerのボタン割り当てを確認し、メニューを閉じてください。</td></tr><tr><td>P2がグレー表示になる</td><td>使用できるネイティブポート数を確認します。GPAとクラシック1P構成ではP1を使います。必要に応じてP2にUSBを選んでください。</td></tr><tr><td>図は正しいがボタン名が違う</td><td>LLAPIのボタンマッピングを確認します。RAWの反応で、どの入力が届いているかを特定してください。</td></tr><tr><td>INSERT CONTROLLERが消えない</td><td>コントローラーの差し込み、正しいケーブル、アダプターモード、USER I/O接続を確認します。この表示は、正常なLLAPIレポートを受信していないことを示します。</td></tr><tr><td>コントローラーを外してもSNACの図が残る</td><td>図は選択したプロトコルを表します。受動型SNACでは、コントローラーの接続有無を確実に判定できません。</td></tr><tr><td>メニュー内でUSBスティックが反応しない</td><td>メニューを閉じます。中心を取得するときは、スティックを中心に戻してからメニューを開き直してください。</td></tr><tr><td>連射テストが始まらない</td><td>反応している生の入力ビットを選び、Holdを有効にしてから、ボタンを一度離して押し直します。</td></tr><tr><td>振動要求は出ているのに振動しない</td><td>機器の対応状況、アクセサリー、電源、USBの振動設定などを接続方式に応じて確認します。要求はモーターからの応答ではありません。ネイティブSNACの振動機能は使用できません。</td></tr><tr><td>メニューが違って見える</td><td>画面に表示されたController Labのバージョンを確認します。このガイドは1.1.3を説明しています。</td></tr></tbody></table></div>

## マニュアルをダウンロード

日本語の詳細マニュアルとクイックスタートガイドをダウンロードできます。別の言語を選ぶには、言語セレクターを使用してください。同じマニュアルは全7言語でGitHubでも公開しています。

- [詳細マニュアル — 日本語 (PDF)](manuals/Controller-Lab-Manual-ja.pdf) · [Markdown](manuals/Controller-Lab-Manual-ja.md)
- [クイックスタート — 日本語 (PDF)](manuals/Controller-Lab-Quick-Start-ja.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-ja.md)
- [GitHubですべてのマニュアルを見る](README.md)

## ダウンロードと参照ガイド

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Controller Labの公式配布先とリリース情報</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Controller Lab 1.1.3の完全な参照ドキュメント</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">アダプターとネイティブ接続のプレイヤー数の制限</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">コントローラー、ケーブル、プロファイルの対応範囲</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">SNACのチュートリアルとサポート</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">DaemonBiteのUSB設定ガイド</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">最新の1.1.3リビジョンノートとN64の変更点</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">公開版1.1.2のリリースノートとインストールパッケージ</a></li></ul>

## テストについてサポートが必要な場合

<p><a href="https://ultimatemister.com/contact-us/">Ultimate MiSTerサポートにお問い合わせください</a>。Controller Labのバージョン、接続方式、アダプターとコントローラーのモデル、ケーブル、選択したP1/P2 input、および画面全体の写真を添えてください。LLAPIのマッピングに関する問題では、選択したドライバー、ID table、ボタンマッピングもお知らせください。どの操作をして、何が表示されたかを具体的に説明してください。</p>

2026年12月9日、最新の1.1.3開発版に合わせて更新。確認済みの公開パッケージは引き続き1.1.2です。MiSTer画面の項目を見つけやすいよう、メニュー名は英語のまま記載しています。図はプレビューまたはシミュレーションであることを明記しています。互換性は、実際に使用するコントローラー、アダプター、ケーブル、ファームウェアの組み合わせによって異なります。

[ページの先頭へ](#controller-lab--チュートリアルとサポート)
