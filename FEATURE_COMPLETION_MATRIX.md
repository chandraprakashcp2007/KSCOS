# KSCOS Feature Completion Matrix

**As of:** 2026-12-01  
**Status meanings:** COMPLETE AND VERIFIED; IMPLEMENTED BUT UNVERIFIED; PARTIALLY IMPLEMENTED; NOT IMPLEMENTED; BLOCKED.

“Verified” in this matrix means local automated/build evidence unless explicitly identified as remote. No live Supabase workflow is verified.

| Feature / weight | Existing implementation | Verification evidence | Status | Missing functionality / dependencies | Priority |
|---|---|---|---|---|---|
| Build and code baseline (8) | Flutter/Riverpod app; Android and Web targets | Flutter doctor; pub get; analyze; tests; prior APK/Web builds | COMPLETE AND VERIFIED (local) | Production signing, current Web/build rerun only if source changes; iOS toolchain | P1 |
| Auth and profile (10) | Supabase Auth signup accepts syntactically valid email domains without a college allowlist; client submits no role; server profile role, profile and photo Storage code | Password/email validation and auth-session/routing tests; no remote project access | IMPLEMENTED BUT UNVERIFIED | Verify email confirmation, server student-role provisioning, stable ID, profile RLS/Storage, recovery callback and cross-device session on restored backend | P0 |
| Marketplace and shop-controlled menu availability (10) | Student home, shop detail and campus search consume the shop-scoped cached catalog repository; legacy synchronous catalog provider remains fixture-backed in owner/POS/admin consumers | Catalog cache/search tests; no remote catalog or RLS test | PARTIALLY IMPLEMENTED | Migrate operational consumers to the async shop-scoped source; verify remote shop availability/prices, failure/cache behavior, and shop isolation | P0 |
| Cart and checkout/order submission (12) | Single-shop cart persisted locally with shop/options/idempotency key; startup restore guarded against stale overwrites; typed authenticated order submission | Persistence/retry/corruption tests; 84 full-suite tests pass; analyze/build pass; live RPC unverified | IMPLEMENTED BUT UNVERIFIED | Verify server RPC/schema/price/stock/coupon and stable retry; add shop/catalog cache and durable server outbox; checkout contact/address | P0 |
| Shop order lifecycle (13) | Local migrations and repository RPCs for shop-scoped decision/status; owner reads assigned shop | Local tests/build only; no DB access | IMPLEMENTED BUT UNVERIFIED | Remote RLS/authorization/race/idempotency, response deadline scheduler, persisted transition history, pickup completion | P0 |
| Student history/tracking (7) | Student-owned order query and 15-second polling; no fabricated seeded order | Widget tests verify no fake order/QR; no backend query possible | IMPLEMENTED BUT UNVERIFIED | Live ownership/RLS, event timeline, notification/reconnect behavior, actual pickup verification | P1 |
| Notifications (7) | Local Riverpod event list and SQL notification schema/RLS intent | UI/local test only | PARTIALLY IMPLEMENTED | Persistent per-recipient center, read/unread backend, dedupe, pagination, push token/function, shop/staff/delivery routing | P1 |
| Shop owner inventory/catalog (10) | Owner dashboard, assigned shop context, catalog tab and SQL menu table | UI test only | PARTIALLY IMPLEMENTED | Provider-backed products/availability/prices, atomic stock, categories, staff permissions, remote persistence | P0 |
| POS/counter billing (5) | Counter screen with local cart and receipt preview | Screen renders in all-modules test | PARTIALLY IMPLEMENTED | Shared inventory/order transaction, payment records, receipt persistence, sales and refunds | P1 |
| QR pickup (5) | 256-bit token rotation, expiry, ready-only student QR, manual shop token entry, row-locked one-time redemption and audit SQL | Workflow policy tests pass; SQL/live RPC not executed | IMPLEMENTED BUT UNVERIFIED | Apply and verify migration/RLS against the existing project; camera scanner is not integrated | P1 |
| Delivery partner (5) | Partner/assignment models, local repository, Supabase RPC adapter, owner assignment actions, partner accept/decline/pickup/code-confirmed delivery, student tracking | Local delivery repository tests; full suite, analyze and debug APK pass; SQL and remote service unverified | PARTIALLY IMPLEMENTED | Checkout does not create delivery orders; apply/verify assignment migration and real role/shop authorization; partner profile approval and delivery-code notification flow need backend verification; GPS/push unavailable | P1 |
| Central administration (4) | Admin dashboard UI | Widget render test only | PARTIALLY IMPLEMENTED | Server-side admin capability/RLS, persistent shop/coupon actions, audit and reports | P0 |
| Xerox workflow (4) | PDF picker/validation, typed job request/receipt, private Storage adapter, server-priced idempotent RPC contract, student history/detail, shop-scoped owner queue/search/status filters, event history, cancellation and short-lived private links | Repository and widget tests; full suite 106 passes; analyze/build pass; SQL, Storage and RPC remain remotely unverified | PARTIALLY IMPLEMENTED | Migration unexecuted; verify private upload/download, RLS, transition RPCs and cleanup against the restored project | P1 |
| AI and recommendations (2) | Scripted campus intent helper with disclaimers | Widget test exercises scripted Xerox answer | PARTIALLY IMPLEMENTED | Provider/backend, grounded current data, multilingual model, no fabricated dynamic answers; voice absent | P3 |
| Offline/reconnect (5) | Persistent cart; shop-isolated catalog cache with stale/fixture labeling; durable idempotent pending-order queue with bounded foreground retry and authenticated-user scoping | Cache/queue persistence, corruption, restart, duplicate, retry, concurrency and failure tests; full suite 106 passes; no background sync or live backend proof | PARTIALLY IMPLEMENTED | Add conflict reconciliation/background policy only where safe; verify server idempotency and uncertain-timeout recovery against the restored project | P1 |

