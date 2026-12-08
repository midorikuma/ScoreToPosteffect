日本語 | [English](README.md)

# ScoreToPosteffect

ScoreToPosteffect は、スコアボードの値をポストエフェクトシェーダーに渡す Minecraft Java Edition 向けライブラリです。Mod、NBT 操作、動的マクロ、常時実行される tick 関数は不要です。

## パック

| パック | 用途 |
| --- | --- |
| ScoreToPosteffectDP | 必須のデータパック。スコアボードのデータをエンコードして送信します。 |
| ScoreToPosteffectRP | 必須のリソースパック。データを取り込み、保持し、GLSL で読み取れるようにデコードします。 |
| ScoreDisplayRP | 任意のリソースパック。テスト用に Score、RGBA、経過時間（Time）、データの有効性を表示します。 |

## リポジトリの構成

```text
ScoreToPosteffect/
├── ScoreToPosteffectDP/
├── ScoreToPosteffectRP/
├── ScoreDisplayRP/
├── .gitignore
├── LICENSE
├── README.md
└── README-ja.md
```

各パックのディレクトリ直下には、それぞれの `pack.mcmeta` があります。配布用の ZIP を作る場合は、パックごとに中身を個別に圧縮し、`pack.mcmeta` が ZIP のルートに来るようにしてください。リポジトリ全体のアーカイブは、そのままでは Minecraft のパックとしてインストールできません。

## インストール

`ScoreToPosteffectDP` をワールドの `datapacks` ディレクトリに配置します。`ScoreToPosteffectRP` をクライアントの `resourcepacks` ディレクトリに配置し、有効にします。`ScoreDisplayRP` を使う場合も同じ手順で追加してください。このリポジトリの各フォルダをそのまま使えます。GitHub Releases に対応する ZIP が公開されている場合は、そちらも利用できます。

`/reload` を実行します。オンラインのプレイヤーは 10 tick 後に初期化されます。プレイヤーがいない場合は、20 tick 間隔で最大 4 回再試行します。後から参加したプレイヤーは `stp:update` を使用できます。対応するパック同士を組み合わせて使用してください。

対象バージョンは Minecraft Java Edition 26.4-rc-1（データパック形式 129.0、リソースパック形式 104.0）です。他のバージョンでの互換性は保証されません。

## コマンド

関数はプレイヤーとして実行します。以下はスコアを設定して送信する例です。

```mcfunction
/scoreboard players set @s stp.s 12345
/function stp:update
```

| 関数 | 用途 |
| --- | --- |
| `stp:update` | 現在の Score と RGBA を送信し、Time の起点をリセットします。未設定の入力は初期化します。 |
| `stp:refresh` | Time の起点を維持したまま、キャッシュされた値を再送します。キャッシュがない場合は何も行いません。 |
| `stp:stop` | 送信を停止し、保持されているデータを消去します。公開の入力用スコアは維持されます。 |

| オブジェクティブ | 意味 | 既定値 |
| --- | --- | --- |
| `stp.s` | 符号付き 32 ビットのスコア | 0 |
| `stp.r` | 赤 | 0 |
| `stp.g` | 緑 | 0 |
| `stp.b` | 青 | 0 |
| `stp.a` | アルファ | 255 |

RGBA の各成分は 256 を法として解釈されます。元の入力スコアを上書きせず、未設定の入力だけを初期化します。`zstp` は内部用に予約されています。バニラのコマンド補完では、入力欄が空のときに内部 ID が候補に表示されることがあります。

## オプションの表示機能

ScoreDisplayRP を有効にした状態で、次のコマンドを実行します。

```mcfunction
/posteffect add @s stp:score
```

表示を解除するには `/posteffect remove @s stp:score` を実行します。表示用パックは任意です。互換性のある独自のポストエフェクト用リソースパックに置き換えられます。

## GLSL との連携

ライブラリを読み込む前に、入力サンプラーを宣言します。既定のサンプラーを使用するシェーダーでは、次のように記述します。

```glsl
uniform sampler2D InSampler;
#include <scoretoposteffect:score.glsl>
```

既定のローカル読み取りモードでは、データを読み取るスコープ内で `stp_init();` を一度呼び出します。以下の公開マクロを使用できます。

- `Score` は符号付き整数です。
- `ScoreRGBA` は `ivec4` で、各チャンネルの範囲は 0〜255 です。
- `ScoreR`、`ScoreG`、`ScoreB`、`ScoreA` は各チャンネルの整数値です。
- `ScoreValid` はデータの有効性を表す真偽値です。
- `Time` はゲーム内の経過時間を秒単位で表し、1,200 秒周期で折り返します。
- `ScoreReserved(p)` は、整数のピクセル座標が予約領域内にあるかを示します。

別のサンプラーを使う場合は、ライブラリの読み込み前に `STP_SAMPLER` を定義します。`STP_VERTEX` と `STP_FRAGMENT` を使うと、`flat` 修飾された varying 変数を通じてデータを渡せます。`STP_LOCATION` でそのロケーションを指定します（既定値は 7）。直接読み取りを行う `stp_read(t)`、`stp_valid(t)`、`stp_bits(t)` は呼び出すたびにパケットをデコードするため、複数の項目を読み取る場合は `stp_init()` を一度呼び出す方法を推奨します。

## 制約

- `x=0..19, y=0` の予約ピクセルを維持し、`minecraft:end_of_frame` を上書きしないでください。
- 通常の更新は少なくとも 2 tick の間隔を空けてください。送信は 2 tick 間続きます。クライアント側で描画されたことを確認する応答はありません。FPS が低い場合や描画が一時停止している場合は、送信を取りこぼすことがあります。
- リソースの再読み込み（F3+T）や再接続後にデータが見つからない場合は、`stp:refresh` または `stp:update` を実行してください。
- Time は 24,000 tick ごとに折り返します。累積 tick 数が `2^31-1` 付近でサーバー時刻が折り返すと、Time の起点にずれが生じることがあります。
- このプロトコルは、生データ用の 20 ピクセルとデータ保持用の 4 RGB ピクセルを使用し、CRC16 で検証します。内部のオブジェクティブやエフェクトは変更しないでください。

## 開発版からの移行

新旧のパックを混在させないでください。作業前にワールドをバックアップしてください。

旧版の公開名前空間が `scoretoposteffect` の場合は、旧版が有効な間に `/execute as @a run function scoretoposteffect:stop` を実行し、少なくとも 2 tick 待ちます。旧版の表示を使っていた場合は、`/posteffect remove @a stp_display:score` で解除します。その後、すべてのパックを差し替え、`/reload` を実行します。連携先で使う関数を `stp:update`、`stp:refresh`、`stp:stop` に変更します。

再接続後もプレイヤーに旧版のエフェクト ID が残っている場合は、そのプレイヤーとして `/function zstp:resync` を実行します。これにより、既知の新旧の転送用エフェクトを消去し、現在の入力を再送信して Time をリセットします。必要に応じて表示を再度追加してください。
