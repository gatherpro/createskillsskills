---
name: create-skill
description: Create a new Claude Code skill interactively. Use this when the user wants to create a new skill, automate a workflow, or add custom functionality to Claude Code.
---

# Create Skill - スキル作成ウィザード

新しいClaude Codeスキルを対話的に作成します。

## ワークフロー

### Step 1: 情報収集

ユーザーに以下を質問（AskUserQuestionツールを使用）:

1. **スキル名**: 英数字とハイフンのみ（例: `my-awesome-skill`）
2. **説明**: スキルが何をするか（日本語OK）
3. **タイプ**:
   - `simple` - SKILL.mdのみ（プロンプトベース）
   - `scripted` - 補助スクリプト付き（Bash連携）
   - `multi-agent` - 複数AI/ペイン連携（tmux使用）

### Step 2: ディレクトリ作成

```bash
~/.claude/skills/create-skill/scripts/init-skill.sh "SKILL_NAME" "TYPE"
```

### Step 3: SKILL.md生成

ユーザーの要件に基づいてSKILL.mdを生成:

```markdown
---
name: {skill_name}
description: {description}
---

# {Skill Title}

## 概要
{ユーザーの要件を元に記述}

## ワークフロー
{タイプに応じたワークフローを生成}

## 使用例
{具体的な使用例}
```

### Step 4: スクリプト生成（scriptedまたはmulti-agentの場合）

必要に応じて以下を生成:
- `scripts/main.sh` - メイン処理
- `scripts/helper.sh` - ヘルパー関数

### Step 5: 確認とテスト

1. 生成されたファイルを表示
2. ユーザーに確認を求める
3. 必要なら修正

## テンプレート

### Simple（プロンプトのみ）
```markdown
---
name: {name}
description: {desc}
---

# {Name}

{ユーザーへの指示をここに}
```

### Scripted（スクリプト付き）
```markdown
---
name: {name}
description: {desc}
---

# {Name}

## 実行方法
\`\`\`bash
~/.claude/skills/{name}/scripts/main.sh [args]
\`\`\`
```

### Multi-Agent（tmux連携）
```markdown
---
name: {name}
description: {desc}
---

# {Name}

## 前提条件
- tmuxセッション内で実行

## ワークフロー
1. ペイン分割: `scripts/manager.sh setup`
2. 送信: `scripts/manager.sh send "prompt"`
3. 取得: `scripts/manager.sh capture`
4. 終了: `scripts/manager.sh cleanup`
```

## 出力先

```
~/.claude/skills/{skill-name}/
├── SKILL.md
├── scripts/
│   └── (生成されたスクリプト)
└── references/
    └── (参考資料があれば)
```

## 注意事項

- スキル名は英数字とハイフンのみ
- 既存スキルと重複しないよう確認
- スクリプトには実行権限を付与（chmod +x）
- 作成後、Claude Codeを再起動すると認識される
