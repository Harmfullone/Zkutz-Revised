# Postman API Testing Guide

## Setup

### 1. Import Environment Variables

Create a new Environment in Postman with these variables:

| Variable | Initial Value | Current Value |
|----------|--------------|---------------|
| `url` | `http://api.zkutz.com` | `http://api.zkutz.com` |
| `token` | *(leave empty)* | *(will be set after login)* |
| `user_id` | *(leave empty)* | *(will be set after login)* |
| `shop_id` | *(test shop id)* | *(test shop id)* |

### 2. Set Headers for All Requests

Go to your collection settings and add these headers:

```
Content-Type: application/json
Accept: application/json
```

---

## Testing Authentication Flow

### Step 1: Register a New User

**Request:**
```
POST {{url}}/auth/register
```

**Body (raw JSON):**
```json
{
  "email": "testuser@gmail.com",
  "mobile_number": "+919876543210",
  "user_role": "user"
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "message": "User registered successfully"
}
```

**Common Errors:**
- `400 Bad Request` - User already exists
- `422 Unprocessable Entity` - Invalid email/mobile format

---

### Step 2: Login - Send OTP

**Request:**
```
POST {{url}}/auth/login-step-1
```

**Body (raw JSON):**
```json
{
  "username": "testuser@gmail.com",
  "user_role": "user"
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "message": "OTP sent successfully"
}
```

**Common Errors:**
```json
// 400 - User doesn't exist
{
  "message": {
    "message": "User does not exist with this Email."
  }
}

// 400 - User has no access
{
  "message": {
    "message": "User has no access for this page."
  }
}
```

**Troubleshooting:**
1. ✅ Make sure the email/mobile is registered first
2. ✅ Check if `user_role` is correct ("user" for customer app)
3. ✅ Verify the username format (email should have @ symbol)

---

### Step 3: Login - Verify OTP

**Request:**
```
POST {{url}}/auth/login-step-2
```

**Body (raw JSON):**
```json
{
  "username": "testuser@gmail.com",
  "otp_value": "123456",
  "isLoginMethodEmail": true
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "user-uuid-here",
    "email": "testuser@gmail.com",
    "mobile_number": "+919876543210"
  }
}
```

**After successful login:**
1. Copy the `token` from response
2. Save it to environment variable: `{{token}}`
3. Copy the `user.id` and save to: `{{user_id}}`

**Set in Tests tab (auto-save token):**
```javascript
if (pm.response.code === 200) {
    var jsonData = pm.response.json();
    pm.environment.set("token", jsonData.token);
    pm.environment.set("user_id", jsonData.user.id);
}
```

**Common Errors:**
```json
// 400 - Invalid OTP
{
  "message": "Invalid OTP"
}

// 400 - OTP expired
{
  "message": "OTP has expired"
}
```

---

### Step 4: Check Session

**Request:**
```
POST {{url}}/api/auth/check-session
```

**Headers:**
```
Authorization: Bearer {{token}}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "message": "Session is valid",
  "user": {
    "id": "user-uuid-here",
    "email": "testuser@gmail.com"
  }
}
```

**Common Errors:**
```json
// 401 - Unauthorized
{
  "message": "Invalid or expired token"
}
```

---

## Testing App APIs

### Get Nearby Shops

**Request:**
```
GET {{url}}/api/app/user/{{user_id}}/get_shops_nearby
```

**Headers:**
```
Authorization: Bearer {{token}}
Content-Type: application/json
```

**Body (raw JSON):**
```json
{
  "latitude": 12.9740,
  "longitude": 77.5970,
  "page": 1,
  "per_page": 10
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "shops": [
    {
      "id": "shop-uuid",
      "name": "Test Barbershop",
      "distance": 2.5,
      "rating": 4.5
    }
  ],
  "total": 15,
  "page": 1,
  "per_page": 10
}
```

---

### Get Shop Details

**Request:**
```
GET {{url}}/api/app/shop/{{shop_id}}/get_shop_details
```

**No authentication required**

**Expected Response (200 OK):**
```json
{
  "success": true,
  "shop": {
    "id": "shop-uuid",
    "name": "Test Barbershop",
    "address": "123 Main St",
    "phone": "+919876543210",
    "rating": 4.5,
    "services": []
  }
}
```

