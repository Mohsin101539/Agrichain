# 🌾 AgriChain Flutter App — Full Project Prompt
### For Use in Anycoding AI / Cursor / Windsurf / Antigravity

---

## 🎯 PROJECT OVERVIEW

Build a **production-grade Flutter mobile application** called **AgriChain** — a Farm-to-Export agricultural supply chain platform for Bangladesh. The app connects Farmers → Retailers → Exporters → Importers through a beautifully designed, role-based multi-portal experience. The UI must be premium, eye-catching, psychologically optimized for trust and conversion, and feel like a ৳10 crore funded startup app — not a student project.

**Platform Target:** Android (primary), iOS (secondary)
**Design Language:** Custom design system — NOT Material 3 defaults. Think Grab + Agora + a Bangladeshi green soul.
**State Management:** Riverpod (flutter_riverpod)
**Navigation:** GoRouter
**Data:** All mock data from the provided `mockdata.js` converted to Dart model classes (no backend needed — pure local state for now)

---

## 🎨 DESIGN SYSTEM (Apply Globally)

### Color Palette
```dart
// Primary brand
const kGreen        = Color(0xFF2D9E5F);   // Farmer — emerald
const kGreenLight   = Color(0xFFE8F8EF);
const kBlue         = Color(0xFF1A6B9A);   // Retailer — ocean
const kBlueLight    = Color(0xFFE6F2FA);
const kPurple       = Color(0xFF7B4FBE);   // Exporter — royal
const kPurpleLight  = Color(0xFFF2ECFC);
const kRose         = Color(0xFFBE4F4F);   // Importer — crimson
const kRoseLight    = Color(0xFFFCECEC);
const kAmber        = Color(0xFFBE894F);   // Admin — gold
const kAmberLight   = Color(0xFFFCF4E8);

// Neutrals
const kBg           = Color(0xFFF6F8FA);   // App background
const kSurface      = Color(0xFFFFFFFF);
const kBorder       = Color(0xFFE2E8F0);
const kTextPrimary  = Color(0xFF1A202C);
const kTextSecondary= Color(0xFF718096);
const kTextMuted    = Color(0xFFA0AEC0);
```

### Typography
- **Font:** `Inter` (Google Fonts) — weight 400, 500, 600, 700, 800
- Headlines: 24–32px, weight 700–800, letter spacing -0.5
- Body: 14–16px, weight 400–500
- Labels/Captions: 11–12px, weight 600, letter spacing 0.5, UPPERCASE for badges

### Spacing System
Use an 8pt grid: 4, 8, 12, 16, 20, 24, 32, 48

### Elevation & Shadows
```dart
// Card shadow — soft and premium
BoxShadow(color: Color(0x0A000000), blurRadius: 20, offset: Offset(0, 4))
BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 1))
```

### Border Radius
- Cards: 16px
- Buttons: 12px
- Chips/Badges: 100px (fully rounded)
- Bottom sheets: 24px top corners
- Input fields: 12px

### Animation Principles
- Use `flutter_animate` package throughout
- Staggered list entries: fade + slide up, 60ms delay between items
- Page transitions: shared element + fade
- Button press: scale 0.96 → 1.0 with 120ms
- Loading: shimmer placeholders (shimmer package)
- Numbers/stats: count-up animation on first render

---

## 📁 PROJECT STRUCTURE

