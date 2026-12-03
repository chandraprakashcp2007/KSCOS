# KSCOS Remaining Work — Dependency Order

**Updated:** 2026-12-01  
This list follows the current source and verification state. It does not authorize production mutation.

## P0 — restore and establish a trustworthy transaction boundary

1. **Restore access to existing Supabase project.** Check Resume in the dashboard for ref `xollllnwzjyavxwlvvxf`; if unavailable, recover via Supabase dashboard/support. Preserve the project and data.
2. **Read-only remote audit after recovery.** Compare migration history with the three local migrations. Inspect live schema, Auth settings, RLS, triggers/RPCs, Storage and Realtime before applying SQL.
3. **Validate schema/RPC transaction behavior.** Confirm student identity and role checks, shop/member authorization, server-authoritative item prices and availability, concurrency, idempotency, rejection reason, and status transitions using non-production test accounts/data.
4. **Finish catalog source integration for operations.** Student home/shop detail and campus-wide search now consume shop-scoped cached repository results with server/cache/fixture labeling; shop detail handles remote errors with retry. Owner/POS/admin still use a legacy synchronous provider with fixture fallback. Move these consumers to shop-scoped async reads and enable mutations only where an authorized server contract exists.
5. **Complete inventory consistency.** Owner catalog edits and availability must persist. Reservation/decrement must be transactional for online and counter orders; prove no negative stock under concurrent orders.
6. **Close privilege boundaries.** Verify route guard plus RLS/RPC permissions for student, employee, shop owner, delivery partner, and central admin; ensure client role selection cannot grant backend capability.
7. **Define payment state system before taking money.** No configured gateway is evidenced. Keep order status separate; integrate server-side signed callbacks, idempotency, reconciliation and refunds only with provider credentials and review.

## P1 — connect primary campus operations

8. **Order lifecycle and pickup remote verification.** The local migration and manual token redemption UI now define authenticated, shop-bound, one-time redemption with audit trail. Apply only after read-only schema/migration review, then test authorization, expiry and concurrent duplicate redemption. Camera scanning remains unavailable.
9. **Persistent notifications.** Wire notification table to recipient-scoped listing/read APIs, unique event keys, retries, navigation, and optional FCM delivery only after configuration.
10. **Server expiry/reminders.** Add idempotent database scheduler/worker; no expiry can rely on app timers alone.
11. **POS shared records.** Send counter orders through the same inventory/sales boundary; persist payment method, receipt/order number and reconciliation.
12. **Xerox live verification and operations.** Student history/detail, assigned-shop owner queue/search/status filters, typed lifecycle, event history, pending cancellation and private short-lived document links are implemented locally and tested. Verify `20261203_xerox_jobs.sql`, upload/download access, transition/cancellation RPCs, RLS and cleanup against the restored project. No live job or Storage operation is verified.
13. **Delivery.** Local assignment repository, partner workflow UI, student tracking and owner assignment actions now exist, with an RPC adapter and an unexecuted SQL migration. Checkout does not create delivery orders; verify migration/RLS/RPCs after Supabase recovery, then connect a real delivery checkout and partner approval/code notification. GPS and push remain unavailable.
14. **Checkout address/delivery.** Current checkout flow is pickup-oriented and no saved address is included in order RPC. Define serviceability/contact behavior before schema and UI changes.
15. **Offline/reconnect reliability.** Persistent cart, shop-keyed catalog cache and durable pending-order queue with idempotency, bounded foreground retry and connectivity/auth-triggered sync are implemented locally. Add/test reconciliation for uncertain server timeouts and consider a background worker only with a safe lifecycle design. Preserve the unconfirmed state until the server returns a receipt.

## P2 — resilience, release and service readiness

16. **Realtime and polling.** Current tracking/owner screens poll; there is no verified subscription/reconnect path. Test fallback with stale state and bounded lifecycle.
17. **Android release readiness.** Replace debug signing with protected release signing configuration. Inspect merged manifest and set explicit min/target SDK after deciding target policy.
18. **Operational safeguards.** Add database backup/recovery procedure, production logging/redaction, error reporting, app links/recovery redirect, and device smoke tests.
19. **Web deployment.** Configure public build-time backend URL/key and redirects only after project recovery; review responsive behavior and production host routing.
20. **Accessibility and offline UX.** Verify screen-reader labels, reduced motion, dynamic text and slow-network retry across actual workflows.

## P3 — enhancements after the essential product works

21. **AI assistant:** keep scripted helper honestly labeled until a licensed model is selected and secured behind a backend; use authorized current KSCOS data retrieval. Do not train on private user data.
22. **Recommendations:** build a transparent availability-aware baseline first and evaluate using consented campus data.
23. **Localization and voice:** add only after translation and speech services work end to end.

## Next phase

The single best next phase is **restore Supabase access, then perform a read-only schema/migration/RLS comparison**. Review and apply the local pickup lifecycle migration only after confirming the live schema. Remote verification gates safe order, inventory, account, delivery and notification work. No client feature should be labeled live before that gate.

## Completed local development support

- Owner-only local demo entry, seeded workspace, demo order/catalog/stock/POS mutations, logout reset, and release-mode denial are implemented and locally tested. POS now rejects demo sales that exceed stock. This does not unblock real owner authentication, backend integration, inventory transactions, or production workflows.
- Student home explicitly reports that live queue/preparation estimates and notification delivery are unavailable; no fake rush counts or queue times are shown. Live queue feed remains unimplemented.

## Xerox/catalog/offline checkpoint — 2026-11-30

- Student Xerox history/detail and the assigned-shop owner queue are repository-connected. Queue search/status filtering and student cancellation use repository/server RPC paths; status changes are shown after validated server responses. Remote RPC, RLS and private Storage behavior remain unverified.
- Shop-isolated catalog caching and stale-data labels are integrated into student home and shop detail. Local cache tests cover restart, isolation, corrupt data and offline fallback.
- Checkout has a persistent pending-order queue with stable idempotency keys, bounded foreground retries, authenticated-user scoping and explicit queued/unconfirmed state. It does not use a background worker and only becomes completed after a server receipt.
- Verification: 22 focused tests passed; full suite 106 passed; `flutter analyze` clean; debug APK build and `git diff --check` passed.
- No remote migrations were applied. Exact blocker remains access to the existing Supabase project to inspect and verify its schema, RLS, RPC and Storage configuration.

