# AI Multi-Tool Development Workflow

## 概要

複数のAIツールを連携させたコード開発ワークフロー。
要件定義・Plan作成・タスク分割は人間とClaude Codeが協力して行い、実行層は自動化する。

---

## ツール構成と役割

| ツール | 役割 | 備考 |
|--------|------|------|
| Claude Code | アーキテクチャ設計・Plan作成・コードレビュー | メインオーケストレーター |
| Copilot CLI | コード生成・実装タスク | **従量課金（2026-06-01〜）**、使用量に注意 |
| OpenClaw (VPS) | 24時間自律エージェント | オフライン時のタスク実行 |
| Codex CLI | 特殊用途のみ | クレジット節約、代替不可な作業に限定 |
| Gemini CLI | 特殊用途のみ | クレジット節約、代替不可な作業に限定 |

> **TODO（フロー見直し検討）:** Copilot CLIが従量課金になったため、`agent:copilot` を多用する現在のワークフローはコスト面で要再検討。Claude Code直接実行やOpenClawへのタスク移管も視野に入れること。

---

## リポジトリ構造

```
project/
├── requirements.md          # プロジェクト全体の要件（真実の源）
├── WORKFLOW.md              # このファイル
│
├── plans/
│   ├── plan_xxx.md          # 各実装・修正計画
│   └── ...
│
└── tasks/                   # Issue化前のタスクバッファ（任意）
```

---

## ドキュメント仕様

### requirements.md
プロジェクト全体の要件を定義する唯一の真実の源。
変更は自由に行ってよいが、変更後は対応するPlanを新規作成する。

### plan_xxx.md
特定の要件実現・修正に対応する実装計画。**イミュータブルに扱う**（作成後は基本的に変更しない）。

```markdown
# Plan: [計画名]

**作成日:** YYYY-MM-DD
**要件参照:** requirements.md#[セクション番号]
**ステータス:** ready | in-progress | done | cancelled

## 目的
[何を実現・修正するか]

## 実装方針
[技術的なアプローチ]

## タスクリスト
- [ ] タスク1 <!-- agent:copilot -->
- [ ] タスク2 <!-- agent:openclaw -->
- [ ] タスク3 <!-- agent:codex -->

## 旧Planとの関係（要件変更時のみ）
**起因した要件変更:** requirements.md (YYYY-MM-DD更新)
**キャンセルするPlan/タスク:**
- plans/plan_yyy.md のタスクXX → Issue #XX をクローズ
- plans/plan_yyy.md のタスクXX → Issue #XX をクローズ
```

---

## GitHub Issues 仕様

### ラベル

**担当エージェント:**
| ラベル | 担当 |
|--------|------|
| `agent:copilot` | Copilot CLI（オンライン時・Claude Codeが呼び出し） |
| `agent:openclaw` | OpenClaw（オフライン時・自律実行） |
| `agent:codex` | Codex CLI（特殊用途） |
| `agent:gemini` | Gemini CLI（特殊用途） |

**ステータス:**
| ラベル | 意味 |
|--------|------|
| `status:ready` | 実行可能な状態 |
| `status:in-progress` | 実行中 |
| `status:review` | PRレビュー待ち（Claude Codeが担当） |
| `status:cancelled` | 要件変更等によりキャンセル |

### Issue本文テンプレート

```markdown
## タスク概要
[何をするか]

## 詳細
[実装の詳細・注意事項]

## 参照
**Plan:** plans/plan_xxx.md
**要件参照:** requirements.md#[セクション番号]
```

---

## ワークフロー全体フロー

```
【Phase 1: Plan（人間 + Claude Code）】
  requirements.md を確認
    ↓
  plan_xxx.md を新規作成（実装方針・タスクリスト）
    ↓
  GitHub Issues を作成（agent:xxx + status:ready ラベル付き）

【Phase 2: Execution（自動）】

  [オンライン時]
  Claude Code
    → agent:copilot + status:ready のIssueを確認
    → Copilot CLI を直接呼び出して実装
    → commit → PR作成 → status:review に更新

  [オフライン時]
  OpenClaw (VPS)
    → agent:openclaw + status:ready のIssueを監視
    → 実装 → PR作成 → status:review に更新

【Phase 3: Review（Claude Code）】
  status:review のPRをレビュー
    → 承認 → merge → Issueクローズ
    → 修正依頼 → コメントしてstatus:readyに戻す
```

---

## 要件変更時の運用ルール

requirements.mdに変更が入った場合：

1. **古いPlanは変更しない**（イミュータブル）
2. **新しいPlanを作成**して変更に対応する
3. 進行中のPlanと衝突する場合、新しいPlanの「旧Planとの関係」セクションに記載する
4. キャンセルされたIssueには `status:cancelled` ラベルを付けてクローズする

```
requirements.md 変更
  ↓
plan_new.md 新規作成
  └ 旧Planとの関係 に衝突するタスクを明記
      ↓
  該当Issue → status:cancelled でクローズ
  新しいIssue → 新Planのタスクとして作成
```

---

## オンライン/オフラインの判断基準

- `agent:copilot` → 人間がPCの前にいるときのみ実行（Claude Codeが直接呼び出し）
- `agent:openclaw` → 人間がいなくても実行可能なタスクに割り当て
- 複雑な判断・設計変更が必要なタスクは `agent:copilot` または Claude Codeが直接対応
