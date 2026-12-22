# AutoBiz mobile functionality audit

22 December 2026 · Flutter working tree at 1f46a0a · /Users/gg/Sites/autobizlive working tree at 16a39c5a4

## Local wallet and marketplace update

Home and Activity use the wallet ledger's `movement` field for transaction direction. Deploy the updated `includes/core_classes/class.wallettransaction.php` for recent, current and archived history. On older responses the app recognizes explicit direction labels and negative amounts. Ambiguous amounts and zero values appear without a sign. Search and direction filters apply to loaded pages.

Deploy the PHP changes before releasing the app. The new commands require `autobizapp_mobile.php`, `class.au_mobile_website.php`, `class.wallettransaction.php`, `class.au_mobile_arena.php` and `class.mobile_purchase_request.php`. Keep the earlier web archive fix in `class.security.php`. Recovery uses the existing `mobile_purchase_requests` table. No new migration is required.

Activity → Archive uses `get_archived_wallet_history` for a single month. The server checks archive access and limits results to the signed-in member. A missing monthly archive is distinct from a month with no matching records. Amount filtering and pagination apply on the server. Text search covers loaded rows. Current returns to active history. Manual and loan records remain separate.

Individual feature, vendor and mobile app purchases use `purchase_catalog_item`. The app saves a reference before submitting. After an interruption, use Check status in Arena to query `get_payment_request`. A confirmed result can be recovered without charging again. If the server never stored a final result, keep the request pending and provide the reference to support for reconciliation. Bundles retain Resume Purchase.

## Earlier live staff website review and profile update

I checked the signed-in AutoBiz staff dashboard and its linked pages in Chrome. No live profile changes, OTP requests, purchases or wallet transactions were submitted. The PHP tests use local fixtures. This review covers one staff account and the AutoBiz project.

### Profile

The app uses `get_profile` with `profile_view=member`. Deploy the local `class.au_mobile_user.php` update to advertise `member_edit` and handle `update_member_profile`. Older servers retain name editing. The new command accepts changed fields only and calls the same `user::save_profile_settings` as the website. The form uses member street, phone, date of birth, first and last name, country, state, city, recovery questions, discovery source and site tour status. Email is read-only. Recovery answers are write-only. The website's separate transaction PIN tab is outside this change.

### Phase 1

| Area | Evidence and limits |
|---|---|
| Identity and bank accounts | The dashboard showed BVN and NIN status and a dedicated transfer account. The account was already issued. Flutter fixtures and the mobile KYC handler cover provider-specific OTP, expiry, multiple accounts and invalid or empty responses. No live issuance or OTP delivery was tested. |
| Marketplace | Website Services exposes Marketplace. The booking section is called Book A Session. The app and PHP handlers use confirmation totals for paid catalog items, support subscriptions and invoice payments. Tests use simulated purchases. |
| Bundles and VAT | Deals And Bundles showed zero bundles for this project. The PHP list computes payable total using configured VAT. The app submits that total and treats recovery separately. No live price comparison was possible. |
| History | Auto Wallet History has start and end dates. Flutter and SQLite fixtures exercise paging and date boundaries. Manual, archived and loan records have separate web pages. The mobile history query covers the active wallet table. |

### Phase 2

| Area | Evidence and limits |
|---|---|
| Interrupted payments | The stored reference and status lookup cover MTN Share, hosting, capacity add-ons, installments, support subscriptions and invoices. The purchase-request test checks repeated requests with the same reference. Catalog purchases and bundles are outside this shared recovery path. |
| Authentication | The shared Flutter interceptor reads the session bearer token. Static request credentials were removed from this path. Browser pages cannot verify mobile authentication headers. |
| Notifications | Restricted push-only sessions use a separate feed. Local tests cover member inbox separation, deduplication and role-specific token updates. Staff mode in the web UI alone does not identify a push-only session. Actual device delivery and token rotation require a device test. |
| Tickets | Create Ticket requires a category. The six local web options match Flutter. The app preselects General while the web form starts with a placeholder. |
| Hosting | The web project offers hosting plans and capacity add-ons. Flutter routes hosting to Arena. The web project displayed Staff Override for an over-capacity renewal. The mobile quote and purchase handlers block a failed capacity check and offer no staff override. No permission changes were made. |

### Verification

Dart analysis passed along with 54 Flutter tests and five PHP suites covering the member profile, Arena endpoints, purchase requests, wallet history and website authorization. The profile PHP fixture uses the website save method against SQLite. The remaining sections record the earlier local audit and its historical findings.

## Implementation update

The findings below document the original comparison. The following changes have since been made locally in the Flutter project and PHP backend.

