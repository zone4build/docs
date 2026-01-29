# Commerce API Cookbook

A practical guide with real-world scenarios and complete workflows for the commerce-api.

## Table of Contents

1. [User Registration & Authentication](#1-user-registration--authentication)
2. [Setting Up a Shop](#2-setting-up-a-shop)
3. [Creating Products](#3-creating-products)
4. [Applying Coupons & Discounts](#4-applying-coupons--discounts)
5. [Complete Order Flow](#5-complete-order-flow)
6. [Managing Reviews](#6-managing-reviews)
7. [Vendor Payouts](#7-vendor-payouts)
8. [Analytics Dashboard](#8-analytics-dashboard)

---

## 1. User Registration & Authentication

### Scenario: New customer signs up and logs in

**Step 1: Register**
```bash
curl -X POST http://localhost:3001/register \
  -H 'Content-Type: application/json' \
  -H 'x-tenant-id: tenant-shop-123' \
  -d '{
    "name": "Jane Smith",
    "email": "jane@example.com",
    "password": "SecurePass123",
    "permission": "customer"
  }'
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "permissions": ["customer"]
}
```

**Step 2: Get Current User**
```bash
curl -X GET http://localhost:3001/me \
  -H 'Authorization: Bearer eyJhbGciOiJIUzI1NiIs...'
```

**Step 3: Add Shipping Address**
```bash
curl -X POST http://localhost:3001/address \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "title": "Home Address",
    "default": true,
    "type": "shipping",
    "address": {
      "street_address": "123 Main St, Apt 4",
      "city": "Los Angeles",
      "state": "CA",
      "zip": "90210",
      "country": "US"
    }
  }'
```

---

## 2. Setting Up a Shop

### Scenario: Vendor creates a bakery shop

**Step 1: Register as Vendor**
```bash
curl -X POST http://localhost:3001/register \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "John Bakery Owner",
    "email": "john@bakery.com",
    "password": "SecurePass123",
    "permission": "store_owner"
  }'
```

**Step 2: Create Shop**
```bash
curl -X POST http://localhost:3001/shops \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "Johns Artisan Bakery",
    "slug": "johns-bakery",
    "description": "Fresh baked goods daily",
    "address": {
      "street_address": "456 Baker St",
      "city": "San Francisco",
      "state": "CA",
      "zip": "94102",
      "country": "US"
    },
    "settings": {
      "contact": "+1-555-BREAD",
      "website": "https://johnsbakery.com"
    }
  }'
```

---

## 3. Creating Products

### Scenario: Add products with attributes and tags

**Step 1: Create Product Type**
```bash
curl -X POST http://localhost:3001/types \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "Bakery",
    "slug": "bakery",
    "icon": "bread-icon.svg"
  }'
```

**Step 2: Create Category**
```bash
curl -X POST http://localhost:3001/categories \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "Breads",
    "slug": "breads",
    "type_id": 1
  }'
```

**Step 3: Create Attributes (e.g., Size)**
```bash
curl -X POST http://localhost:3001/attributes \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "Size",
    "slug": "size",
    "values": [
      {"value": "Small", "meta": "8oz"},
      {"value": "Medium", "meta": "16oz"},
      {"value": "Large", "meta": "24oz"}
    ]
  }'
```

**Step 4: Create Product**
```bash
curl -X POST http://localhost:3001/products \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "Sourdough Bread",
    "slug": "sourdough-bread",
    "description": "Traditional San Francisco style sourdough",
    "type_id": 1,
    "price": 8.99,
    "sale_price": 7.99,
    "quantity": 50,
    "shop_id": 1,
    "categories": [1],
    "tags": [1, 2],
    "image": {
      "thumbnail": "sourdough-thumb.jpg",
      "original": "sourdough-full.jpg"
    }
  }'
```

---

## 4. Applying Coupons & Discounts

### Scenario: Create and use a discount coupon

**Step 1: Create Percentage Coupon**
```bash
curl -X POST http://localhost:3001/coupons \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "code": "WELCOME20",
    "description": "20% off for new customers",
    "type": "percentage",
    "amount": 20,
    "is_valid": true,
    "active_from": "2026-01-01T00:00:00Z",
    "expire_at": "2026-12-31T23:59:59Z"
  }'
```

**Step 2: Verify Coupon**
```bash
curl -X POST http://localhost:3001/coupons/verify \
  -H 'Content-Type: application/json' \
  -d '{
    "code": "WELCOME20"
  }'
```

**Response:**
```json
{
  "id": 1,
  "code": "WELCOME20",
  "type": "percentage",
  "amount": 20,
  "is_valid": true
}
```

---

## 5. Complete Order Flow

### Scenario: Customer places an order with shipping and tax

**Step 1: Calculate Shipping**
```bash
curl -X GET 'http://localhost:3001/shippings?limit=10'
```

**Step 2: Calculate Tax**
```bash
curl -X GET 'http://localhost:3001/taxes?limit=10'
```

**Step 3: Create Order**
```bash
curl -X POST http://localhost:3001/orders \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "tracking_number": "ORD-2026-001",
    "customer_id": 1,
    "status_id": 1,
    "amount": 79.90,
    "sales_tax": 6.99,
    "delivery_fee": 5.00,
    "total": 91.89,
    "paid_total": 91.89,
    "payment_gateway": "stripe",
    "coupon_id": 1,
    "discount": 15.98,
    "shop_id": 1,
    "billing_address_id": 1,
    "shipping_address_id": 1,
    "products": [
      {
        "product_id": 1,
        "order_quantity": 2,
        "unit_price": 7.99,
        "subtotal": 15.98
      },
      {
        "product_id": 2,
        "order_quantity": 3,
        "unit_price": 12.99,
        "subtotal": 38.97
      }
    ]
  }'
```

**Step 4: Track Order**
```bash
curl -X GET http://localhost:3001/orders/tracking-number/ORD-2026-001 \
  -H 'Authorization: Bearer <token>'
```

**Step 5: Update Order Status**
```bash
curl -X PUT http://localhost:3001/orders/1 \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "status_id": 2
  }'
```

---

## 6. Managing Reviews

### Scenario: Customer reviews a purchased product

**Step 1: Create Review**
```bash
curl -X POST http://localhost:3001/reviews \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "product_id": 1,
    "user_id": 1,
    "shop_id": 1,
    "rating": 5,
    "comment": "Best sourdough Ive ever had! Perfect crust and amazing flavor."
  }'
```

**Step 2: Get Product Reviews**
```bash
curl -X GET 'http://localhost:3001/reviews?productId=1&limit=10'
```

**Step 3: Filter by Rating**
```bash
curl -X GET 'http://localhost:3001/reviews?productId=1&rating=5'
```

---

## 7. Vendor Payouts

### Scenario: Shop owner requests payout

**Step 1: Check Analytics**
```bash
curl -X GET http://localhost:3001/analytics \
  -H 'Authorization: Bearer <token>'
```

**Response:**
```json
{
  "totalRevenue": 3394.81,
  "totalShops": 10,
  "todaysRevenue": 0,
  "totalOrders": 45
}
```

**Step 2: Request Withdraw**
```bash
curl -X POST http://localhost:3001/withdraws \
  -H 'Authorization: Bearer <token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "amount": 500.00,
    "status": "Pending",
    "shop_id": 1,
    "payment_method": "bank_transfer",
    "details": "Bank: Chase, Account: ****1234",
    "note": "Monthly payout request"
  }'
```

**Step 3: Track Withdraw Status**
```bash
curl -X GET http://localhost:3001/withdraws/1 \
  -H 'Authorization: Bearer <token>'
```

**Step 4: Admin Approves (Admin Only)**
```bash
curl -X POST http://localhost:3001/withdraws/1/approve \
  -H 'Authorization: Bearer <admin-token>' \
  -H 'Content-Type: application/json' \
  -d '{
    "status": "Approved"
  }'
```

---

## 8. Analytics Dashboard

### Scenario: View business metrics

**Get Overall Analytics**
```bash
curl -X GET http://localhost:3001/analytics \
  -H 'Authorization: Bearer <token>'
```

**Response:**
```json
{
  "totalRevenue": 3394.81,
  "totalOrders": 45,
  "todaysRevenue": 0,
  "totalShops": 10,
  "newCustomers": 5,
  "totalYearSaleByMonth": [
    {"total": 3394.81, "month": "January"},
    {"total": 0, "month": "February"},
    ...
  ]
}
```

---

## Common Patterns

### Pagination
```bash
curl -X GET 'http://localhost:3001/products?page=2&limit=20'
```

### Filtering
```bash
# By category
curl -X GET 'http://localhost:3001/products?categories=1,2'

# By price range
curl -X GET 'http://localhost:3001/products?min_price=10&max_price=50'

# By search
curl -X GET 'http://localhost:3001/products?search=bread'
```

### Sorting
```bash
curl -X GET 'http://localhost:3001/products?orderBy=price&sortedBy=asc'
```

---

## Error Handling

### Common Errors

**401 Unauthorized**
```json
{
  "statusCode": 401,
  "message": "Unauthorized"
}
```
**Solution**: Include valid JWT token in Authorization header

**404 Not Found**
```json
{
  "statusCode": 404,
  "message": "Product not found"
}
```
**Solution**: Verify the resource ID exists

**500 Internal Server Error**
```json
{
  "statusCode": 500,
  "message": "Internal server error"
}
```
**Solution**: Check server logs, verify payload format, ensure database connectivity

---

## Best Practices

1. **Always include tenant ID** for multi-tenant requests
2. **Use proper authorization** - Include JWT token for protected endpoints
3. **Validate before creation** - Use verify endpoints (coupons, etc.)
4. **Handle pagination** - Don't fetch all records at once
5. **Use proper status codes** - Match order statuses with workflow
6. **Clean up** - Delete test data after experimentation

---

## Quick Reference

### Base URL
```
http://localhost:3001
```

### Common Headers
```bash
Authorization: Bearer <jwt-token>
Content-Type: application/json
x-tenant-id: <tenant-identifier>
```

### Entity Endpoints
- `/register`, `/token`, `/me` - Authentication
- `/users` - User management
- `/shops` - Shop management
- `/products` - Product catalog
- `/categories` - Product categories
- `/types` - Product types
- `/attributes` - Product attributes
- `/tags` - Product tags
- `/orders` - Order management
- `/coupons` - Discount coupons
- `/shippings` - Shipping methods
- `/taxes` - Tax calculations
- `/reviews` - Product reviews
- `/address` - User addresses
- `/withdraws` - Vendor payouts
- `/refunds` - Order refunds
- `/analytics` - Business metrics

---

## See Also

- [Keycloak Setup Guide](./KEYCLOAK_SETUP.md) - Authentication architecture
- [User Entity](./USER_ENTITY.md) - User management details
- [Order Entity](./ORDER_ENTITY.md) - Order structure and workflow
- [Swagger Documentation](http://localhost:3001/documentation) - Interactive API explorer
