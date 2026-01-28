# 商談会話サンプル生成プロジェクト

## 目的

AWS Pollyを使用して商談の会話音声サンプルを生成する。

生成したサンプルは、別途開発中のAIシステムの精度検証に使用する：
- 商談の議事録生成
- 話者分離式トランスクリプト

## ディレクトリ構成

```
buysell/
├── generate.sh              # 音声生成スクリプト
├── scenarios/               # 商談シナリオ
│   └── <scenario-name>/     # 各シナリオ
│       ├── index.txt        # 会話順序と話者の定義
│       └── *.ssml           # 発話スクリプト
└── output/                  # 生成結果
    └── <scenario-name>/
        ├── audio/           # 個別音声ファイル
        └── full.mp3         # 結合音声
```

## 使い方

```bash
./generate.sh <scenario-name>

# 例
./generate.sh hotel-washer
```

## シナリオの追加方法

1. `scenarios/<新シナリオ名>/` ディレクトリを作成
2. SSMLファイルを作成
3. `index.txt` で会話順序を定義

### index.txt の形式

```
# コメント行
<ssmlファイル名> <voice-id>
```

### 利用可能なvoice-id（日本語）

- Kazuha（女性）
- Takumi（男性）

## 依存

- AWS CLI（Pollyへのアクセス権限が必要）
- ffmpeg
