# Claude Code スキル

各ディレクトリが1スキル（`<name>/SKILL.md`）。`setup.sh` がスキル単位で `~/.claude/skills/<name>`（Claude Code）と `~/.codex/skills/<name>`（Codex）にシンボリックリンクする。
スキル置き場には Herdr・Orca・claude.ai 同期のスキルも同居するため、ディレクトリ丸ごとのリンクにはしない。

両方から読まれるので、特定の環境だけで通じる書き方（Claude Code のツール名など）は使わない。引数は `$ARGUMENTS` で受け取り、置き換わらない環境ではユーザーの依頼文から読み取るよう注記する。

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
| fill-implement-plan-page | タスクの「設計・実装」ページ（③ 技術・📋 実装計画・✅ 実績） |
| fill-test-page | タスクの「テスト・検証」ページ（テストケースの点検・台帳の修正・検証結果） |
| fill-acceptance-check-page | タスクの「受入確認」ページ（オムロン向けの操作手順・OKの基準・確認結果） |
| omron-page-rules | 上の3つが参照する共通ルール（直接は呼ばない） |
