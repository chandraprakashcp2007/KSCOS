# 🗄️ KSCOS DATABASE SCHEMA
# KIOT Smart Campus Ordering System

---

# 🚀 DATABASE VISION

## Purpose

This document defines the complete database architecture for KSCOS.

KSCOS is a premium smart campus ecosystem connecting:

- Students
- Campus shops
- Kitchen staff
- Shop owners
- Administrators

The database must support a real-world production application capable of handling thousands of students during peak campus hours.

The database design must prioritize:

- Scalability
- Security
- Performance
- Real-time updates
- Data consistency
- Future AI expansion

---

# 🔥 DATABASE TECHNOLOGY STACK

Primary Database:

```
Firebase Cloud Firestore
```

Supporting Services:

```
Firebase Authentication
Firebase Storage
Firebase Cloud Messaging
Firebase Analytics
Firebase Functions
```

---

# 🧠 DATABASE DESIGN PRINCIPLES

KSCOS database follows:

## 1. Collection-Based Architecture

Data is organized into meaningful collections.

Example:

```
users
shops
products
orders
payments
notifications
analytics
```

---

## 2. Real-Time First Design

KSCOS requires instant updates.

Examples:

Student:

"Order accepted"

↓

Shop updates Firestore

↓

Student receives real-time update


---

## 3. Security First

Every collection must have:

- Proper permissions
- Role-based access
- Validation rules


---

## 4. Performance Optimization

Database must avoid:

❌ Excessive reads  
❌ Large documents  
❌ Duplicate unnecessary data  
❌ Slow queries


Must support:

✅ Pagination  
✅ Indexing  
✅ Efficient queries  
✅ Real-time listeners


---

# 👥 USERS COLLECTION

Collection:

```
users
```

Purpose:

Stores all registered KSCOS users.

User roles:

```
student
shop_owner
staff
admin
```

---

## Document ID

Firebase Authentication UID

Example:

```
users/{uid}
```

---

## User Schema

```json
{
 "uid": "",
 "name": "",
 "email": "",
 "phone": "",
 "profileImage": "",

 "role": "student",

 "collegeId": "",
 "department": "",
 "year": "",

 "isActive": true,

 "createdAt": "",
 "updatedAt": ""
}
```

---

# 🎓 STUDENT PROFILE

Location:

```
users/{uid}
```

Additional fields:

```json
{
 "studentId": "",
 "rollNumber": "",
 "department": "",
 "section": "",
 "year": "",

 "walletBalance": 0,

 "totalOrders": 0,

 "favoriteProducts": [],

 "favoriteShops": []
}
```

---

# 🏪 SHOPS COLLECTION

Collection:

```
shops
```

Purpose:

Stores all campus service providers.

Examples:

```
Food Court

Juice Shop

Stationery Shop

Gift Shop
```

---

## Shop Schema

```json
{
 "shopId": "",

 "shopName": "",

 "category": "",

 "description": "",

 "shopImage": "",


 "ownerId": "",


 "location": "",


 "contactNumber": "",


 "openingTime": "",

 "closingTime": "",


 "isOpen": true,


 "rating": 0,


 "totalOrders": 0,


 "createdAt": "",

 "updatedAt": ""
}
```

---

# 👨‍🍳 SHOP STAFF COLLECTION

Collection:

```
shop_staff
```

Purpose:

Stores kitchen and staff members.

Schema:

```json
{
 "staffId": "",

 "shopId": "",

 "name": "",

 "role": "kitchen_staff",

 "permissions": [],

 "isActive": true,

 "createdAt": ""
}
```

---

# 🍔 PRODUCTS COLLECTION

Collection:

```
products
```

Purpose:

Stores all products from campus shops.

---

## Product Schema

```json
{
 "productId": "",

 "shopId": "",


 "name": "",

 "description": "",


 "category": "",


 "imageUrl": "",


 "price": 0,


 "discount": 0,


 "finalPrice": 0,


 "stock": 0,


 "isAvailable": true,


 "preparationTime": "",


 "rating": 0,


 "totalReviews": 0,


 "createdAt": "",

 "updatedAt": ""
}
```

---

# 🖼 PRODUCT IMAGE STORAGE

Firebase Storage:

```
products/

    shopId/

        productId/

             image.jpg
```

---

# 🛒 CART COLLECTION

Collection:

```
carts
```

Purpose:

Temporary shopping cart.

---

Document:

```
carts/{userId}
```

---

## Cart Schema

```json
{
 "userId": "",

 "items": [],


 "totalItems": 0,


 "totalAmount": 0,


 "updatedAt": ""
}
```

---

## Cart Item

```json
{
 "productId": "",

 "productName": "",

 "imageUrl": "",

 "quantity": 1,

 "price": 0,

 "subtotal": 0
}
```

---

# 📦 ORDERS COLLECTION

Collection:

```
orders
```

Purpose:

Main transaction system.

---

# ORDER STATUS FLOW

```
PLACED

↓

ACCEPTED

↓

PREPARING

↓

READY

↓

PICKED_UP

↓

COMPLETED

↓

CANCELLED
```

---

# Order Schema

