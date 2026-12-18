# Claude Code スキル

各ディレクトリが1スキル（`<name>/SKILL.md`）。`setup.sh` がスキル単位で `~/.claude/skills/<name>` にシンボリックリンクする。
`~/.claude/skills/` には Herdr・Orca・claude.ai 同期のスキルも同居するため、ディレクトリ丸ごとのリンクにはしない。

## 共通

| スキル | 用途 |
|---|---|
| plan | 実装前の計画・ステップ設計 |
| implement | 機能追加・バグ修正 |
| investigate | 原因・実装状態の調査（修正しない） |
| test | テストコードの作成 |
| fix-types | 型・lint エラーの修正 |
| review | コードレビュー（FE/BE の追加観点は `frontend.md` / `backend.md`） |
| second-opinion | サブエージェントによる独立レビュー |
| design-check | デザインと実装 UI の差分確認 |
| db-migrate | スキーマ変更・マイグレーション |
| seed-data | seed・ダミーデータ |
| commit / pr | コミット・PR 作成 |
| file-conventions | 他スキルから参照する出力ルール（直接は呼ばない） |

## omron-pf-app 専用

| スキル | 用途 |
|---|---|
| create-stg-pr | dev1 → staging 昇格 PR の作成 |
