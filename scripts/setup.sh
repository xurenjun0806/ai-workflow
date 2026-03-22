#!/bin/bash
# 新リポジトリの初期セットアップスクリプト
# 実行前提: gh コマンドが認証済みであること

set -e

REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)
if [ -z "$REPO" ]; then
  echo "Error: GitHubリポジトリが見つかりません。gh auth login を確認してください。"
  exit 1
fi

echo "Setting up labels for: $REPO"

# 既存のデフォルトラベルを削除（任意）
# gh label list --json name -q '.[].name' | xargs -I{} gh label delete "{}" --yes

# labels.yml からラベルを作成
LABELS_FILE="$(dirname "$0")/../.github/labels.yml"

if ! command -v python3 &>/dev/null; then
  echo "Error: python3 が必要です。"
  exit 1
fi

python3 - <<'EOF'
import subprocess, re, sys

with open(".github/labels.yml") as f:
    content = f.read()

blocks = re.findall(
    r'- name:\s*"([^"]+)"\s*\n\s*color:\s*"([^"]+)"\s*\n\s*description:\s*"([^"]+)"',
    content
)

for name, color, description in blocks:
    result = subprocess.run(
        ["gh", "label", "create", name, "--color", color, "--description", description, "--force"],
        capture_output=True, text=True
    )
    if result.returncode == 0:
        print(f"  Created: {name}")
    else:
        print(f"  Failed:  {name} - {result.stderr.strip()}")
EOF

echo ""
echo "Setup complete!"
echo "次のステップ: requirements.md を編集してプロジェクトの要件を記述してください。"