- KYC accepts empty success arrays, uses the configured BVN or NIN option and records completed verification. The account screen negotiates OTP support, handles expiry and retries, accepts list and numbered-map responses, and updates wallet details after confirmation. It accepts ten-digit account numbers and excludes all-zero placeholders.
- Marketplace items, plans, invoices and bundles submit the quoted total. Zero-cost bundle recovery is distinct. The hosting route opens Arena.
- Payment status checks use references stored in secure storage for a member and domain. The app offers a manual check and blocks a second payment for the same action until the result is known. Coverage includes MTN Share, hosting, capacity, installments, support plan subscriptions and invoices. The PHP status lookup marks saved final failures as resolved.
- History requests opt in with `supports_pagination`. Older clients retain their 50-row response. The query covers the active wallet table. It does not combine historical archive tables. Activity search still operates on loaded results.
- Restricted accounts open the server feed. Member inboxes are separated by account, and refreshed push tokens use the corresponding role endpoint. Old unscoped notification history is not assigned to a user. Static request credentials and KYC request logging were removed. Ticket creation sends the selected category.
- Local checks passed for all 46 Flutter tests, Dart analysis, and four PHP suites covering Arena, wallet history, website guards and payment requests. The navigation tests follow the current Sites and Activity routes.

Before rollout, deploy the PHP changes with the mobile update. Check the hosting environment for dependencies on the former static credentials and retire them if active. Validate OTP delivery, real gateway responses, notification delivery and payment recovery on staging. No production actions were taken. Optional product additions in the coverage table remain separate.

## Scope and confidence

Flutter targets POST https://autobiz.app/autobizapp_mobile.php through lib/data/api_client.dart:9, lib/data/rest_client.dart:65 and the public website and Arena repositories. The local PHP entry point at autobizapp_mobile.php:47–105 routes by process and cmd. The comparison uses that allowlist. Other mobile gateways and web-only admin functions are outside scope. PHP module references below use includes/autobiz_mobile/class.au_mobile_NAME.php. Core references use includes/core_classes/class.NAME.php.

This is a local contract and screen-path review with isolated tests. No deployed version, live account, OTP delivery, gateway, wallet debit or deployment was tested. A matching command name establishes routing only.

## Fix before redesign

### 1. Account generation can display fabricated payment details

The dashboard opens KYC and then account generation (lib/dashboard_screen/view/dashboard_screen.dart:2516 and lib/complete_kyc/view/complete_kyc_screen.dart:172). PHP kyc:258–336 can return a successful challenge with otp_required, gateway and expires_at. The follow-up is verify_account_otp with gateway and otp. Normal success returns a list of accounts. The Dart model expects a map keyed by "0" and "1" (lib/generate_account/presentation/model/generate_account_number_response.dart:42,85–90). Its notifier treats status alone as completion. The view at lib/generate_account/view/generate_account_number.dart:77–115 substitutes 0000000000 and AutoBiz Bank and marks generation complete.

Isolated Dart fixtures reproduced a successful challenge with no account and type errors for a list and an empty list. Remove all invented bank details. Handle challenge, verified accounts, empty result and failure separately. Preserve already generated accounts during a partial challenge. Only show real account details and refresh the dashboard after verification. Test expiry, an incorrect code, multiple accounts and the older keyed response. Remove identity number and full request logging from lib/complete_kyc/view/complete_kyc_screen.dart:111,127,133.

### 2. Paid Arena items fail on confirmation

lib/arena/view/widgets/arena_catalog.dart:474–481,510–527 displays total_amount from get_quote but sends only item identifiers, expected_amount and coupon_code with purchase_item. PHP arena:1170–1197 also requires total_amount for paid features, vendors and mobile apps. The rejection is “Refresh the catalog to confirm the total to pay.” Free activation is exempt. Send the exact displayed total alongside the pre-discount base. If either changes, require a fresh confirmation. test/arena_screen_test.dart:330–340,470–478 currently accepts and asserts the incomplete request. Add a rejecting mock and test discounted, VAT-inclusive, free and stale quotes.

### 3. Support subscriptions and invoice payments omit the confirmed amount

lib/arena/view/widgets/arena_services.dart:630–651,672–705 supplies identifiers and idempotency tokens but omits expected_total on both pay_invoice and subscribe_plan. PHP arena_booking:110–121,243–254,318–347 checks this before payment. The isolated PHP validator returned “Refresh and confirm the current amount.” for both missing-field examples and accepted 107.50 with the field present. Use the invoice total_amount, or the session type / apply_coupon response total_amount, for both display and expected_total. Avoid recomputing VAT from new_amount. Keep the existing token on retries.

### 4. Bundle checkout confirms the wrong amount

lib/arena/view/widgets/arena_catalog.dart:295–301,556–575 displays and submits price. Core arena_deals:716–722,740–759,878–879 returns payable_total including VAT and checks against the inclusive price. A VAT-bearing bundle can be rejected as changed. A recovery row can show the old charge even though the additional charge is zero. Use payable_total for bundles, preserve zero, show “Resume purchase” for recovery_pending and disable payment if the total is missing. Keep amount_to_pay for individual deals.

## Reliability and account behavior