## Completion calculation

Weighted coverage estimate: **41.0%**.

For each row, multiply its weight by an evidence factor:
- COMPLETE AND VERIFIED: 1.00
- IMPLEMENTED BUT UNVERIFIED: 0.50
- PARTIALLY IMPLEMENTED: 0.25
- NOT IMPLEMENTED or BLOCKED: 0.00

Calculation from the table: 8 + 5 + 2.5 + 6 + 6.5 + 1.75 + 2.5 + 1.25 + 2.5 + 1.25 + 1 + 1 + 0.5 + 1.25 = **41.0 points out of 100**.

This is a conservative weighted workflow coverage index, not a claim that 38.5% of code or screens are built. Local test/build quality is counted separately from live backend verification. Weights emphasize ordering, authorization, inventory and owner workflows; categories are not inferred from file presence.

## Unweighted development tooling

| Capability | Status | Evidence / boundary |
|---|---|---|
| Local owner demo workspace | COMPLETE AND VERIFIED locally | Explicit compile-time opt-in; disabled by default and denied in release mode. Seeded catalog/orders/stock and in-memory POS/order edits reset on logout. Tests verify dashboard entry and that SupabaseAuthService remains unauthenticated. This is developer tooling, not production owner functionality, so it does not increase the 38.5% production workflow index. |

## 2026-12-01 order lifecycle and pickup pass update

- Added tested client transition guards, delivery assignment ownership/state rules, and refund-state validation. These are UI guardrails; server authorization remains authoritative.
- Student tracking shows the server-issued QR pass only for ready, unexpired, unredeemed orders. Students can request cancellation only while the backend reports a pending response; the server RPC enforces the rule.
- Owner pickup UI accepts a token manually and calls an atomic shop-scoped server RPC. Camera scanning is not integrated. The local SQL rotates active legacy tokens, records status/redemption audit events, rejects duplicate/expired/wrong-shop tokens, and records pickup completion. It has not been applied or run against PostgreSQL.
- Shop queue reads omit pickup tokens; the dedicated redemption RPC is the only owner-side verification path.
- Evidence: focused order tests passed (11); full `flutter test` passed (90); `flutter analyze` clean; debug APK built. Live Supabase behavior remains unverified.
- Score at this historical checkpoint: **39.75/100**. QR moved from partial to implemented-but-unverified (5-point weight at 0.50 evidence factor). Order, cancellation, inventory and delivery live workflows remain backend-gated.

## 2026-12-02 delivery and Xerox local implementation checkpoint

- Completion score: **41.0/100**, with delivery at partial (5 × 0.25) because checkout does not yet create delivery orders and the SQL/RPC path is not remotely verified.
- Local delivery assignment workflow is covered by ten repository tests, including reuse of the same assignment identity when a cancelled delivery is reopened. Owner, partner and student views are repository-connected, but backend authority remains unverified.
- Xerox has real local PDF selection and metadata validation. File storage, submission, order history and owner processing are still disconnected.
- Full suite: 80 passed; `flutter analyze`: clean; debug APK build: passed.

## 2026-11-30 accuracy and demo inventory correction

- Student home no longer labels hard-coded queue times and Xerox job counts as realtime. It now states that live queue/preparation estimates are unavailable; a widget test asserts no sample rush figures are shown.
- The notification action now says delivery is not connected instead of implying there are no current notifications.
- Local demo POS now rejects an entire sale when any requested quantity is invalid or exceeds available demo stock; stock and revenue remain unchanged on rejection.
- Verification: `flutter test test/all_modules_test.dart` passed (10); `flutter analyze` passed; `flutter test` passed (51).
- Student cart now rejects unavailable products and quantities outside 1–99, and applies quantity edits to one selected option line. Tests verify invalid mutations are rejected without changing cart state.
- Added typed student order request/receipt validation, connected checkout to the typed RPC request, and prevented configured catalog errors/empty results from silently showing fixtures. Added a test that typed requests cannot create offline orders. These paths remain live-backend unverified.
- The regular POS route no longer reports an unpersisted transaction as complete. Its demo path remains local only.
- Workflow score at that historical checkpoint was **38.5/100**. Checkout transactions, inventory reservation, and order-history isolation still depend on the unavailable live backend.

## Xerox history, catalog cache, and pending-order checkpoint — 2026-11-30

- Student Xerox history/detail and assigned-shop owner queue are connected to repository reads; owner search/status filters and status actions are included. Tests cover student history, empty state, owner access and cross-shop denial.
- Xerox status transitions, event parsing and pending cancellation are typed; client status is refreshed only after server RPC confirmation. Migration and live Storage/RPC/RLS remain unverified.
- Catalog cache is persisted by shop, validated on restore, and integrated into student home/shop detail with explicit stale or fixture labels.
- Checkout now retains failed submissions in a durable idempotent queue, with bounded foreground retry and a connectivity/auth supervisor. A queued order is clearly unconfirmed and only a server receipt completes it; no background sync is claimed.
- Verification: focused tests passed (22); full suite passed (106); `flutter analyze` clean; debug APK build passed; `git diff --check` passed.
- Weighted score remains **41.0/100** because the new local UI/storage and mocks do not verify remote authorization, pricing, Storage or transaction behavior.