```
lib/
├── main.dart
├── app.dart                        # MaterialApp + GoRouter setup
├── core/
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── constants/
│   │   └── app_constants.dart
│   └── utils/
│       ├── formatters.dart
│       └── extensions.dart
├── data/
│   ├── models/
│   │   ├── portal_model.dart
│   │   ├── farmer_product_model.dart
│   │   ├── order_model.dart
│   │   ├── retailer_stock_model.dart
│   │   ├── exporter_order_model.dart
│   │   ├── admin_user_model.dart
│   │   ├── market_price_model.dart
│   │   ├── dispute_model.dart
│   │   └── connect_profile_model.dart   # NEW FEATURE
│   └── mock/
│       ├── mock_data.dart               # All mockdata.js converted
│       └── mock_connect_data.dart       # NEW FEATURE mock data
├── providers/
│   ├── portal_provider.dart
│   ├── farmer_provider.dart
│   ├── retailer_provider.dart
│   ├── exporter_provider.dart
│   ├── importer_provider.dart
│   ├── admin_provider.dart
│   └── connect_provider.dart           # NEW FEATURE
├── features/
│   ├── splash/
│   ├── role_select/
│   ├── farmer/
│   │   ├── dashboard/
│   │   ├── products/
│   │   ├── orders/
│   │   ├── market/
│   │   ├── earnings/
│   │   └── connect/                    # NEW FEATURE
│   ├── retailer/
│   │   ├── dashboard/
│   │   ├── inventory/
│   │   ├── buying/
│   │   ├── selling/
│   │   └── connect/                    # NEW FEATURE
│   ├── exporter/
│   │   ├── dashboard/
│   │   ├── procurement/
│   │   ├── export_ops/
│   │   ├── finance/
│   │   └── connect/                    # NEW FEATURE
│   ├── importer/
│   │   ├── dashboard/
│   │   ├── sourcing/
│   │   ├── documents/
│   │   └── connect/                    # NEW FEATURE
│   └── admin/
│       ├── dashboard/
│       ├── users/
│       ├── orders/
│       └── finance/
└── shared/
    ├── widgets/
    │   ├── agri_app_bar.dart
    │   ├── agri_card.dart
    │   ├── agri_badge.dart
    │   ├── agri_button.dart
    │   ├── agri_stat_card.dart
    │   ├── agri_bottom_nav.dart
    │   ├── agri_shimmer.dart
    │   ├── connect_profile_card.dart    # NEW FEATURE
    │   ├── market_price_ticker.dart
    │   └── status_chip.dart
    └── animations/
        └── stagger_list.dart
```

---

## 📦 DEPENDENCIES (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State & Navigation
  flutter_riverpod: ^2.5.1
  go_router: ^13.2.0
  
  # UI & Design
  google_fonts: ^6.2.1
  flutter_animate: ^4.5.0
  shimmer: ^3.0.0
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.10+1
  lottie: ^3.1.0
  
  # Charts
  fl_chart: ^0.67.0
  
  # Utils
  intl: ^0.19.0
  gap: ^3.0.1
  
  # Feedback
  haptic_feedback: ^0.5.1+1
```

---

## 🚀 SCREEN-BY-SCREEN SPECIFICATION

---

### 1. SPLASH SCREEN (`/splash`)

**Visual:** Full-screen gradient `kGreen → #1a5c38`. Centered animated AgriChain logo (wheat + chain icon SVG). Logo drops in from top with spring physics. Tagline `"Connecting Bangladesh's Fields to the World"` fades in 800ms after logo. Auto-navigates to Role Select after 2.5s.

**Psychological cue:** Green = trust + nature. Premium animation = credibility signal.

---

### 2. ROLE SELECTION SCREEN (`/select-role`)

**Layout:** Light background `kBg`. Top: AgriChain wordmark + tagline. Center: vertical list of 5 role cards. Bottom: subtle "Powered by AgriChain 2025" text.

**Each Role Card:**
- Full-width card, 80px height
- Left: colored circular emoji container (48px, role color bg)
- Center: role name (16px, 700 weight) + description (13px, muted)
- Right: animated arrow icon
- On tap: scale pulse + navigate to that portal's dashboard
- Staggered entrance animation: cards slide up with 80ms delay each

**Cards order:** 🌾 Farmer, 🏪 Retailer, 💼 Exporter, 🌍 Importer, ⚙️ Admin

---

### 3. 🌾 FARMER PORTAL

#### 3a. Farmer Dashboard (`/farmer/dashboard`)

**Header:**
- Custom app bar with: left = greeting `"নমস্কার, Karim 👋"`, right = notification bell + avatar
- Below header: horizontal scrollable stats row

**Stats Row (4 cards, horizontally scrollable):**
- Total Earned: `৳27,000` (green)
- Active Listings: `3`
- Pending Orders: `1`
- This Month: `৳8,500`

Each stat card: 120×90px, rounded 16, white bg, colored top-left accent line (4px), icon + value + label.

