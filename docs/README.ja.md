<p align="right"><a href="../README.md" title="English">EN</a> · <a href="README.es.md" title="Español">ES</a> · <a href="README.de.md" title="Deutsch">DE</a> · <a href="README.pl.md" title="Polski">PL</a> · <a href="README.pt-BR.md" title="Português (Brasil)">PT-BR</a> · <a href="README.zh-Hans.md" title="简体中文">简体</a> · <a href="README.zh-Hant.md" title="繁體中文">繁體</a> · 日本語 · <a href="README.ru.md" title="Русский">РУС</a></p>

<h1 align="center">
  <img src="../Assets/readme-header.svg" alt="Disbar" width="188" height="64">
</h1>

<p align="center">
  「<strong>システムとアプリの保護の上書き</strong>」を知らせる、あの目障りなライブアクティビティとメニューバーアイコンを隠します。Appleのおせっかいはもうたくさん！
</p>

<p align="center">
  <strong><a href="https://github.com/stuible/disbar/releases/latest">Disbarをダウンロード</a></strong>
  &nbsp;·&nbsp; <a href="#homebrewでインストール">Homebrewでインストール</a>
  &nbsp;·&nbsp; macOS 27.3および27.4
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../Assets/screenshots/main-dark.ja.png">
    <img src="../Assets/screenshots/main-light.ja.png" alt="Disbarのウインドウ。Disbarはオンで、「保護の上書き時の表示方法」は「表示しない」に設定されているため、ライブアクティビティもメニューバーアイコンも表示されません。" width="500">
  </picture>
</p>

## 機能

