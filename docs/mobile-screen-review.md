# AutoBiz mobile screen review · 22 December 2026

I compared the signed-in website in staff mode with Flutter routes, screen implementations and dialogs. I inspected the dashboard, navigation, funding, settings, tutorials, Website Services and one site's application and marketplace menus. Menu entries establish visibility only. I did not switch roles, submit transactions, deploy changes or exercise every workflow on a device. Permissions and site-specific features may vary.

## Website features to consider for mobile

| Web area | Mobile coverage and next step |
| --- | --- |
| [Dashboard](https://autobiz.app/v/dashboard) | Home has balance, funding, site count and activity. Bank transfer details and copy are inside funding. Profile now shows explicit BVN and NIN states. Setup progress and the dashboard verification summary are missing. Use the server checklist before displaying a percentage. |
| [New Project](https://autobiz.app/v/new_project) and [All Project](https://autobiz.app/v/all_project) | No project creation or tracking route found. Start with a project list, status and details, then add creation. Connected websites cover a different task. |
| [Wallet](https://autobiz.app/v/wallet_trans) and [Manual Wallet History](https://autobiz.app/v/manual_wallet_history) | Activity and monthly archives cover ordinary history. Add a separate manual history view when its data source is confirmed. |
| [Fund Wallet](https://autobiz.app/v/fundwallet) | Instant funding has a mobile bank transfer flow. Cashback Withdrawal is missing. Verify eligibility, fees, confirmation and receipt behavior before enabling withdrawals. |
| [Website Services](https://autobiz.app/v/connect_website) | Deployment, hosting and marketplace are present. Site Logbook, Revert Deployment, Synchronize MTN Share Data Plans, Synchronize GuideLines and Reseller Management were visible for the inspected site and have no matching mobile actions. Buying MTN share count does not synchronize plans. Start with read-only logs. Check permissions per site before adding management actions. |
| Marketplace and support | Features, vendors, MTN share count, mobile apps, deals and bundles, session booking, new tickets and ticket lists have mobile equivalents. Individual availability and checkout rules need account-specific checks. |
| [Settings](https://autobiz.app/v/settings_page) and [KYC policy](https://autobiz.app/v/my_kyc_policy) | Profile editing and verification exist. Add the policy and account limits alongside verification status. |
| [Video Tutorials](https://autobiz.app/v/how_to) and [AutoBiz Manual](https://autobiz.app/v/autobiz_manual_guide) | Product videos exist. A searchable beginner, intermediate and advanced library and manual are missing. Support is a natural entry point. |
| Staff controls and Solo AI | No matching staff/admin switch, live mode toggle or Solo AI entry found. Confirm intended audiences and role checks before exposing controls. |

Recommended first release candidates are project tracking and creation, manual wallet history, KYC limits and the help library. The [earlier API audit](mobile-api-audit.md) also mentions transaction PIN, loan history and staff overrides. Recheck those separately before counting them as current member gaps.

## Flutter screen and dialog checklist

Rows marked retained were reviewed in source and keep their existing design. Updated rows describe local changes in this pass.

| Screen or flow | Review and remaining checks |
| --- | --- |
| Startup, route fallback and restricted access | Retained routing. Replace technical unknown-route text with a recovery action in a follow-up. Verify expired sessions and deep links. |
| Login, registration, forgot password and biometric prompt | Retained branded forms and native prompt. Check autofill, keyboard navigation and biometric cancellation on device. |
| Email code, recovery code and new password | Updated six flexible digit cells, email resend wrapping, heading sizing and password strength styling. Test real delivery and expiry separately. |
| Home, account menu and funding picker | Retained wallet card, shortcuts and recent activity. Consider adding a project shortcut once the flow exists. |
| Profile and editors | Added BVN and NIN status for explicit yes/no values only. Retained name, phone, street, birth date, location, security questions and referral editors. Check refresh after verification. |
| Identity verification and bank account generation | Updated back navigation, shared banner, bank challenge and account result presentation. Review successful, rejected and interrupted verification on a test account. |
| Member notifications, detail and clear confirmation | Updated cards, read state and empty view. Retained detail and confirmation behavior. Test long messages and delivery. |
| Restricted notification feed | Updated cards and timestamps. Check transitions between restricted and member sessions. |
| Sites, deployment confirmation, progress and result | Updated confirmation and error dialogs to scroll for long content. Retained site cards and deployment actions. Hosting opens Arena. The older standalone hosting screen has no active caller. |
| Activity, filters, archive and receipt | Updated monthly archive dialog spacing and scrolling. Retained date groups, money filters and receipt. Compare direction against known credits and debits on live data. |
| Support, new ticket, list, detail and FAQ | Retained drafts, search, status filters, attachments, replies, pending deletion confirmation and conditional FAQ access. Check failed uploads and status changes during deletion. |
| Marketplace website picker and Arena navigation | Retained domain search and category chooser. Check long domains and category discoverability with large text. |
| Features, trials, vendors, MTN share count and mobile apps | Retained right-aligned product actions with Buy now last. Check long product labels at increased text sizes. |
| Purchase History and details | Updated date, source and type filters, reset, status, price, source and readable dates. Unavailable balances are omitted and zero stays visible. Details open only when available. |
| Pay Small-Small, deals, bundles and bookings | Reviewed plan, offer and session panels. Shared catalog presentation updated. Check long installment terms and booking availability. |
| Hosting, deployment, maintenance and Arena tickets | Retained service flows. Verify capacity units and over-limit values against site data before adding usage charts. |
| Checkout, coupon, campaign, recovery and confirmation dialogs | Retained payment logic. Verify keyboard clearance, declined payments and retry behavior in a test environment. |
| Arena video | Retained playback and retry. Check unsupported embeds and long titles on both platforms. |

## Verification scope

Static analysis and headless Flutter tests cover local behavior. Added checks for missing versus zero balances, purchase details, profile verification states and both six-digit forms at 320 logical pixels. The checklist is a source review with targeted widget coverage. Device rendering, live money movement, staff permissions and backend parity remain separate checks.