```json
{
 "orderId": "",


 "userId": "",


 "shopId": "",


 "items": [],


 "totalAmount": 0,


 "paymentId": "",


 "paymentStatus": "",


 "orderStatus": "PLACED",


 "pickupCode": "",


 "createdAt": "",


 "updatedAt": ""
}
```

---

# ORDER ITEMS

Inside order:

```json
[
 {
 "productId":"",
 "productName":"",
 "quantity":1,
 "price":0,
 "imageUrl":""
 }
]
```

---

# 🚚 ORDER TRACKING COLLECTION

Collection:

```
order_tracking
```

Purpose:

Real-time order progress.

---

Schema:

```json
{
 "trackingId":"",

 "orderId":"",

 "status":"",

 "message":"",

 "timestamp":""
}
```

---

Example:

```json
{
"status":"PREPARING",

"message":"Your order is being prepared"
}
```

---

# 📱 QR PICKUP SYSTEM

Collection:

```
pickup_verification
```

Purpose:

Secure order pickup.

Schema:

```json
{
 "orderId":"",

 "pickupCode":"",

 "isVerified":false,

 "verifiedBy":"",

 "verifiedAt":""
}
```

---

# 💳 PAYMENTS COLLECTION

Collection:

```
payments
```

Purpose:

Stores transaction details.

---

Schema:

```json
{
 "paymentId":"",

 "orderId":"",

 "userId":"",

 "amount":0,


 "method":"UPI",


 "transactionId":"",


 "status":"SUCCESS",


 "createdAt":""
}
```

---

# 🔔 NOTIFICATIONS COLLECTION

Collection:

```
notifications
```

Purpose:

Stores app notifications.

---

Schema:

```json
{
 "notificationId":"",

 "userId":"",

 "title":"",

 "message":"",

 "type":"ORDER_UPDATE",


 "isRead":false,


 "createdAt":""
}
```

---

Notification Types:

```
ORDER_UPDATE

PAYMENT_SUCCESS

PROMOTION

ANNOUNCEMENT

SYSTEM
```

---

# ⭐ REVIEWS COLLECTION

Collection:

```
reviews
```

Purpose:

Student feedback.

---

Schema:

```json
{
 "reviewId":"",

 "userId":"",

 "shopId":"",

 "productId":"",

 "rating":5,

 "comment":"",

 "createdAt":""
}
```

---

# ❤️ FAVORITES COLLECTION

Collection:

```
favorites
```

Purpose:

Stores favourite shops/products.

Schema:

```json
{
"userId":"",

"productId":"",

"createdAt":""
}
```

---

# 📊 ANALYTICS COLLECTION

Collection:

```
analytics
```

Purpose:

Business intelligence.

Stores:

- Total orders
- Revenue
- Popular products
- Peak ordering hours
- User activity


Schema:

```json
{
 "date":"",

 "totalOrders":0,

 "totalRevenue":0,

 "activeUsers":0,

 "popularProducts":[],

 "topShops":[]
}
```

---

# 🤖 FUTURE AI COLLECTIONS

## AI Recommendations

Collection:

```
ai_recommendations
```

Purpose:

Personalized food suggestions.

Schema:

```json
{
"userId":"",

"recommendedProducts":[],

"createdAt":""
}
```

---

## Demand Prediction

Collection:

```
ai_predictions
```

Purpose:

Predict:

- Food demand
- Peak hours
- Stock requirement


Schema:

```json
{
"productId":"",

"predictedDemand":0,

"date":""
}
```

---

# 🔐 FIRESTORE SECURITY MODEL

## Student Permissions

Allowed:

✅ Read products

✅ Create orders

✅ View own orders

✅ Manage own profile


Denied:

❌ Access other users


---

## Shop Owner Permissions

Allowed:

✅ Manage own products

✅ View own orders

✅ Update order status


Denied:

❌ Access other shops


---

## Admin Permissions

Allowed:

✅ Full platform management

✅ Analytics access

✅ User management

✅ Shop management


---

# ⚡ DATABASE PERFORMANCE RULES

Always use:

- Pagination
- Indexed queries
- Limited document size
- Efficient listeners


Optimize:

- Product loading
- Order tracking
- Notifications


Avoid:

❌ Listening to unnecessary collections

❌ Loading entire database

❌ Duplicate information


---

# 🔄 COMPLETE DATA FLOW

## Order Creation Flow

```
Student selects product

↓

Add to cart

↓

Checkout

↓

Payment success

↓

Create order document

↓

Shop receives order

↓

Kitchen updates status

↓

Firestore updates

↓

Notification sent

↓

Student tracks order

↓

QR pickup verification

↓

Order completed
```

---

# 🚀 FUTURE SCALABILITY

Database should support future features:

- AI chatbot assistant
- Smart recommendations
- Campus wallet
- Loyalty points
- Digital receipts
- Advanced analytics
- Demand forecasting
- Multi-campus support

---

# 🏆 FINAL DATABASE GOAL

The KSCOS database must provide:

✨ Fast experience  
⚡ Real-time communication  
🔐 Secure operations  
📈 Business intelligence  
🤖 AI-ready architecture


The database should be designed like a professional technology startup platform, not a simple student application.