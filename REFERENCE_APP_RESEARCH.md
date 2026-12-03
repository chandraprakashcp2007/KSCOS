# KSCOS Reference Product Research

**Research date:** 2026-11-30  
Research informs workflows only. KSCOS must keep its own identity and must not copy proprietary code, branding, or protected layouts.

| Product/project | Publicly documented patterns | Relevance to KSCOS | Constraints |
|---|---|---|---|
| [Transact Mobile Ordering](https://transactpulse.transactcampus.com/solutions/campus-commerce/transact-mobile-ordering) | Campus commerce combines mobile ordering with campus POS, shared products/pricing/reporting, meal-plan/campus-card/payment paths, order status/ready notifications, service throttling and analytics | Strong reference for one catalog/inventory and transaction model across counter and preorder; campus payment constraints and pickup throughput need first-class handling | Commercial service; study public feature descriptions only |
| [Grubhub Campus Dining](https://www.grubhub.com/about/campus) | Campus dining ordering integrates campus dining choices and pickup/order-ahead experience; campus-specific account/payment setup varies by institution | Emphasize clear shop selection, order-ahead boundary and pickup instructions. Avoid promising payment or cancellation capabilities not configured for KSCOS | Campus deployments differ; use institution documentation to understand local restrictions |
| [ElitaleRestro](https://github.com/elitale/restro) | Public restaurant platform covers POS, kitchen display, orders, recipes/inventory, GST billing, staff, analytics, QR self-order. Repository describes a Next.js/Postgres stack | Useful capability checklist: kitchen queue, inventory recipes, cashier role separation, audit/reporting, QR token verification | Repository is AGPL-3.0; do not copy/port code without license compliance |
| [Flutter Restaurant POS](https://github.com/dheyaai/restaurant-pos) | Flutter-based restaurant POS reference across orders, sales/inventory, receipt and offline/tablet experience | Compare Flutter interaction patterns and tablet-first counter operations | MIT as repository declares; inspect current license and implementation before reuse |
| [FloCafe](https://github.com/FreeOpenSourcePOS/FloCafe) | Electron/SQLite offline-first POS, hold/counter/delivery orders, modifiers, kitchen display, printing, role controls, backups and QR ticket lookup | Good resilience lessons: local-first counter operations, explicit sync/audit, role-aware front/back of house | Desktop-focused and MIT; not a Flutter mobile-campus implementation |
| [Mise](https://github.com/devShakib015/mise) | Open-source/self-hosted restaurant POS and kitchen/display/QR ordering scope | Additional comparison for self-hosted deployment and operational ownership | Verify repository license and maintenance before any reuse |

## Practical design implications

- Keep one authoritative menu/price/availability source and share its transaction boundary with counter sales.
- Separate order, payment, shop response and delivery states.
- Treat “ready” as an operational event that creates a notification; use signed/opaque server token and atomic shop-bound redemption for pickup.
- Use queue capacity/time-slot throttling when shops are busy instead of hiding accepted workload.
- Keep order pickup instructions visible and make failed/expired states actionable.
- Provide explicit connectivity and synchronization states; never equate a local draft with an accepted backend order.
- Tablet POS and student phone workflows have distinct layout constraints even when they share records.

Sources above are public product/repository pages. This is a feature-pattern comparison, not an endorsement or claim that KSCOS currently implements these capabilities.