| Priority | Finding and evidence | Required behavior |
|---|---|---|
| High | Arena retries reuse fields while the dialog remains open (lib/arena/view/arena_section_screen.dart:179–213). There is no get_payment_request call or durable pending-payment record. PHP arena:567,608–613 and autobizapp.md §10.2 explain why MTN Share cannot be recovered from purchase history. | Persist the original reference per user, domain and action before sending eligible payments. Reconcile after interruption. Distinguish processing, charged but unresolved, fulfilled and reversed. Never start a fresh payment automatically. |
| High | Login can return is_restricted_push_only with a valid key for staff or team members (PHP auth:156–165,218–230,755–780). lib/login_screen/presentation/notifier/login_screen_notifier.dart:17–51 and lib/login_screen/view/login_screen.dart:38,108 route successful sessions to the dashboard. Arena explicitly refuses these roles. | Decide whether the app supports these accounts. Route them to a feed-only view or explain the limitation before entering the workspace. Cover biometric restoration too. Device OTP commands are V2-only (auth:1612), so do not assume they work on this gateway. |
| High | lib/core/interceptor/header_interceptor.dart:52–63,119–132 embeds a fixed session cookie and system bearer value. The local gateway routes auth separately from member requests. | Verify any upstream dependency in staging, remove static session material, use per-user credentials for protected calls and retire embedded credentials if active. Do not copy credential values into logs or tests. |
| Medium | lib/transaction_screen/presentation/notifier/get_history_notifier.dart:24–25 asks for page 1 with 20 rows. PHP website:600–610 forwards only filterData. Core wallettransaction:1001–1061 defaults to page 1 with 50 rows. The screen merges five recent rows and searches locally (lib/transaction_screen/view/transaction_screen.dart:98–150). | Forward validated page and length, return pagination metadata, add load-more and stable ordering. Test more than 50 transactions. For timestamp columns, date-only BETWEEN can exclude the final day after midnight. Use an exclusive next-day bound and test the last evening. Normalize beneficiary versus purpose for recent rows. |
| Medium | lib/main.dart:24–30 only logs background notifications. lib/notification/notification_notifier.dart:9–10,62–66 uses one local key. lib/services/notification_service.dart:159–175,241–246 has a placeholder token update. | Store eligible background messages, deduplicate, scope the inbox to the active account, clear or switch it on logout, and verify refreshed-token registration. Check feed eligibility before integrating get_push_feed and clear_push_feed. |
| Medium | PHP ticket:220–222 defaults an omitted ticket_category to general. lib/tickets/presentation/create_ticket/create_ticket_request.dart:24–31 omits it. | Offer supported categories if routing by category is intended. Verify list, details and attachments after submission. |

## Coverage and product decisions

| Backend process | App coverage and remaining decisions |
|---|---|
| au_mobile_auth | Username login, registration, email verification, resend, forgot and change password are represented. Biometrics reuse a stored session with refresh_data. Separate account roles and notification handling as above. |
| au_mobile_user | refresh_data is wired. Profile editing, referral views, wallet payment URL and payment confirmation commands are additional backend options. Confirm which are enabled for hub owners before adding screens. |
| au_mobile_website | Connected sites, deployments, current unit rate, contact info, location lists, public pages, FAQ, brand, hosting and wallet history have app code. The older purchase_mtn_share_count has an Arena replacement. The separate /hosting route (lib/main.dart:73–79) still uses the older purchase_hosting path (lib/hosting_screen/view/hosting_screen.dart:779). No active named caller was found. Consolidate on the quoted Arena path before exposing another hosting entry. |
| au_mobile_kyc | process_kyc and process_account_number are wired. OTP completion is missing. Identity configuration, result, history and linking commands need product review. The form sends bvn_or_nin for both choices. |
| au_mobile_ticket / au_mobile_support | All five ticket actions have request code. Separate chat configuration, history, messaging and media upload are absent. Treat chat as a product option. |
| au_mobile_arena | Campaign, summary, marketplace, ownership, trials, MTN Share, purchase history, hosting, extensions, capacity, maintenance and installments are represented. get_quote handles catalog coupons. Resolve payment gaps above. |
| au_mobile_arena_deals / au_mobile_arena_booking | Deals, bundles, requests, negotiations, booking, attachments, comments, renewal and invoices have client calls. Correct checkout fields above. |
| au_mobile_transaction_pin / au_mobile_security / au_mobile_vending | No direct client flows found. Verify platform flags, role eligibility and whether the hub-owner app should include PIN management, device controls or consumer vending. Gateway availability alone does not imply a missing requirement. |

## Verification and release checks

- Local PHP tests passed in tests/au_mobile_arena_endpoints_smoke.php and tests/au_mobile_website_guards_smoke.php. These use stand-ins for services.
- Flutter ran test/api_client_test.dart, test/password_recovery_test.dart, test/arena_hosting_renewal_test.dart, test/arena_screen_test.dart and test/widget_test.dart. 17 passed and 2 failed. One expects “First site” while the card prefers first.example (lib/website_screen/view/website_screen.dart:364–368). The other expects “Website information” at sign-in while the entry is in Sites (same file:84–87). Decide the desired placement and label before updating tests. Neither failure establishes a backend outage.
- Next, add request and response fixtures shared across the PHP and Flutter tests. Prioritize the four checkout/account findings and recovery after termination. Use a staging account for OTP and payment verification, then exercise role changes and wallet paging before UI acceptance.
