# Task: Admin "Orders" screen in the Flutter app (mirror of resellerbrain.com/admin-panel/orders)

You are working in the Flutter app at `F:\flutter_projects\dropship_flutter_app`. This folder
is **not a git repository**: read every file before editing it, change only what this task
needs, and don't reformat unrelated code.

Goal: make the existing module `lib/app/modules/admin_panel/order_admin/` a complete, polished
mobile version of the web admin Orders page. It must use the **same API and the same rules** as
the web page; don't invent new endpoints or business logic.

**Out of scope:**
- invoicing (vendor settlement invoice, dropshipper payout invoice)
- bulk selection: no checkboxes, no floating action bar

**Reference (read-only):**
- Web page: `F:\react_projects\dropship_web_frontend\src\pages\admin_panel\orders\AdminOrders.jsx`
- Payment column: `PaymentProgressCell.jsx` in the same folder
- Filters: `OrderListFilters.jsx`
- API: `F:\laravel_projects\dropship_api`; the list is `OrderController::allOrders`, the payment stages are in `app/Service/OrderPaymentProgressService.php`

---

## 0. Start by auditing what exists

The module already has:
- binding / controller / model / repository / view
- `payment_progress` parsing
- status chips, payment stage dropdown, date range, vendor and dropshipper **ID** filters
- debounced search, pagination
- an advance badge, a courier issue badge, an item preview

Read all of it first, then work through the checklist in section 6. **Keep the GetX
module pattern** (binding / controller / model / repository / view) and the existing
`APIManager`, `ApiClient.baseUrl` and `AuthService` token. Fix and extend; don't rewrite
working parts.

---

## 1. API contract (live API: `ApiClient.baseUrl` = `https://apidropship.resellerbrain.com/public/`)

Every request sends `Authorization: Bearer <token>` and `Accept: application/json`.

### List: `GET api/orders/all/orders`

Query params. Send only the ones that are set. All filtering happens on the server, so
`total` and the page counts always match what's shown.

| Param | Meaning |
|---|---|
| `page`, `per_page` | 20 / 50 / 100 (server caps at 100) |
| `status` | order status id, from the status chips |
| `payment_stage` | `not_delivered`, `carrybee_pending`, `dropshipper_pending`, `supplier_pending`, `completed`, `returning` |
| `vendor_id` | supplier |
| `dropshipper_id` | dropshipper |
| `date_from`, `date_to` | `YYYY-MM-DD`, Bangladesh days |
| `search` | order number, customer name/phone, dropshipper name/phone/email, vendor shop name |
| `cancelled` | omit = cancelled orders (status 7) are excluded; `only` = only cancelled; `include` = all |

Response: `data` is a Laravel paginator: `{ data: [...orders], current_page, last_page, per_page, total, from, to }`.

Order fields used by the screen:
- `id`, `order_number`, `created_at` (UTC ISO; show in Asia/Dhaka), `total`, `payment_status`
- `status: {id, name}`
- `customer_name`, `customer_phone`
- `user: {id, name, phone, completed_order_count}`: the dropshipper
- `vendor: {id, shop_name}`
- `items: [{id, product_id, product_name, qty, shop: {id, shop_name}, product: {primary_image: {file_name, external_link}}}]`
  - Image URL: `external_link` if present, otherwise `https://apidropship.resellerbrain.com/storage/app/public/<file_name>`
  - Fall back to a placeholder icon when the image fails.
- `has_consignment`, `is_carrybee_paid`
- `delivery_information: {consignment_id, issue_flag, issue_reason, needs_review, review_reason}`
- Advance: `advance_amount`, `advance_status` (`none` / `pending` / `submitted` / `approved` / `rejected`), `advance_payment_method`, `advance_admin_note`, `advance_transaction`, `advance_refund_transaction`
- `payment_progress`, see section 3

### Status counts: `GET api/orders/status-summary`
Returns `[{id, name, orders_count}]`. These counts are **global**: they ignore the other filters.

