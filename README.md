# 商談会話サンプル生成ツール

AWS Pollyを使用して商談の会話音声サンプルを生成するツールです。

## 目的

生成した音声サンプルは、AIシステムの精度検証に使用します：
- 商談の議事録生成
- 話者分離式トランスクリプト

## セットアップ（Mac）

### 1. Homebrewのインストール

未インストールの場合：

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2. AWS CLIのインストール

```bash
brew install awscli
```

インストール確認：

```bash
aws --version
```

### 3. IAMユーザーの作成とAWS CLIの設定

#### AWSコンソールでの操作

1. [IAMコンソール](https://console.aws.amazon.com/iam/)にアクセス
2. 「ユーザー」→「ユーザーを作成」
3. ユーザー名を入力（例：`polly-user`）
4. 「次へ」→「ポリシーを直接アタッチする」
5. `AmazonPollyFullAccess` を検索してチェック
6. 「次へ」→「ユーザーの作成」
7. 作成したユーザーを選択 →「セキュリティ認証情報」タブ
8. 「アクセスキーを作成」→「コマンドラインインターフェイス (CLI)」を選択
9. アクセスキーIDとシークレットアクセスキーを控える

#### ターミナルでの設定

```bash
aws configure
```

以下を入力：

```
AWS Access Key ID: <アクセスキーID>
AWS Secret Access Key: <シークレットアクセスキー>
Default region name: ap-northeast-1
Default output format: json
```

動作確認：

```bash
aws polly describe-voices --language-code ja-JP --query 'Voices[].Id'
```

`["Kazuha", "Takumi", "Mizuki"]` などが表示されればOK。

### 4. ffmpegのインストール

```bash
brew install ffmpeg
```

インストール確認：

```bash
ffmpeg -version
```

## ディレクトリ構成

```
buysell/
├── generate.sh              # 音声生成スクリプト
├── scenarios/               # 商談シナリオ
│   ├── hotel-washer/        # ホテル向け業務用洗濯機（約3分）
│   └── izakaya-fridge/      # 居酒屋向け業務用冷蔵庫（約8分）
└── output/                  # 生成結果
    └── <scenario-name>/
        ├── audio/           # 個別音声ファイル
        ├── concat.txt       # ffmpeg用結合リスト
        └── full.mp3         # 結合済み音声
```

## 使い方

### 音声生成（フル実行）

```bash
./generate.sh <scenario-name>

# 例
./generate.sh hotel-washer
./generate.sh izakaya-fridge
```

### 結合のみ実行

音声ファイル生成済みで、結合だけやり直したい場合：

```bash
./generate.sh <scenario-name> --concat-only

# 例
./generate.sh izakaya-fridge --concat-only
```

## シナリオの追加方法

### 1. ディレクトリ作成

```bash
mkdir scenarios/<新シナリオ名>
```

### 2. SSMLファイル作成

話者ごとに連番を付けたファイル名で作成：

```
sales_01_greeting.ssml    # 営業の1番目の発話
buyer_01_response.ssml    # 客の1番目の発話
sales_02_product.ssml     # 営業の2番目の発話
...
```

SSMLファイルの形式：

```xml
<speak>
  発話内容をここに記述します。
  改行で適度に区切ると、
  自然な間が入ります。
</speak>
```

### 3. index.txt作成

会話の順序を定義：

```
# 会話順序定義
# 形式: ファイル名 voice-id
sales_01_greeting.ssml Kazuha
buyer_01_response.ssml Takumi
sales_02_product.ssml Kazuha
...
```

### 利用可能なvoice-id（日本語）

| voice-id | 性別 |
|----------|------|
| Kazuha   | 女性 |
| Takumi   | 男性 |

## 既存シナリオ

### hotel-washer（ホテル向け業務用洗濯機）

- 長さ：約3分
- 営業：Kazuha（女性）
- 客：Takumi（男性・ホテル担当者）
- 内容：業務用洗濯機の提案、スペック説明、見積もり依頼

### izakaya-fridge（居酒屋向け業務用冷蔵庫）

- 長さ：約8分
- 営業：Kazuha（女性）
- 客：Takumi（男性・居酒屋店主）
- 内容：
  - 世間話（お店の歴史、魚へのこだわり）
  - 現状ヒアリング（冷蔵庫の故障、スペース制約）
  - 製品提案（温度精度、湿度調整機能）
  - 価格交渉（客が難色、リース提案、旧モデル提案）
  - 導入事例の紹介
  - 設置工事・納期の相談
  - 次回日程調整
  - 接待の案内