---

### Create Booking

**Request:**
```
POST {{url}}/api/booking/shop/{{shop_id}}/create
```

**Headers:**
```
Authorization: Bearer {{token}}
Content-Type: application/json
```

**Body (raw JSON):**
```json
{
  "service_ids": ["service-uuid-1", "service-uuid-2"],
  "date": "2026-02-10",
  "time": "10:00:00",
  "user_id": "{{user_id}}",
  "total_price": 1000
}
```

**Expected Response (200 OK):**
```json
{
  "success": true,
  "message": "Booking created successfully",
  "booking": {
    "id": "booking-uuid",
    "status": "pending",
    "date": "2026-02-10",
    "time": "10:00:00"
  }
}
```

**Common Errors:**
```json
// 400 - Slot not available
{
  "message": "Time slot is not available"
}

// 400 - Invalid date
{
  "message": "Cannot book for past dates"
}
```

---

## Common Error Response Formats

### 400 Bad Request
```json
{
  "message": {
    "message": "Detailed error message here"
  }
}
```

### 401 Unauthorized
```json
{
  "message": "Authentication required"
}
```

### 404 Not Found
```json
{
  "message": "Resource not found"
}
```

### 500 Internal Server Error
```json
{
  "message": "Internal server error"
}
```

---

## Debugging Tips

### 1. Check Request Format

In Postman Console (View → Show Postman Console):
- Verify the actual URL being called
- Check headers are correctly set
- Ensure JSON body is valid

### 2. Common Issues

**Issue: 400 - "User does not exist"**
- Solution: Register the user first using `/auth/register`

**Issue: 401 - "Unauthorized"**
- Solution: Make sure token is set in Authorization header
- Check token hasn't expired
- Verify token format: `Bearer <token>`

**Issue: 404 - "Not Found"**
- Solution: Check the endpoint URL is correct
- Verify the base URL in environment variables

**Issue: Nested message structure**
- Some endpoints return: `{message: {message: "actual message"}}`
- Look for the inner `message` field

### 3. Pre-request Script (Auto-add token)

Add this to your Collection's Pre-request Script:

```javascript
// Auto-add Authorization header if token exists
var token = pm.environment.get("token");
if (token) {
    pm.request.headers.add({
        key: 'Authorization',
        value: 'Bearer ' + token
    });
}
```

### 4. Test Script (Auto-validate responses)

Add this to your Collection's Tests:

```javascript
// Check response status
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

// Check response time
pm.test("Response time is less than 2000ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(2000);
});

// Check success field
pm.test("Success is true", function () {
    var jsonData = pm.response.json();
    pm.expect(jsonData.success).to.eql(true);
});
```

---

## Testing Workflow

### Complete Login Flow Test

1. ✅ Register user → Save credentials
2. ✅ Send OTP → Check success message
3. ✅ Verify OTP → Save token and user_id
4. ✅ Check session → Verify token works
5. ✅ Make authenticated request → Test API access

### Test Different Scenarios

**Valid Flow:**
```
Register → Login Step 1 → Login Step 2 → Success ✓
```

**Invalid Email:**
```
Login Step 1 (wrong email) → Error: User does not exist ✗
```

**Invalid OTP:**
```
Login Step 2 (wrong OTP) → Error: Invalid OTP ✗
```

**Expired Token:**
```
Check Session (old token) → Error: 401 Unauthorized ✗
```

---

## Export/Import Collection

### Export Your Tests
1. Click on collection → Three dots → Export
2. Choose Collection v2.1
3. Save the JSON file

### Share with Team
1. Import the JSON file in Postman
2. Create environment with correct variables
3. Run the collection

---

## Quick Reference Card

```
Base URL: http://api.zkutz.com

Auth Endpoints:
├─ POST /auth/register
├─ POST /auth/login-step-1
├─ POST /auth/login-step-2
└─ POST /api/auth/check-session

App Endpoints:
├─ GET /api/app/user/{user_id}/get_shops_nearby
├─ GET /api/app/shop/{shop_id}/get_shop_details
├─ GET /api/app/shop/{shop_id}/services
└─ POST /api/booking/shop/{shop_id}/create

Headers:
├─ Content-Type: application/json
├─ Accept: application/json
└─ Authorization: Bearer {token}
```
