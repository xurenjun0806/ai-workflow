#!/bin/bash
# plan_xxx.md のタスクリストから GitHub Issues を一括作成するスクリプト
# 使い方: ./scripts/create-issues.sh plans/plan_xxx.md

set -e

PLAN_FILE="$1"

if [ -z "$PLAN_FILE" ] || [ ! -f "$PLAN_FILE" ]; then
  echo "使い方: $0 <plan_file>"
  echo "例:     $0 plans/plan_auth.md"
  exit 1
fi

PLAN_NAME=$(basename "$PLAN_FILE" .md)
REQUIREMENTS_REF=$(grep "^\\*\\*要件参照:\\*\\*" "$PLAN_FILE" | head -1 | sed 's/\*\*要件参照:\*\* //')

echo "Plan: $PLAN_FILE"
echo "Creating issues..."
echo ""

# タスクリストを抽出 ( - [ ] タスク名 <!-- agent:xxx --> )
grep -n "^- \[ \]" "$PLAN_FILE" | while IFS= read -r line; do
  TASK_TITLE=$(echo "$line" | sed 's/^[0-9]*:- \[ \] //' | sed 's/ *<!--.*-->//')
  AGENT=$(echo "$line" | grep -o 'agent:[a-z]*' | head -1)

  if [ -z "$AGENT" ]; then
    AGENT="agent:copilot"
  fi

  BODY="## タスク概要

${TASK_TITLE}

## 詳細

[実装の詳細・注意事項]

## 完了条件

- [ ] 動作確認済み

## 参照

**Plan:** ${PLAN_FILE}
**要件参照:** ${REQUIREMENTS_REF}"

  ISSUE_URL=$(gh issue create \
    --title "$TASK_TITLE" \
    --body "$BODY" \
    --label "${AGENT},status:ready")

  echo "  Created: $TASK_TITLE"
  echo "    Label: $AGENT"
  echo "    URL:   $ISSUE_URL"
  echo ""
done

echo "Done! Issues created from $PLAN_FILE"