### Change status: `POST api/orders/update/status/{id}`
- Sent as **multipart / form fields**: `status_id`, optional `note`, `changed_by` (current user id), `override_reason`, `completion_confirmed=1`.
- Errors come back as `{status: 'failed', message, errors: {code}}`.
- If `errors.code == 'override_required'`, ask the admin for a reason in a dialog, then retry with `override_reason`. Any other error: show the `message`.
- Setting **Completed (9)** needs the completion checklist. For this task, don't set 9 from the list: open the order details screen instead (the existing `order_details_admin` route).

### Pickers
- Suppliers: `GET api/vendors/list` returns vendors with `id, shop_name, owner_name, user{name, phone}`. The response may be `data` or `data.data`; handle both.
- Dropshippers: `GET api/users/dropshippers?search=<term>&per_page=20` (paginated; `data.data`).

### Optional (only if time allows): manual CarryBee payment
`POST api/delivery-companies/carrybee/manual-order-payment/{id}` with `{action: 'mark_paid'|'reset', invoice_id?, disbursed_to?: 'vendor'|'platform', note?}`.
It's opened by tapping the CarryBee step. Admin-only; confirm before sending.

---

## 2. Order status ids

1 Pending, 2 Assigned To Vendor, 3 Vendor Is Ready, 4 Shipped, 5 Out for Delivery,
6 Delivered, 7 Cancelled, 8 Returned, 9 Completed, 10 Carrybee Paid, 11 Lost / Damaged,
12 Return in Transit, 13 Partially Delivered.

The main list never shows Cancelled (7). In the status chips, **Cancelled** must not filter
the list; it opens a separate "Cancelled orders" view: the same screen and filters with
`cancelled=only`, a different title, no status chips and no payment stage filter. The
"All" chip count is the sum of all statuses **except** 7.

---

## 3. Payment column, now a card section: `payment_progress`

```
payment_progress: {
  stage: cancelled | returning | not_delivered | carrybee_pending | both_pending
       | dropshipper_pending | supplier_pending | completed,
  carrybee:    { applicable, paid, invoice_id, paid_to: 'vendor'|'platform'|null, paid_at },
  dropshipper: { applicable, paid, amount, paid_at },
  supplier:    { applicable, paid, amount, direction: 'we_pay'|'we_receive', paid_at }
}
```

Show **one main status pill** plus **three step chips**, `CarryBee → Dropshipper → Supplier`:

| stage | Pill label | Colour |
|---|---|---|
| cancelled | Cancelled | red; hide the steps |
| returning | Returning | grey |
| not_delivered | Not delivered | grey |
| carrybee_pending | CarryBee pending | amber |
| both_pending | Dropshipper + Supplier pending | amber |
| dropshipper_pending | Dropshipper pending | amber |
| supplier_pending | Supplier pending | amber |
| completed | ✓ Completed | light green fill, dark green text |

- **Step chip states:**
  - done = green ✓
  - pending = grey ○
  - not applicable = dashed grey "–"; for the CarryBee step it reads "No courier"
- When CarryBee has paid, show a small line: `<invoice_id> · Paid to <vendor|platform> account`.
- When `supplier.direction == 'we_receive'` and the supplier step isn't paid, show "We will get from supplier" in amber.
- **Amounts only on long-press or tap** (a tooltip or small bottom sheet), never on the card itself:
  - "Dropshipper profit ৳238.70 paid · 17 Nov 2026, 12:12"
  - "We will get ৳700.00 from the supplier"
- **Currency:** ৳ with Bangladeshi grouping.
- **No white text anywhere:** the owner asked for dark text on light fills only.

**Payment stage filter** (dropdown or bottom sheet): All, Not delivered, CarryBee pending,
Dropshipper pending, Supplier pending, Completed, Returning. Sent as `payment_stage`.

---

## 4. Screen layout (mobile-first)

