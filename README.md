# AI Workflow Template

複数のAIツールを連携させたコード開発ワークフローのテンプレートリポジトリ。

## 使い方

### 1. テンプレートから新しいリポジトリを作成

```bash
gh repo create my-project --template your-org/ai-workflow --clone
cd my-project
```

### 2. 初期セットアップ（GitHub ラベル作成）

```bash
./scripts/setup.sh
```

### 3. 要件定義

`requirements.md` を編集してプロジェクトの要件を記述する。

### 4. Plan作成

```bash
cp plans/_template.md plans/plan_xxx.md
# plans/plan_xxx.md を編集
```

### 5. GitHub Issues 作成

```bash
./scripts/create-issues.sh plans/plan_xxx.md
```

以降は [WORKFLOW.md](./WORKFLOW.md) に従って進める。

---

## ツール構成

| ツール | 役割 |
|--------|------|
| Claude Code | アーキテクチャ設計・Plan作成・コードレビュー |
| Copilot CLI | コード生成・実装タスク（オンライン時）※従量課金 |
| OpenClaw (VPS) | 24時間自律エージェント（オフライン時） |
| Codex CLI | 特殊用途のみ |
| Gemini CLI | 特殊用途のみ |

詳細は [WORKFLOW.md](./WORKFLOW.md) を参照。
