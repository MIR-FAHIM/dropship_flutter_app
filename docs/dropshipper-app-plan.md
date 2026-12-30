# Dropshipper app plan

The website's dropshipper panel (`/app/...`) is the reference. Each phase is
usable on its own. A page that is not ready yet opens on the website.

## Done
- Login, register, forgot password
- Bottom tabs, menu, notifications bell, balance, language, activity report
- Homepage
- Profile, contact, withdrawal accounts, change password
- App update, invalid token, inactive account

## Phase 1: Products (built; landing page still opens the website)
- All Products: search, categories, more products while scrolling
- Weekly Top Products, All Categories, products of one category
- Favourite Products
- Product Leaderboard
- Product details: photos, price, stock, variants, videos, description, social
  captions, customer Q&A, save photos to the phone, share

## Phase 2: Cart and placing an order (built; the fraud check is not on the website checkout either)
- Quick Order: selling price, profit, quantity, variant
- Cart: change, note, remove
- Checkout: customer, delivery area and charge, advance payment, fraud check
- Order success

## Phase 3: Orders (built)
- Order list: status tabs, search, dates
- Order details, invoice, notes, advance payment
- Track order

## Phase 4: Money (built)
- Withdraw request and history
- Payments, profit payouts and invoices
- Sales & Profit

## Phase 5: Help and learning (built)
- Notifications page, notice board
- Support tickets
- Take Care form and progress
- Sales guideline, learning videos, general questions

## Phase 6: Growth (built)
- My Team, Passive Income
- All Store and products of one store
- Product sourcing request, Facebook content
- Hire Experts, My Hires, Marketer partnership

## Phase 7: Own shop and connections (built)
- My Store: profile, product pages, store orders
- Facebook pages: connect, post a product, post history
- My Website (API), Get Ecommerce Website, Claude AI

## Phase 8: Release (app side built; the rest is in release-guide.md and needs the owner)
- Push notifications that open the right page
- Facebook connect comes back into the app by itself (App Links: a file on the website and the release key)
- Small screens (320 wide) checked with fake data; real phones and slow internet still to do
- Release signing, Play Store listing, first release in App Updates

## Every phase
1. Read the website page and its API; keep the same rules and texts.
2. GetX: binding, controller, model, repository, view.
3. Same activity codes as the website, for the admin report.
4. Loading, empty, failed and no-internet states.
5. Tests with fake data, analyze, debug build, screenshots.
