# StockFlow — AGENTS.md

## Mission and scope
Build a responsive inventory and social-sharing application with Flutter for Web, Android and iOS. Spanish-first UI, localization-ready. StockFlow is a working name. Deliver MVP before optional features. Treat the client proposal and approved Stitch designs as requirements; resolve conflicts with the product owner.

## Proposed architecture (ADR required before implementation)
- Flutter stable and Dart, pinned with FVM; record actual toolchain versions.
- Feature-first modules with presentation, application/domain and data boundaries where justified. Prefer Riverpod or BLoC consistently, go_router, immutable models and dependency injection.
- Proposed MVP backend: Firebase Authentication, Cloud Firestore, Cloud Storage, Cloud Functions for privileged atomic operations, Hosting for web. Confirm plan, quotas, region and costs with owner before provisioning. Separate dev/staging/prod. No production credentials in source.
- Repository interfaces isolate SDKs; avoid unnecessary abstractions. Use responsive layouts rather than separate codebases. Native integrations must be behind capability-aware adapters.
- Suggested folders: lib/app, lib/core, lib/features/{auth,dashboard,products,inventory,categories,sharing,settings}; test/, integration_test/, functions/, docs/, firebase/ (if appropriate).

## Domain and data integrity
Every business-scoped record carries a business ID or lives under its business path. Memberships map authenticated UID to business and role. Deny access by default. Roles: owner/admin and operator; operators may manage authorized product and stock actions, never memberships or privileged settings. Define a permission matrix before coding.
- Business: id, name, locale, currency, timestamps.
- Product: id, businessId, name, description, categoryId, optional SKU and price in integer minor units, currency, photo references, stockOnHand, lowStockThreshold, active, timestamps. Do not expose private cost or exact stock in marketing by default.
- Category: id, businessId, name, active.
- Stock movement: id, businessId, productId, type (opening/in/out/adjustment), signed delta, reason, actorUid, operationId, server timestamp. History is append-only; corrections use compensating movements.
- Photos: private by default, business-scoped storage paths, content type and size constraints; validate actual file type server-side where applicable. Compress, strip unnecessary metadata, clean orphaned uploads safely; never expose secrets in links.
- Create product with opening movement; subsequent stock modifications must use authorized transactional server logic. Enforce nonnegative integer stock, idempotency and concurrency safety. Do not trust client-supplied actor, business or stock totals. No direct client writes to stock or movement history. Archive rather than delete products with movements.
- MVP online-first: show connection status, preserve unfinished form locally when safe, do not falsely confirm writes offline. Offline stock queue is a separate phase.

## UX and functional acceptance
- Responsive web sidebar/table or photo grid, mobile bottom navigation and prominent add-product action. Support 320/390/768/1024/1440 px, keyboard navigation, meaningful focus, accessible contrast, 200% text where practical, loading/empty/error states.
- Login/logout/reset password, dashboard counts and low-stock indicators, category CRUD, searchable inventory, product create/edit/archive with camera/gallery/file picker, image preview/removal, stock movements and history.
- Required product fields: name, description, initial quantity (integer >= 0), at least one photo for publish-ready state. Allow clearly labeled draft without photo; category and price optional. Validate fields and give actionable errors.
- Sharing preview: selected photo and editable caption (name, description, optional price), explicit confirmation. Mobile OS share sheet with supported attachments. Web capability detection for Web Share API file sharing, otherwise download image and copy caption separately. Target apps may ignore captions or attachments; provide copy/download fallback and never claim a post was published. No automatic posting, social credentials or private stock data. No guaranteed direct integration with Instagram/Facebook/TikTok. Test actual targets on real devices.
- Reports: movement history, filters, CSV export if approved within MVP; protect against spreadsheet formula injection. Avoid fake data outside demo fixtures.

## Agent orchestration
Coordinator (Claude Opus or designated lead): establish baseline, ADRs, API/data contracts, tasks, dependencies and worktrees. Implementation agents (Claude Sonnet/Codex or equivalent): A backend/security; B Flutter core/auth; C products/inventory; D photo/sharing; E responsive UI/QA automation. Assign disjoint file ownership; shared files require coordination. Independent QA reviewer for each agent, plus final integration reviewer. Do not assume agents can communicate directly: exchange written handoffs under docs/handoffs/ with exact branch, base SHA, head SHA, changes, test commands/results, blockers and ownership. Never edit another active worktree without permission.

## Delivery gates
1. Inspect repository and git status; do not overwrite user changes. Use feature branches/worktrees from agreed develop SHA. No force pushes, destructive git commands, deployments or merges without explicit authorization.
2. Agree data contracts and designs before parallel changes; deliver small focused commits only after independent QA approval of exact diff (or report uncommitted review status). Re-review changed commits.
3. Run formatter, flutter analyze, flutter test, integration tests and relevant backend emulator/rules tests. Build web release and Android debug; verify iOS build on macOS with appropriate signing when needed. Record exact versions, commands, SHA and failures; never claim unexecuted checks passed.
4. Required tests: auth/session, cross-business read/write/storage denial, role escalation denial, concurrent decrements, duplicate operation retry, invalid/negative stock, archive history, failed upload/retry, permissions denied, browser share unsupported, copy/download fallback, offline/error states, responsive ES layouts and accessibility. Test physical Android/iOS sharing and camera; browser Chrome/Safari where available.
5. Integration branch: merge approved commits in dependency order; independent regression QA at exact final SHA. PR to develop with test evidence and remaining risks; protected main release only after owner approval. Dev/staging smoke test first, backup/rollback plan before production.

## Documentation and release
Maintain README setup, .env.example without secrets, emulator seed data, architecture ADRs, permissions matrix, data model, deployment and rollback instructions, release notes. CI must gate analysis/tests/builds. Use authorized service accounts and secret stores. Keep logs free of credentials and sensitive data. Store review requirements and privacy policy are release prerequisites. Avoid committing generated builds or signing keys.

## Out of scope until approved
Public storefront, barcode scanner, AI captions, automatic social posting, payments/POS, multi-warehouse, offline stock writes, advanced reporting, subscription billing. Do not silently expand scope. Ask owner to approve branding, pricing, roles, backend budget and release accounts.