**Sections:**
1. **Market Ticker** — horizontal scrollable chip row showing live prices from `marketPrices`. Chips: crop name + price + colored arrow (↑ green / ↓ red / → gray). Auto-scrolling animation.
2. **My Products** — horizontal card scroller, 3 product cards visible. Each: product image (top, 120px), name, price, grade badge, status chip, edit/delete icons.
3. **Recent Orders** — vertical list of last 3 orders. Each row: order ID + buyer name + product + price + status chip.
4. **Quick Actions** — 2×2 grid: Add Product, View Earnings, Market Prices, Weather (icon + label buttons with role color).

**Bottom Nav:** 4 tabs: Dashboard, Products, Orders, Connect (NEW)

---

#### 3b. My Products Screen (`/farmer/products`)

**Header:** "My Listings" + `+ Add Product` button (green, rounded)

**Filter row:** Horizontal chips — All, Active, Sold Out, Grade A, Grade B

**Product Grid (2 columns):**
Each card:
- Product image top (aspect 4:3, cached_network_image with shimmer placeholder)
- Product name (bold, 15px)
- Category chip (small, muted)
- Price row: price per unit + grade badge (A=green, B=amber, C=red)
- Quantity: small icon + text
- Status chip: Active (green) / Sold Out (red)
- Harvest date: calendar icon + date
- Bottom row: Edit icon + Delete icon

**FAB:** Large green `+` FAB that opens Add Product bottom sheet

**Add Product Bottom Sheet (draggable):**
Fields: Product Name (text), Category (dropdown), Quantity + Unit (row), Price/unit (number), Harvest Date (date picker), Grade (A/B/C segmented), Upload Photos (row of camera/gallery buttons). Submit button full-width green.

---

#### 3c. Orders Screen (`/farmer/orders`)

**Tab bar:** Pending | Confirmed | Packed | Delivered

**Each order card:**
- Top: Order ID (bold) + Date (right)
- Buyer name with role chip
- Product + Quantity
- Price (large, colored)
- Status chip
- Action row: Accept (green) + Reject (red outline) buttons for Pending orders; Chat button for Confirmed

**Order Detail Bottom Sheet:** Full order breakdown + status timeline (vertical stepper: Confirmed → Packed → Dispatched → Delivered with colored dots and connecting line)

---

#### 3d. Earnings Screen (`/farmer/earnings`)

**Top summary:** 3-column row: Total Earned / This Month / Pending

**Chart:** fl_chart line chart showing `revenueData` (Jan–Jun). Gradient fill under line. Smooth curve. Month labels on X-axis. Revenue labels on Y-axis.

**Transaction list:** Each row: order ID + buyer + amount (right, green) + date

---

#### 3e. Market Screen (`/farmer/market`)

**Market Prices list:** Each row: crop name icon + name + price + change badge (↑ green / ↓ red / → gray) + trend sparkline (small fl_chart bar)

**Price Comparison Card:** "Your Tomato: ৳45/kg vs Market: ৳42/kg → You're ৳3 above market" shown with green/red indicator.

---

#### 3f. 🔗 Connect Tab — TOP RETAILERS (NEW FEATURE)

**Purpose:** Help farmers reach out to top-performing retailers directly.

**Header:** "Connect with Retailers" subheading: "Top retailers actively sourcing your crops"

**Search bar:** Search retailers by name or product

**Filter chips:** All | Near You | Verified | High Volume