- **macOSの表示方法を選択**：アプリが保護の上書きを使っているときに、何も表示しないか、小さなメニューバーアイコンを表示するか、ライブアクティビティ（対応するMacBook ProではDynamic Island）を表示するかを選べます。
- **信頼済みのアプリ**：普段使うアプリを信頼済みにして、信頼していないアプリでのみ表示するように設定できます。新しいアプリを自動的に信頼することもできます。
- **非表示を維持**：再起動、スリープ解除、ロック解除のあとにmacOSが代わりのメニューバーアイコンを再び表示しようとしても、ほとんどの場合、目に入る前に隠します。Disbarに保護の上書きを許可していなくても動作します（[#25](https://github.com/stuible/disbar/issues/25)）。

## ダウンロードとインストール

**[最新版（`Disbar.dmg`）をダウンロード](https://github.com/stuible/disbar/releases/latest)** （macOS 27.3以降、Appleシリコン搭載Mac）

1. **インストール**：DMGを開き、**Disbar**を「**アプリケーション**」フォルダにドラッグします。
2. **Disbarを開き**、「Disbarへようこそ」画面で「**続ける**」をクリックします。
3. **アクセスを許可**：各設定ファイルの横の「**許可…**」をクリックし、開いたウインドウで「**許可**」をクリックします。ほかのアプリのデータへのアクセスについてmacOSから確認を求められたら、「**許可**」をクリックします。フルディスクアクセスは不要です。
   - **システムとアプリの保護の上書き（推奨）**：メニューバーアイコンが消えたことをDisbarが確認し、再び表示されたらすぐに隠せるようになります。許可しなくても、DisbarはmacOSのログを使ってアイコンを隠しますが、画面上で消えたかどうかは確認できません。「**設定を開く…**」をクリックし、「**+**」でDisbarを追加して「**システム保護を上書き**」をクリックします。次に、各項目の横の「**OK**」をクリックし、最後に「**システムとアプリの保護の上書きを許可**」をクリックします。
4. 「**続ける**」をクリックし、**表示方法を選択**します。「**表示しない**」「**メニューバーアイコン**」「**ライブアクティビティ**」から選べます。メニューバーアイコンまたはライブアクティビティを選んだ場合は、「**表示対象**」で「**すべてのアプリ**」か「**信頼していないアプリのみ**」を選びます。最後に「**完了**」をクリックします。

Disbarが変更するのは、macOSの2つの設定ファイルだけです。コントロールセンターが管理するメニューバーアイコンの一覧（`~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences` フォルダ内）と、ライブアクティビティを非表示にするアプリの一覧（`~/Library/Preferences/com.apple.universalaccess.plist`）です。データがMacの外に送信されることはありません。

### Disbarの使い方

- **保護の上書き時の表示方法**：アプリが保護の上書きを使っている間にmacOSが表示するものを選びます。
  - **表示しない**：何も表示しません。ライブアクティビティと、macOSが代わりに表示するメニューバーアイコンの両方を隠します。
  - **メニューバーアイコン**：ライブアクティビティは隠したまま、小さなメニューバーアイコンだけを表示します。
  - **ライブアクティビティ**：macOS標準のライブアクティビティを表示します。
- **表示対象**：「**すべてのアプリ**」または「**信頼していないアプリのみ**」を選びます。「**信頼していないアプリのみ**」を選ぶと、「**信頼済みのアプリ**」のリストに、保護の上書きを使うすべてのアプリが最近使った順に表示されます。スイッチをオンにしたアプリは信頼済みになり、アイコンやライブアクティビティが表示されなくなります。「**新しいアプリを自動的に信頼する**」では、Disbarがまだ検出していないアプリも信頼するかどうかを設定できます。「**+**」をクリックすると、アプリを追加して信頼済みにできます。「**ライブアクティビティ**」を選んでいる場合は、「**−**」でアプリをリストから削除できます。

### トラブルシューティング

- **状態の表示を確認する**：Disbarのウインドウの上部に、Disbarが確認できたことや、対応が必要なことが表示されます。その場でできる操作がある場合は、メッセージの下にボタンが表示されます。
- **アクセスが許可されていない、または取り消された**：「**Disbar › アクセス権…**」を選んでアクセスの許可画面を開き、もう一度「**許可…**」をクリックします。
- **再起動後にアイコンが再び表示された、または「確認できません」と表示される**：Disbarに「システムとアプリの保護の上書き」が許可されているか確認してください。許可されていても、アイコンが表示されているかどうかをmacOSから取得できないことがあります。その場合、Disbarは疑問符を表示し、アイコンが最近表示されたことがログからわかれば、アイコンを隠す操作を再試行します。保護の上書きが許可されていない場合、DisbarはmacOSのログを使って、ログイン、スリープ解除、MenuBarAgentの再起動のあとにアイコンを隠しますが、画面を確認することはできません。

### アンインストール

Disbarを開き、「**Disbar › Disbarをアンインストール…**」を選びます。Disbarは、変更前に保存しておいたメニューバーとライブアクティビティの設定を元に戻し、自身をログイン項目から削除してゴミ箱に移動します。その後、「**システム設定 › プライバシーとセキュリティ**」でDisbarのアクセス許可を取り消せます。

## なぜ作ったのか

macOS 27.3以降では、アプリが「**システムとアプリの保護の上書き**」（以前のmacOSでは「アクセシビリティ」）を使っている間、ライブアクティビティが表示され続けます。対応するMacBook Proでは、Dynamic Islandに表示されます。

画面にできたこの「いぼ」を、見苦しいと感じる人もいれば、不快に感じる人もいます。

システム設定でアプリごとにライブアクティビティをオフにしても、今度は `AXVisualSupportAgent` のアイコンがメニューバーに居座ります。こちらはmacOSの通常の設定では隠せません。

> [!NOTE]
> Appleさん、ぜひDisbarを[シャーロック](https://en.wikipedia.org/wiki/Sherlock_(software)#Sherlocked_as_a_term)してください！ この機能がmacOSに標準搭載されれば、Disbarは晴れてお役御免です。

### Disbarのしくみ

DisbarはmacOSの2つの設定を変更します。1つはライブアクティビティを隠す設定、もう1つは代わりに表示されるアイコンをメニューバーから取り除く設定です。どちらも、macOSにスイッチがあれば自分で変更できるような設定です。Disbarはバックグラウンドで静かに動作し、再起動後や、別のアプリが保護の上書きを使い始めたときなどに、macOSが表示を元に戻すと、もう一度設定を変更します。

**安全である理由**

- システム整合性保護（SIP）は有効なままです。Disbarはシステムファイルを変更せず、自身のアプリ以外には何もインストールしません。
- Disbarが変更するのは、この2つの表示に関する設定だけです。集中モード、時計、通知センター、ほかのアプリのライブアクティビティは通常どおり動作します。
- Disbarは最初に元の設定を保存します。「**Disbar › Disbarをアンインストール…**」で元に戻せます。
- 保護の上書きを許可したアプリは、これまでどおりシステム設定でいつでも確認できます。

**必要なもの**

- macOS 27.3以降を搭載したAppleシリコンMac。
- 2つの設定ファイルへのアクセス。設定時にそれぞれを選択すると、macOSはその2つへのアクセスだけをDisbarに許可します。フルディスクアクセスは不要です。
- 任意：Disbar自体への「システムとアプリの保護の上書き」の許可。Disbarがメニューバーを確認し、アイコンが消えたことを確かめられるようになります。

<details>
<summary><strong>技術的な詳細</strong></summary>

- **ライブアクティビティを隠す**：macOSが保護の上書きのクライアントとして記録している各アプリ（すべてのアプリ、または信頼済みのアプリのみ）に対して、`/usr/lib/libAccessibility.dylib`の`_AXAPIUsageSetLiveActivityHiddenForClient`を呼び出します。「**ライブアクティビティ**」と「**すべてのアプリ**」を選んでいる場合は、Disbar自身が加えた変更を元に戻すだけです。何かを隠している間、Disbarは、保護の上書きを使っているアプリの一覧（macOSが管理）、新しいイベントタップ、公開されている統合ログ（`MenuBarAgent`のライブアクティビティのイベント）を監視し、新しいアプリを1〜2秒以内に検出します。予備として、15秒ごとの確認も行います。
- **信頼していないアプリのメニューバーアイコン**：ライブアクティビティはすべてのアプリで隠したままにし、信頼済みでないアプリが保護の上書きを使っている間だけ、メニューバーアイコンを再び表示します。
- **代わりのメニューバーアイコンを隠す**：`CFPreferences`を使って、現在のユーザの共通設定と、このMac固有の設定の両方で、`AXVisualSupportAgent`のステータス項目をオフにします。コントロールセンターの`trackedApplications`リストでは、既存の項目の`isAllowed`だけを変更し、そのほかの設定は維持します。`MenuBarAgent`は、スリープ解除、ロック解除、ログインのあとなどに新しいアイコンを作成するとき、この設定を無視します。従うのは、アイコンの作成後に「許可」から「不許可」へ変更された場合だけです。この変更はユーザがアイコンを取り除いた操作として扱われるため、⌘ドラッグは必要ありません。そのためDisbarは、アイコンがない間は項目を「許可」のままにしておき、`MenuBarAgent`がアイコンを作成したことが統合ログに現れるとすぐに「不許可」にします。ほとんどの場合、アイコンが描画される前に間に合います。アイコンがすでに表示されている場合は、一時的に「許可」にしてから、再び「不許可」にします。Disbarを終了すると、項目は「不許可」のままになります。保護の上書きが許可されている場合、Disbarはメニューバーを直接確認します（アクセシビリティ）。許可されていない場合は、統合ログで`MenuBarAgent`のステータス項目のシーンイベントを監視し、設定の切り替え後にアイコンのシーンが登録解除されたことをもって確認とみなします。これは有力な手がかりですが、画面を見ているわけではないため、ウインドウには「確認できません」と表示されます。
- **2つの設定ファイルだけへのアクセス**：どちらもmacOSによって保護されています。Disbar内の「開く」パネルでそれぞれを選択すると、Disbarはそのファイルまたはフォルダにだけアクセスできるようになります。コントロールセンターのフォルダには、macOSの「ほかのアプリのデータ」へのアクセス許可も与えられます。macOSは両方の許可を記憶し、Disbarもそれぞれのセキュリティスコープ付きブックマークを保存します。AXVisualSupportAgentのMac固有の設定には、アクセス許可は必要ありません。
- **ほかの機能には影響なし**：集中モード、ほかのアプリのライブアクティビティ、時計をクリックして開く通知センターは、すべて通常どおり動作します。
- **SIPは有効なまま**：Disbarはシステムファイルを変更せず、システム整合性保護を無効にする必要もありません。

</details>

## Homebrewでインストール

```bash
brew trust stuible/tap   # 新しいHomebrewでは、サードパーティのtapを一度だけ信頼する必要があります
brew install --cask stuible/tap/disbar
```

その後、「アプリケーション」フォルダからDisbarを開き、上記の手順で設定します。Disbarにはアップデート機能があるため、`brew upgrade`は不要です。削除するには`brew uninstall --cask disbar`を使います。

## ウインドウを表示せずにDisbarを開く

「**ログイン時に開く**」をオンにしている場合、Disbarは最初からバックグラウンドで起動します。スクリプトやほかのランチャーなどからDisbarを起動する場合は、毎回次のコマンドを使ってください。

```bash
open -gn -a Disbar --args --background
```

Disbarがすでに動作している場合、このコマンドを実行してもウインドウはそのままです。ウインドウを表示するには、Disbarを通常どおり開いてください。

以前のコマンドを使っていた場合は、スクリプトに`-gn`を追加してください。`-g`はDisbarをバックグラウンドのままにし、`-n`は`--background`が新しいプロセスに確実に渡されるようにします。Disbarがすでに動作している場合、新しく起動したプロセスだけが終了します。`-n`がないと、macOSが引数を無視してウインドウを開くことがあります。

## Disbarの翻訳に協力する

新しい言語の追加や、既存の翻訳の改善は、プルリクエストでお送りください。テキストはすべて1つのファイルにまとまっており、Xcodeは必要ありません。**[Disbarを翻訳する方法（英語）](../Localization/README.md)**

## ソースからビルドする（開発者向け）

### 必要な環境

- **macOS 27.3以降** （Appleシリコン）
- **Xcode 27.3以降** （`xcode-select`で選択しておきます）。Command Line Toolsだけでは、DisbarのSwiftUIコードと翻訳をコンパイルできません。
  - `build.sh`は、初回の実行時に[Sparkle](https://sparkle-project.org)（自動アップデートに使用）を`Vendor/`にダウンロードします。
  - `build.sh`は、macOS 27のIcon Composerバンドル（`Assets/AppIcon.icon`）と翻訳（`Localization/Localizable.xcstrings`）をコンパイルしてアプリに組み込みます。

### ローカルでビルドして実行する

```bash
git clone https://github.com/stuible/disbar.git
cd disbar
chmod +x build.sh
./build.sh
```

ビルドしたアプリを`/Applications`にコピーして起動します。

```bash
rm -rf /Applications/Disbar.app
ditto build/Disbar.app /Applications/Disbar.app
open /Applications/Disbar.app
```

### コード署名とアクセス許可の維持

`build.sh`は、キーチェーン内の署名IDを次の順に自動で探します（`SIGN_IDENTITY="Your Cert" ./build.sh`で指定することもできます）。

1. `Developer ID Application:`：`--options runtime --timestamp`を付けて署名します（公証に対応）。
2. `Apple Development:`：ローカルで再ビルドしても、「**システムとアプリの保護の上書き**」の許可が維持されます。
3. アドホック（`-`）：証明書がインストールされていない場合に使います（再ビルドのたびに、macOSでアクセスを許可し直す必要があります）。

macOSは、Disbarのファイルアクセスと保護の上書きの許可を、署名IDとバンドルIDに結び付けて管理します。インストール済みのDisbarの許可に影響を与えずに初期設定を最初からテストするには、ビルドしたアプリを`/build/`を含むパスにコピーし（それ以外の場所から開くと、Disbarは「アプリケーション」フォルダへの移動を提案します）、別の`CFBundleIdentifier`を設定して、アドホックで署名し直します。アドホック署名のコピーは、/Applicationsにある署名済みのビルドよりもメニューバーアイコンの表示と非表示の切り替えが遅いため、速度は署名済みのビルドで確認してください。

### リリースビルドを手動で公証する

`Developer ID Application`証明書と、`notarytool`のキーチェーンプロファイルを設定済みの場合は、次のコマンドを実行します。

```bash
./build.sh
ditto -c -k --sequesterRsrc --keepParent build/Disbar.app /tmp/Disbar-notary.zip
xcrun notarytool submit /tmp/Disbar-notary.zip --keychain-profile "YOUR_PROFILE" --wait
xcrun stapler staple build/Disbar.app
spctl --assess --type execute --verbose=4 build/Disbar.app
```

## クレジット

- **メニューバーアイコンを隠す方法**：`NSStatusItem VisibleCC Item-0`の設定は、[u/JBMLHHT](https://www.reddit.com/user/JBMLHHT/)さんが[r/MacOSBetaのこのスレッド](https://www.reddit.com/r/MacOSBeta/comments/1yalagn/)で見つけたものです。更新版のコマンドは[@itspdfuさんが共有](https://x.com/itspdfu/status/2127992406125498643)してくれました。コントロールセンターの`trackedApplications`許可リストのスクリプトは、[r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/)のmacOS 27.3 RCのスレッドによるものです。
- **フルディスクアクセスなしでのアクセス**：[@syscl](https://github.com/syscl)さんの[NoLive（`syscl/NoLive`）](https://github.com/syscl/NoLive)が、ファイル単位の許可で動作することを示しました。[@Ein-Tim](https://github.com/Ein-Tim)さんがこのアプリを教えてくれ、[@adinklotz](https://github.com/adinklotz)さんが[#11](https://github.com/stuible/disbar/issues/11)でより限定的なアクセス許可を要望してくれました。
- **新しいライブアクティビティの検出**：統合ログを使う方法は、[Dimble（`fif7y/dimble`）](https://github.com/fif7y/dimble)から着想を得ました。
- **自動アップデート**：[Sparkle](https://sparkle-project.org)。

## ライセンス

[MIT](../LICENSE)
