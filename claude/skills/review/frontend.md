# フロントエンド（React/Next.js）追加チェック

SKILL.md の Step 2 に加えて確認する。🔴=Must Fix 候補、🟡=Should Fix 候補、🟢=Suggestion 候補。

### 🔴 バグ・セキュリティ（必須）
- ロジックエラー、無限ループ、null/undefinedアクセス
- XSS脆弱性、dangerouslySetInnerHTMLの不適切な使用
- 機密情報のハードコード、環境変数の露出

### 🟡 Reactベストプラクティス
- コンポーネントの単一責任（大きすぎないか）
- 不要な再レンダリング（useCallback/useMemo/React.memo の適切な使用）
- useEffectの依存配列の正確性
- 状態のリフトアップ/コロケーション（適切な位置に状態があるか）
- key propの適切な設定（配列のindex使用を避ける）

### 🟡 Next.js ベストプラクティス
- Server Component / Client Componentの適切な選択
- 'use client' の必要性と配置
- next/image, next/link の活用
- データフェッチ戦略（SSG/SSR/ISR）の妥当性

### 🟢 コード品質
- DRY原則（重複コードがないか）
- 適切な型定義（any型の回避）
- エラーハンドリング（try-catch、Error Boundary）
- ローディング/エラー/空状態の考慮

## 指摘しないこと

- ESLint/Prettierで検出できるスタイルの問題
- 好みレベルの命名・構成の提案
- 過度な最適化の提案
