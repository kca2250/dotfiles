---
name: create-stg-pr
description: Use when hmcomm-inc/omron-pf-app の dev1 を staging へ上げる昇格PR（release(staging): [M/D 本番リリース] …）を作る・本文を直すとき。Notion「保守運用管理 / リリースノート」のページURL（REL-NN）を引数に `/create-stg-pr <URL>` で起動。「STGに上げるPR作って」「昇格PR」「リリースノートとPRを合わせて」等でも使う。
---

# staging 昇格PRの作成（リリースノート起点）

リリースノート（REL-NN）の 2章「対象のタスク」を正として、dev1 → staging の昇格PRを作る。PR本文は `template.md` の形で書く（完成例は 11/26 リリースの #2669）。

**このスキルで PR をマージしない。** 作成・ブランチ更新・本文修正までで止め、マージは加藤さんの依頼を待つ（「マージして」と言われるまで `gh pr merge` を打たない）。

## 手順

1. **リリースノートを読む**（Notion fetch）
   - プロパティ：リリース日・ID（REL-NN）・対象タスク
   - 2章の表（No.・タスク・区分）と 4章の日程。2章とプロパティの「対象タスク」の件数が違えば、先に加藤さんへ伝える
   - 各タスクページ：タスクID（TASK-NNN）・実装PR・承認欄（No.3 詳細仕様レビュー）・受入確認ページのURL
   - 既存の昇格PRがあれば、その本文の対応表と比べて**増えた・減った No.** を控え、報告に必ず書く

2. **PRを突き合わせる**（必ずコマンドで確かめる。推測で書かない）
   ```bash
   git fetch -q origin
   git log --oneline --no-merges origin/staging..origin/dev1          # staging に無い変更
   gh pr list --state all --search "TASK-NNN" --json number,title,state,baseRefName
   gh pr list -R hmcomm-inc/omron-pf-infra --state all --limit 15 --json number,title,state,baseRefName
   gh pr list --base staging --state open                             # 既存の昇格PR
   ```
   - タスクのPRは 3 か所から探す：タスクページの「実装PR」、`git log origin/staging..origin/dev1 --grep TASK-NNN`、PR検索（昇格PR自身もヒットするので除く）。「実装PR」が空でもPRがあることがある
   - 2章の各 No. を「アプリの dev1 にマージ済み／未マージ（dev1 に入っていない）／インフラのリポジトリ／PR未作成」に仕分ける
   - staging..dev1 にあって 2章に無いPR（テストだけ・取り消し・ほかのリリース分）を拾う。テスト以外の変更が混ざっていたら止めて加藤さんに確認する
   - `-- '*migrations*'` で DB のマイグレーションを数える

3. **ブランチを決める**
   - **既存の昇格PRがある**：それを更新する（新しく作らない）
     - head が `dev1` なら、dev1 に入った分は自動で載る。本文だけ直す
     - head が `release/stg-YYYYMMDD` なら、そのブランチに dev1 を取り込む（`git merge-tree --write-tree origin/release/stg-… origin/dev1` で衝突が無いことを先に確かめる）。staging から作り直さない
   - **新しく作る**：`git merge-tree --write-tree origin/staging origin/dev1` で試し、衝突が無ければ dev1 から直接出す。衝突するなら `release/stg-YYYYMMDD`（リリース日）を作り、staging を取り込んで dev1 側を採る
   - ブランチの作業はスクラッチパッドの worktree で行い、`git diff origin/dev1 HEAD` が空であることを確かめてから push。終わったら worktree を消す
   - コミットメッセージは `-F ファイル` で渡す（heredoc はハングする）

4. **本文を書く**（`template.md` の見出し・順番どおり）
   - 「変わる動き」の「今」欄は、変更前のコードか消えた行（`gh pr diff`）で確かめてから書く
   - 各PRの説明は、元PRの「どう変わるか」の表から取る
   - 「dev1 での確認結果」は `gh run list --branch dev1`（CI・Deploy AWS）と、各タスクの「テスト・検証」ページの結果から取る。確かめていない結果は書かない
   - 「承知しておく落ちるテスト」は、その後に直すPRが入っていないか `git log` で確かめてから残す
   - 見本（template.md）のコミットのハッシュ・ファイル数・日付・ケースIDはすべてそのリリースのものに置き換える

5. **作る・直す**
   - タイトル：`release(staging): [M/D 本番リリース] <要約>（TASK-NNN・…）ほか、テストのみ N 件`。N は「リリースノートに載らない変更」の表のPR数（取り消しも含める）
   - `gh pr create --base staging --body-file …`（既存なら `gh pr edit`）。本文はファイルで渡す
   - 反映後に `gh pr view --json files` の変更ファイルと、本文に挙げたPRの変更ファイルの和集合が一致することを確かめる

6. **報告**：対応表、前回から増えた・減った No.、含めなかった No. とその理由、マージ前に残っていること。マージはしない
   - リリースノート本体（3章の内容など）とタスクページが食い違っていたら、直さずに報告だけする（Notion は依頼が無い限り書き換えない）

## 本文のルール

| 見出し | 書くこと |
|---|---|
| 概要 | リリース日・REL-NN のリンク・含む No. の範囲・件数（うちテストのみ・取り消しが何件か）を 2 文で |
| リリースノート（REL-NN）の対象 | 2章の全 No. の対応表。「この PR に含む」は含むなら ✅、含まないなら `-`。表の下に含まない理由を 1 文 |
| ### この PR で変わる動き | `REL-NN / 場面 / 今 / 変更後` の表。1 No. に場面が複数あれば行を分ける |
| リリースノートに載らない変更 | 対応表に出てこないPRだけ。冒頭に「動きは変わりません。」 |
| DB のマイグレーション | フォルダ名と何を足す・変えるか。無ければ見出しごと消す |
| ブランチの作り方 | release ブランチを作ったときだけ。衝突の理由と採った側、中身が dev1 のどのコミットと同じか |
| dev1 での確認結果 | CI・Deploy AWS・dev1 での自動テストの結果を 3 行程度 |
| マージ前の確認 | 未承認の No.3、dev1 での確認の残り、承知しておく落ちるテストなどをチェック欄で |
| 昇格後の確認（staging） | Deploy AWS（RunTask・ECS・Amplify）と、各タスクの受入確認ページへのリンクを 1 行で |

- 同じPRの説明は 1 か所だけに書く（対応表 → 変わる動き → 載らない変更 で重ねない）
- 言葉は日常語で。「開発案件整理 No.NN」とリリースノートの「No.N」は書き分ける
- 対応表の「この PR に含む」に GitHub のチェックボックス `[x]` は使えない（表の中では文字のまま出る）。✅ を使う

## よくある間違い

| 間違い | 正しく |
|---|---|
| 昇格PRを作った後に dev1 へ入ったPRを入れ忘れる | 作る直前と、本文を直すたびに `staging..dev1` を取り直す |
| 本文の「未マージ」「実行中」が古いまま | 書き換えるたびに `gh pr view` と `gh run list --branch dev1` で取り直す |
| 2章にあるのに PR が見つからない No. を「含む」にする | 見つからなければ「未作成」と書いて `-` |
| ほかのリリース分の変更が混ざっていることに気づかない | 和集合の照合（手順5）で過不足ゼロを確かめる |
| 依頼が無いのにマージする | しない。staging・main への昇格PRはすべて同じ |
