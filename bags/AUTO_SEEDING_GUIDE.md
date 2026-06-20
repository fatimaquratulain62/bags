# BAGS App - Auto-Seeding Setup

## Overview
All Firebase Firestore collections are now configured with **automatic seeding**. When you run the app and click "SEED SAMPLE DATA" in the admin dashboard, it will automatically populate:

---

## Collections That Will Be Auto-Seeded

### 1. **Users Collection** (`users`)
Creates 3 test accounts:

| Email | Password | Role | Display Name |
|-------|----------|------|--------------|
| admin@bags.com | Admin123! | admin | Admin User |
| deliverer@bags.com | Deliver123! | deliverer | Test Deliverer |
| customer@bags.com | Customer123! | customer | Test Customer |

**Firestore Structure:**
```json
{
  "uid": "auto-generated",
  "email": "admin@bags.com",
  "displayName": "Admin User",
  "photoUrl": null,
  "phone": null,
  "role": "admin",
  "addresses": [],
  "createdAt": "server_timestamp",
  "updatedAt": "server_timestamp"
}
```

---

### 2. **Categories Collection** (`categories`)
Creates 5 bag categories:

| Name | Slug | Description | Sort Order | Image |
|------|------|-------------|------------|-------|
| Tote Bags | tote-bags | Spacious and elegant tote bags for everyday use | 1 | Unsplash image |
| Crossbody Bags | crossbody-bags | Hands-free style with our crossbody collection | 2 | Unsplash image |
| Clutches | clutches | Elegant clutches for evening occasions | 3 | Unsplash image |
| Backpacks | backpacks | Stylish backpacks blending fashion with function | 4 | Unsplash image |
| Shoulder Bags | shoulder-bags | Classic shoulder bags for timeless style | 5 | Unsplash image |

**Firestore Structure:**
```json
{
  "name": "Tote Bags",
  "slug": "tote-bags",
  "imageUrl": "https://images.unsplash.com/...",
  "description": "Spacious and elegant tote bags for everyday use",
  "sortOrder": 1,
  "isActive": true,
  "createdAt": "server_timestamp"
}
```

---

### 3. **Products Collection** (`products`)
Creates 16 luxury bag products across all categories:

**Samples:**
- Classic Leather Tote - $189.99 (Tote Bags)
- Canvas Everyday Tote - $79.99, Sale: $59.99 (Tote Bags)
- Mini Crossbody - $129.99 (Crossbody Bags)
- Beaded Evening Clutch - $199.99, Sale: $149.99 (Clutches)
- Leather City Backpack - $249.99 (Backpacks)
- Classic Shoulder Bag - $279.99 (Shoulder Bags)
- ... and 10 more

**Firestore Structure:**
```json
{
  "name": "Classic Leather Tote",
  "description": "Crafted from premium full-grain leather...",
  "price": 189.99,
  "salePrice": null,
  "categoryId": "auto-assigned",
  "categoryName": "Tote Bags",
  "imageUrls": ["https://images.unsplash.com/..."],
  "sizes": ["S", "M", "L", "XL"],
  "colors": [
    {"name": "Black", "hex": "#000000"},
    {"name": "Brown", "hex": "#8B4513"}
  ],
  "stock": 25,
  "averageRating": 4.5,
  "reviewCount": 23,
  "tags": ["new-arrival", "best-seller"],
  "isFeatured": true,
  "searchKeywords": ["classic", "leather", "tote", "bags"],
  "createdAt": "server_timestamp",
  "updatedAt": "server_timestamp"
}
```

**Features:**
- All products have high-quality Unsplash images
- 6 color options (Black, Brown, Tan, Navy, Burgundy, White)
- Multiple size options (S, M, L, XL)
- Tags: new-arrival, best-seller, trending
- Some products have sale prices
- Featured flag for homepage display
- Search keywords auto-generated

---

### 4. **Orders Collection** (`orders`)
Creates 6 sample orders with different statuses for testing:

| Status | Description | Deliverer | Purpose |
|--------|-------------|-----------|---------|
| pending | New order just placed | None | Testing order processing flow |
| processing | Order being prepared | None | Ready for deliverer assignment |
| shipped | Order shipped, ready for pickup | None | Available in deliverer's "Accept New" list |
| pending_pickup | Assigned to deliverer | Test Deliverer | Shows in deliverer's "Pending" tab |
| in_transit | Deliverer picked up | Test Deliverer | Shows in deliverer's "Active" tab |
| delivered | Completed delivery | Test Deliverer | Shows in deliverer's "Completed" tab |