**Top Retailers List (ranked):**
Each card (full-width, white, 16px radius, shadow):
- **Left:** Rank badge (circular, colored #1 gold, #2 silver, #3 bronze, rest = green)
- **Center-left:** Business avatar (initials circle with role-blue bg)
- **Center:** Business name (bold 15px) + location (map pin icon + city, 12px muted) + "Sourcing: Tomato, Rice, Potato" (13px, muted, truncated)
- **Right column:** Star rating (⭐ 4.8) + Total orders (32 orders) + Verified badge (✓ blue chip)
- **Bottom row (full width):** `Send Request` button (blue, rounded) + `View Profile` outline button

**On "Send Request" tap:**
- Haptic feedback
- Button animates to "Request Sent ✓" (green, disabled)
- Snackbar: "Request sent to Rahman Traders"

**On "View Profile" tap:**
Bottom sheet opens with:
- Business name + verified badge + rating
- Location + warehouse capacity
- Products they source (chip list)
- Order history count + avg order value
- `Start Chat` full-width blue button

**Mock Retailer Profiles data:**
```dart
[
  ConnectProfile(rank:1, name:'Rahman Traders', city:'Dhaka', rating:4.9, orders:34, verified:true, sources:['Tomato','Rice','Lentils'], avgOrder:'৳18,000'),
  ConnectProfile(rank:2, name:'City Wholesale', city:'Chittagong', rating:4.7, orders:28, verified:true, sources:['Rice','Potato','Onion'], avgOrder:'৳22,000'),
  ConnectProfile(rank:3, name:'Fresh Mart', city:'Sylhet', rating:4.6, orders:21, verified:true, sources:['Tomato','Fish','Chilli'], avgOrder:'৳12,000'),
  ConnectProfile(rank:4, name:'Green Bazaar', city:'Rajshahi', rating:4.3, orders:15, verified:false, sources:['Vegetables','Fruits'], avgOrder:'৳9,500'),
  ConnectProfile(rank:5, name:'Sylhet Agro Hub', city:'Sylhet', rating:4.1, orders:12, verified:true, sources:['Rice','Lentils'], avgOrder:'৳14,000'),
]
```

---

### 4. 🏪 RETAILER PORTAL

#### 4a. Retailer Dashboard (`/retailer/dashboard`)

**Stats Row:** Total Stock Value / Active Suppliers / Pending Orders / This Month Revenue

**Inventory Overview:** Horizontal donut chart (fl_chart) showing stock by category. Below: top 3 low-stock items with red alert chips.

**Recent Farmer Orders:** Last 3 purchase orders from farmers with status.

**Recent Sales to Exporters:** Last 3 sales orders to exporters.

**Bottom Nav:** Dashboard | Inventory | Buy | Sell | Connect (NEW)

---

#### 4b. Inventory Screen (`/retailer/inventory`)

**Top:** Search bar + filter (All / Low Stock / Expiring Soon)

**Stock cards (list):** Each card:
- Product name (bold) + source farm (muted)
- Progress bar: Available vs Reserved vs Total (colored segments)
- Expiry date with color coding (red if <7 days, amber if <30 days, green otherwise)
- Status chip: Good / Low / Critical
- Adjust stock button (icon)

---

#### 4c. Buy from Farmers Screen (`/retailer/buy`)

**Farmer Marketplace:** Grid of farmer product listings. Same design as Farmer's product cards but with `Place Order` button instead of edit/delete.

**Post Requirement:** Floating action: opens a form bottom sheet — Product needed, Quantity, Budget, Delivery date. Posts as RFQ.

---

#### 4d. Sell to Exporters Screen (`/retailer/sell`)

**My Listed Stock:** Cards showing what retailer has listed for exporters. Each: product, quantity, B2B price, views count, inquiries count.

**Sales Orders:** Tab showing orders from exporters — same order card design.

---

#### 4e. 🔗 Connect Tab — TOP EXPORTERS (NEW FEATURE)

**Header:** "Connect with Exporters" — "Bulk buyers actively sourcing from retailers"

**Same card layout as Farmer's Connect** but with exporter-specific data:
- Company name + country + export destinations (e.g., "Dubai, UK, KSA")
- Verified Exporter badge (purple)
- Bulk order size (avg: 2–10 tons)
- `Send Supply Offer` button (purple)

**Mock Exporter Profiles:**
```dart
[
  ConnectProfile(rank:1, name:'BD Export Ltd', city:'Dhaka', rating:4.8, orders:45, verified:true, sources:['Rice','Tomato','Fish'], destinations:['Dubai','London','Riyadh'], avgOrder:'৳1,20,000'),
  ConnectProfile(rank:2, name:'Agro Source International', city:'Chittagong', rating:4.6, orders:38, verified:true, sources:['Rice','Lentils','Potato'], destinations:['Canada','USA'], avgOrder:'৳85,000'),
  ConnectProfile(rank:3, name:'Green Export Co', city:'Dhaka', rating:4.5, orders:29, verified:true, sources:['Mango','Fish','Vegetables'], destinations:['UAE','Qatar'], avgOrder:'৳95,000'),
]
```

---

### 5. 💼 EXPORTER PORTAL

#### 5a. Exporter Dashboard (`/exporter/dashboard`)

**Stats Row:** Total Procurement Cost / Active Shipments / Revenue This Month / Net Profit

**Shipment Status Cards:** Horizontal scroller — each active export order as a card with status pill (Packing / Customs / Shipping / Delivered), destination flag emoji, and value.

**Exchange Rate Ticker:** USD, EUR, GBP rates (mock live display with subtle pulse animation)

**Bottom Nav:** Dashboard | Procurement | Export Ops | Finance | Connect (NEW)

---

#### 5b. Procurement Screen (`/exporter/procurement`)

**Browse Retailer Stock:** List of available retailer inventory (from `retailerStock`). Filter by product/grade/region. Each card: product, retailer name, available qty, price, grade chip, `Place Bulk Order` button.

**My Orders:** Tab showing current procurement orders from retailers.

---

#### 5c. Export Operations Screen (`/exporter/export-ops`)

**Shipment Cards (from `exporterOrders`):** Each card:
- Export ID (bold) + destination with country flag emoji
- Product + Supplier
- Status pipeline: visual horizontal stepper (Sourcing → Packing → Customs → Shipping → Delivered)
- Value (USD, large green)
- Document status row: Invoice ✓ | B/L ✓ | CoO ✓ | Phyto ⏳ (colored icons)
- `View Documents` button

**Documents Center:** List of documents per shipment with download icon buttons.

---

#### 5d. Finance Screen (`/exporter/finance`)

**P&L Summary Card:** Large card — Revenue (green) vs Procurement Cost (red) vs Freight (amber) = Net Profit (large, bold, green)

**Per-Shipment P&L List:** Each shipment row with expandable detail.

**Currency Rates card:** USD/BDT, EUR/BDT, GBP/BDT with sparklines.

**Export Incentive Tracker:** Progress bar showing claimable incentive amount.

---

#### 5e. 🔗 Connect Tab — TOP IMPORTERS (NEW FEATURE)

**Header:** "Connect with International Importers" — "Verified global buyers looking for Bangladeshi products"

**International flavor:** Cards show country flags, time zones, preferred currency.

**Each card:**
- Rank badge + country flag emoji (large, left)
- Company name + country name
- Verified International Importer badge (rose/red chip)
- Preferred products + Incoterm preference (FOB / CIF)
- Avg order value in USD
- `Send Export Offer` button (rose color)

**Mock Importer Profiles:**
```dart
[
  ConnectProfile(rank:1, name:'Global Imports UK', country:'🇬🇧 United Kingdom', rating:4.9, orders:8, verified:true, sources:['Hilsha Fish','Rice','Mango'], currency:'GBP', avgOrder:'\$18,000'),
  ConnectProfile(rank:2, name:'Gulf Agri Traders', country:'🇦🇪 UAE', rating:4.7, orders:14, verified:true, sources:['Tomato','Potato','Onion'], currency:'USD', avgOrder:'\$22,000'),
  ConnectProfile(rank:3, name:'Maple Food Canada', country:'🇨🇦 Canada', country:'Canada', rating:4.5, orders:6, verified:true, sources:['Dried Mango','Fish'], currency:'CAD', avgOrder:'\$14,000'),
  ConnectProfile(rank:4, name:'Riyadh Food Co', country:'🇸🇦 Saudi Arabia', rating:4.4, orders:11, verified:true, sources:['Rice','Lentils'], currency:'USD', avgOrder:'\$30,000'),
]
```

---

### 6. 🌍 IMPORTER PORTAL

#### 6a. Importer Dashboard (`/importer/dashboard`)

**Stats Row:** Total Orders / Active Shipments / Pending Documents / Total Spent (USD)

**Active Shipment Tracker:** Map-style card with shipment timeline progress bar showing current stage with estimated arrival date.

**Export Catalogue Preview:** Horizontal scroller of top exporter products.

**Document Center Alerts:** Alert cards for documents pending action.

**Bottom Nav:** Dashboard | Sourcing | Orders | Docs | Connect (NEW)

---

#### 6b. Sourcing Screen (`/importer/sourcing`)

**Export Catalogue:** Grid of available export products. Filter: Country, Category, Grade, Organic, MOQ.

**Each product card:**
- Product image + exporter name + verified badge
- Origin: 🇧🇩 Bangladesh
- Grade chip + Organic badge if applicable
- Price (USD/ton) + MOQ
- Incoterm badges (FOB, CIF)
- `Request Quote` button

**RFQ Flow:** Bottom sheet: quantity, delivery port, Incoterm, target price, remarks → Submit

---

#### 6c. 🔗 Connect Tab — TOP EXPORTERS FROM IMPORTER'S PERSPECTIVE (NEW FEATURE)

Same Connect concept — Importers see top verified Bangladeshi exporters, sorted by rating and export history. Cards show:
- Exporter company name + verified badge
- Export license status
- Products they export + certifications (food safety, phytosanitary)
- Past export volume (tons/year)
- `Request Catalogue` + `Start Negotiation` buttons

---

### 7. ⚙️ ADMIN PORTAL

#### 7a. Admin Dashboard (`/admin/dashboard`)

**Top Stats Grid (2×2 + 1 wide):**
- Total Users: 1,248
- Total Farmers: 687
- GMV: ৳2.4 Crore
- Commission: ৳12.4 Lakh
- Open Disputes: 7 (red badge)
- Pending KYC: 23 (amber badge)

Each stat: large number with count-up animation, icon, label, subtle colored background.

**Revenue Chart:** fl_chart bar chart with `revenueData`. Month on X, Revenue on Y. Bars in gradient green. Monthly orders as orange line overlay.

**Recent Activity Feed:** Chronological log of: new registrations, disputes opened, large orders, KYC pending.

**Bottom Nav:** Dashboard | Users | Orders | Disputes | Finance

---

#### 7b. User Management (`/admin/users`)

**Search + Filter:** Search bar + filter chips: All, Farmers, Retailers, Exporters, Importers, Pending, Suspended.

**User list (from `adminUsers`):**
Each row card:
- Avatar (initials circle, role-colored)
- Name (bold) + role chip
- Phone number + joined date
- Orders count
- Status chip: Verified (green), Pending (amber), Suspended (red)
- Action icons: ✓ Verify | 🚫 Suspend | 👁️ View

**User Detail Screen:** Full profile view with document preview, activity log, and action buttons.

---

#### 7c. Disputes Screen (`/admin/disputes`)

**Dispute cards (from `disputes`):**
Each card:
- Dispute ID + Type (Quality/Delivery/Quantity) + status chip
- Buyer vs Seller (with role chips)
- Product + Value
- Date opened
- Action buttons: Review | Resolve | Refund

**Dispute Detail:** Full dispute timeline, chat history between parties, escrow status, and resolution options (Release to Seller / Refund Buyer / Partial).

---

## 🔗 NEW FEATURE: CONNECT SYSTEM — FULL SPECIFICATION

### Data Model

```dart
class ConnectProfile {
  final int rank;
  final String id;
  final String name;
  final String city;
  final String? country;
  final String? countryFlag;
  final double rating;
  final int totalOrders;
  final bool isVerified;
  final List<String> products;
  final String avgOrderValue;
  final String? currency;
  final List<String>? exportDestinations;
  final String role; // 'retailer' | 'exporter' | 'importer'
  final bool requestSent;

  ConnectProfile({...});
}
```

### Connection Request Flow
1. User taps `Send Request` / `Send Supply Offer` / `Send Export Offer`
2. Button shows loading spinner (300ms)
3. State updates to `requestSent = true`
4. Button transforms to `"Request Sent ✓"` (green, disabled) with checkmark animation
5. Snackbar appears: "Request sent to [Name]. They will contact you soon."
6. Haptic feedback: medium impact

### Profile Bottom Sheet (Shared across all portals)

```
┌─────────────────────────────────────┐
│  ████ [Avatar 64px]  Name           │
│       ★ 4.9  •  ✓ Verified          │
│       📍 City/Country                │
├─────────────────────────────────────┤
│  Products/Crops                     │
│  [chip] [chip] [chip]               │
├─────────────────────────────────────┤
│  📦 34 Orders   💰 Avg ৳18,000      │
│  📅 Member since Jan 2025           │
├─────────────────────────────────────┤
│  [  Start Chat  ]  [  Call  ]       │
└─────────────────────────────────────┘
```

### Ranking Logic (Mock)
- Rank 1-3: Gold/Silver/Bronze circular badge with number
- Rank 4+: Colored number badge in role color
- Sorted by: orders DESC, then rating DESC
- "Top Picks for You" section at top (first 3 always highlighted with subtle gradient background on card)

---

## 🧩 SHARED WIDGET SPECS

### `AgriCard`
```dart
// White card, 16px radius, premium shadow, optional colored left border
AgriCard({
  required Widget child,
  Color? accentColor,  // 4px left border
  EdgeInsets? padding,
  VoidCallback? onTap,
})
```

### `StatusChip`
```dart
// Status → color mapping:
// 'Active','Verified','Delivered','Good' → green
// 'Pending','Low' → amber
// 'Sold Out','Suspended','Critical','Open' → red
// 'Confirmed','Packed','Shipping' → blue
// 'Under Review' → purple
// 'Resolved','Stable' → gray
StatusChip(status: 'Active')
```

### `AgriStatCard`
```dart
// Used in all dashboard stat rows
AgriStatCard({
  required String value,
  required String label,
  required IconData icon,
  required Color color,
  String? change, // '+12%' shown in small green/red below value
})
```

### `ConnectProfileCard` (NEW)
```dart
ConnectProfileCard({
  required ConnectProfile profile,
  required Color roleColor,
  required String ctaLabel,
  required VoidCallback onRequest,
  required VoidCallback onViewProfile,
})
```

### `MarketPriceTicker`
```dart
// Horizontal auto-scrolling ticker
// Each item: crop + price + colored trend arrow
// Scrolls left infinitely, loops
MarketPriceTicker(prices: marketPrices)
```

---

## 📱 NAVIGATION ARCHITECTURE

```dart
// GoRouter configuration
final router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_,__) => SplashScreen()),
  GoRoute(path: '/select-role', builder: (_,__) => RoleSelectScreen()),

  // Farmer
  ShellRoute(
    builder: (_,__,child) => FarmerShell(child: child),
    routes: [
      GoRoute(path: '/farmer/dashboard'),
      GoRoute(path: '/farmer/products'),
      GoRoute(path: '/farmer/orders'),
      GoRoute(path: '/farmer/earnings'),
      GoRoute(path: '/farmer/market'),
      GoRoute(path: '/farmer/connect'),     // NEW
    ]
  ),

  // Retailer
  ShellRoute(
    builder: (_,__,child) => RetailerShell(child: child),
    routes: [
      GoRoute(path: '/retailer/dashboard'),
      GoRoute(path: '/retailer/inventory'),
      GoRoute(path: '/retailer/buy'),
      GoRoute(path: '/retailer/sell'),
      GoRoute(path: '/retailer/connect'),   // NEW
    ]
  ),

  // Exporter
  ShellRoute(routes: [
    GoRoute(path: '/exporter/dashboard'),
    GoRoute(path: '/exporter/procurement'),
    GoRoute(path: '/exporter/export-ops'),
    GoRoute(path: '/exporter/finance'),
    GoRoute(path: '/exporter/connect'),     // NEW
  ]),

  // Importer
  ShellRoute(routes: [
    GoRoute(path: '/importer/dashboard'),
    GoRoute(path: '/importer/sourcing'),
    GoRoute(path: '/importer/orders'),
    GoRoute(path: '/importer/docs'),
    GoRoute(path: '/importer/connect'),     // NEW
  ]),

  // Admin
  ShellRoute(routes: [
    GoRoute(path: '/admin/dashboard'),
    GoRoute(path: '/admin/users'),
    GoRoute(path: '/admin/orders'),
    GoRoute(path: '/admin/disputes'),
    GoRoute(path: '/admin/finance'),
  ]),
]);
```

---

## 🎭 UX PSYCHOLOGY PRINCIPLES TO IMPLEMENT

1. **Social Proof (Connect Feature):** Show rank, star rating, and order count prominently. Verified badges create trust. "34 orders completed" is more convincing than just a name.

2. **Scarcity & Demand Signals:** In Market Prices ticker, "↑ High Demand" labels on trending crops create urgency for farmers to list quickly.

3. **Progress & Momentum:** Order status steppers give users a sense of movement and control. Farmers see their order moving through stages.

4. **Loss Aversion:** Low stock alerts in red ("Only 200kg remaining") trigger action in retailers.

5. **Anchoring:** Avg order value shown on Connect cards anchors expectations. "Avg ৳18,000/order" makes the platform feel high-value.

6. **Reciprocity:** "Request Sent ✓" confirmation + name of recipient makes the user feel the relationship has begun.

7. **Familiarity:** Role-specific color theming means each user's portal feels "theirs" — green for farmers, blue for retailers, purple for exporters.

8. **Feedback Loops:** Immediate haptic + visual feedback on every action. No dead taps.

---

## ⚡ PERFORMANCE REQUIREMENTS

- All list screens must use `ListView.builder` — never `ListView(children: [...])`
- Images: always use `CachedNetworkImage` with `shimmer` placeholder
- State: Riverpod providers must be `AsyncNotifierProvider` for async data, `NotifierProvider` for sync
- No `setState` in any screen — all state through Riverpod
- Shimmer loading for all data-heavy screens on first load (300ms minimum shimmer display)
- `const` constructors everywhere possible

---

## 🌐 LOCALIZATION NOTES

- Currency: Use `৳` (BDT taka symbol) for all local prices
- USD for international/importer screens
- Numbers: Use `intl` package `NumberFormat` for all currency display
- Date format: `dd MMM yyyy` (e.g., 10 Jun 2025)
- Support for large numbers: 1,00,000 → `১ লাখ` display optionally

---

## ✅ IMPLEMENTATION CHECKLIST

- [ ] All 5 portals with ShellRoute bottom navigation
- [ ] Splash + Role Select screens
- [ ] All mockdata converted to Dart models with fromJson/toJson
- [ ] Farmer: Dashboard, Products, Orders, Earnings, Market, Connect
- [ ] Retailer: Dashboard, Inventory, Buy, Sell, Connect
- [ ] Exporter: Dashboard, Procurement, Export Ops, Finance, Connect
- [ ] Importer: Dashboard, Sourcing, Orders, Docs, Connect
- [ ] Admin: Dashboard, Users, Orders/Disputes, Finance
- [ ] Connect feature: ConnectProfile model + mock data + UI for all 4 portals
- [ ] ConnectProfileCard widget with request flow
- [ ] Profile bottom sheet (DraggableScrollableSheet)
- [ ] MarketPriceTicker auto-scroll widget
- [ ] StatusChip with dynamic color mapping
- [ ] AgriStatCard with count-up animation
- [ ] Staggered list animations on all list screens
- [ ] Shimmer placeholders on all loading states
- [ ] Haptic feedback on all primary CTAs
- [ ] fl_chart revenue bar+line chart in Admin and Earnings screens
- [ ] GoRouter navigation with ShellRoute for each portal
- [ ] Riverpod providers for all state

---

## 🏁 FINAL NOTES FOR AI CODE GENERATION

- Generate ALL files completely — no placeholders like `// TODO` or `// implement later`
- Each screen must be a standalone StatelessWidget or ConsumerWidget
- Color theme must match the role: green for farmer screens, blue for retailer, purple for exporter, rose for importer, amber for admin
- The Connect feature is the HERO feature — make it the most polished screen in each portal
- When in doubt about design: choose MORE whitespace, BIGGER typography, and STRONGER visual hierarchy
- Generate mock_connect_data.dart with all ConnectProfile objects pre-populated
- The app should feel like it was designed by a Dribbble top-shot designer and built by a senior Flutter engineer

---

*AgriChain Flutter App — Full Project Prompt v1.0*
*Prepared for Antigravity AI Code Generation*
*Based on AgriChain Feature Report 2025 + mockdata.js*