1. **App bar:** title "Orders", or "Cancelled orders" in that view. Total count below it: "Showing 41–60 of 230 orders".
2. **Search field** (debounced 400 ms; server search) with a clear button.
3. **Filter row**, horizontally scrollable chips, each opening a bottom sheet:
   - **Supplier:** a searchable list of vendors by shop name, owner, phone or id. Not a raw ID text box.
   - **Dropshipper:** searchable, using `users/dropshippers?search=`. Show name and phone.
   - **Date:** presets (Today, Yesterday, Last 7 days, This month, Last month) plus a custom from/to. Dates are Bangladesh dates.
   - **Payment stage**
4. **Active filter chips** with ✕ to clear each one, and "Clear all".
5. **Status chips** (horizontal scroll): All (count), then each status with its count. Cancelled opens the cancelled view.
6. **Order cards**, one per order:
   - Header: order number, a 🔒 icon when it has a consignment, the date/time (Dhaka), and the status pill.
   - Customer name and phone. Tapping the phone opens the dialer.
   - Dropshipper:
     - name and phone, with a WhatsApp action
     - the completed-order count badge: green when > 5, red when ≤ 5, grey when unknown
     - tapping the name should eventually open the dropshipper details screen; for now just show it
   - Items: thumbnail, name, supplier shop name, qty. Show up to 2 items, then "+N more".
   - Total in ৳, plus the advance badge:
     - No advance
     - Pending verification
     - Advance approved ৳X · method
     - Rejected
     - Released / refunded
   - Payment section from section 3.
   - Courier issue badge when `delivery_information.issue_flag` or `needs_review` is set, with the reason.
   - Status: a compact "Change status" action that opens a bottom sheet of statuses. Follow the rules in section 1: override reason; Completed goes to the details screen.
   - Tapping the card opens the order details (existing `order_details_admin` route, with the order id).
7. **Pagination:** bottom bar with Previous / Page X of Y / Next and a per-page picker (20 / 50 / 100). Pull-to-refresh reloads the current page. Changing any filter goes back to page 1.
8. **States:**
   - loading: a shimmer list
   - empty: a message, plus "Clear filters" when filters are on
   - error: the message and a Retry button
9. **Keep state when coming back:** returning from order details must restore the same page, filters, search and scroll position. Don't reload page 1 on back.

**Text:** English throughout. Dates like `17 Nov 2026, 3:47 PM` in Asia/Dhaka. Money like `৳1,130.00`.

---

## 5. Engineering rules

- **Request ordering:** ignore stale responses (keep the existing `_requestGeneration` idea). Debounce search. Cancel or ignore old requests when filters change quickly.
- **Parse defensively:** nulls, numbers sent as strings, `data` vs `data.data`. Never crash on a missing field.
- Keep the repository free of UI code. The controller holds all state as Rx values. The view stays stateless where it can.
- Reuse the app's existing theme, ScreenUtil sizing and common widgets in `lib/app/common`.
- Don't call new API endpoints beyond those listed here.
- Run `flutter analyze` and fix new warnings. Also run any existing tests.

---

## 6. Checklist: done means all of these

- [ ] All filters are sent to the server, and the "Showing x–y of z" count matches.
- [ ] Supplier and dropshipper filters are **searchable pickers**, not ID text boxes.
- [ ] Date presets plus a custom range.
- [ ] Status chips with global counts. Cancelled opens the cancelled view (`cancelled=only`).
- [ ] Payment progress section exactly as in section 3; amounts only on tap or long-press; no white text.
- [ ] Change status from the card, with override-reason handling. Completed goes to the details screen.
- [ ] Tap the card → order details. Back keeps the page, filters and scroll.
- [ ] Call or WhatsApp the customer and the dropshipper (`url_launcher`; WhatsApp `https://wa.me/88<01XXXXXXXXX>`).
- [ ] Per page 20 / 50 / 100, pagination, pull-to-refresh, shimmer, empty and error states.
- [ ] No invoicing, no bulk selection.
- [ ] `flutter analyze` is clean for the touched files.

When you finish, report:
- which checklist items are done
- any API response fields that didn't match this document
- anything you skipped and why