**Firestore Structure:**
```json
{
  "userId": "customer-uid",
  "userEmail": "customer@bags.com",
  "userName": "Test Customer",
  "items": [
    {
      "productId": "auto-generated",
      "productName": "Classic Leather Tote",
      "productImageUrl": "https://...",
      "price": 189.99,
      "selectedSize": "M",
      "selectedColor": "Black",
      "quantity": 1
    }
  ],
  "subtotal": 189.99,
  "shippingCost": 9.99,
  "total": 199.98,
  "shippingAddress": {
    "name": "Test Customer",
    "street": "123 Main Street",
    "city": "New York",
    "state": "NY",
    "zipCode": "10001",
    "country": "USA",
    "phone": "+1 (555) 123-4567"
  },
  "status": "pending",
  "delivererId": null,
  "delivererName": null,
  "deliveryNotes": null,
  "createdAt": "server_timestamp",
  "updatedAt": "server_timestamp",
  "assignedAt": null,
  "pickedUpAt": null,
  "deliveredAt": null
}
```

**Order Statuses Explained:**
- `pending` → Admin sees it in dashboard
- `processing` → Admin processing, appears in deliverer's available list
- `shipped` → Marked as shipped, ready for deliverer pickup
- `pending_pickup` → Deliverer accepted, needs to pick up
- `in_transit` → Deliverer en route to customer
- `delivered` → Completed, shows in history

---

## How to Seed All Data

### Method 1: Admin Dashboard (Recommended)
1. Run the app: `flutter run`
2. Log in as **admin@bags.com** / **Admin123!**
3. Go to the Dashboard tab (first tab)
4. Click **"SEED SAMPLE DATA"** button
5. Wait 10-20 seconds
6. Data is now populated!

### Method 2: First-Run Auto-Seeding
- Categories auto-seed when you open "Add Product" screen and Firestore is empty
- This ensures the category dropdown always works

---

## What Each Panel Will Show

### **Admin Panel** (`admin@bags.com`)
- **Dashboard:**
  - Stats: Total products (16), Total orders (6), Pending orders (1), Revenue
  - Recent orders list
  - Seed button

- **Products Tab:**
  - List of 16 products
  - Search functionality
  - Edit/Delete options

- **Orders Tab:**
  - All 6 orders with status filters
  - Can update status (pending → processing → shipped → delivered)

- **Users Tab:**
  - 3 test users (admin, deliverer, customer)
  - Can change roles

### **Deliverer Panel** (`deliverer@bags.com`)
- **Dashboard:**
  - Stats: Pending Pickup (1), In Transit (1), Completed Today (0-1)
  - Quick action: "ACCEPT NEW" shows available orders

- **Pending Tab:**
  - Shows orders with status `pending_pickup` (1 order)
  - Button: "START DELIVERY"

- **Active Tab:**
  - Shows orders with status `in_transit` (1 order)
  - Button: "MARK DELIVERED"

- **Completed Tab:**
  - Shows delivered orders (1-2 orders)

### **Customer Panel** (`customer@bags.com`)
- **Home:** Featured products, categories
- **Shop:** All 16 products organized by 5 categories
- **Bag (Cart):** Can add products to cart
- **Orders:** Shows the 6 orders placed by this customer

---

## Additional Notes

### Categories with Fallback
If categories aren't in Firestore, the system auto-creates these 8 default categories:
1. Hand Bag
2. Shoulder Bag
3. Tote Bag
4. Crossbody Bag
5. Clutch
6. Backpack
7. Satchel
8. Bucket Bag

### Why This Is Better
✅ **No manual Firebase Console needed** - Everything seeds automatically
✅ **Complete test data** - Users, products, orders all ready
✅ **Deliverer panel works** - Orders in multiple statuses for testing
✅ **Admin dashboard functional** - Real stats and data to display
✅ **No composite indexes required** - Queries optimized to avoid index needs

---

## Troubleshooting

**Issue:** Seed button does nothing
- **Solution:** Check console logs, ensure Firebase is connected

**Issue:** Products show but no categories
- **Solution:** Refresh the app, categories auto-create on retry

**Issue:** Deliverer panel empty
- **Solution:** Make sure you seeded orders, and logged in as `deliverer@bags.com`

**Issue:** "User may already exist" message
- **Solution:** Normal - users were already created, seeding continues

---

## Security Warning

⚠️ **IMPORTANT:** The credentials `23011598-105@uog.edu.pk` / `qurat@105` that you shared in the chat are now **publicly visible**. Please:

1. Go to your email provider
2. Change your password immediately
3. Enable two-factor authentication
4. Never share passwords in chat/support/forums again

---

## Files Modified

1. `lib/main.dart` - Complete rewrite with all providers
2. `lib/services/admin_service.dart` - Auto-seed categories if empty
3. `lib/services/deliverer_service.dart` - Index-free queries with fallback
4. `lib/views/admin/add_edit_product_screen.dart` - Category dropdown fix
5. `lib/viewmodels/deliverer_viewmodel.dart` - Graceful error handling
6. `lib/views/deliverer/delivery_detail_screen.dart` - Dispose fix
7. `lib/utils/seed_data.dart` - Comprehensive auto-seeding (users, products, categories, orders)

---

**Ready to test!** 🚀
Run `flutter run` and log in as admin to seed everything in one click.
