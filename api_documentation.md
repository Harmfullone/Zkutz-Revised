# API Gateway Documentation

**Base URL:** `http://api.zkutz.com`

---

## Auth Service

### 1. Auth Register

- **Method:** `POST`
- **Endpoint:** `/auth/register`
- **Request Body:**
  ```json
  {
    "email": "tesyt@gmail.com",
    "mobile_number": "+917382011668",
    "user_role": "user"
  }
  ```

---

### 2. Login OTP Sender (Step 1)

- **Method:** `POST`
- **Endpoint:** `/auth/login-step-1`
- **Request Body:**
  ```json
  {
    "username": "mycreations2015@gmail.com",
    "user_role": "user"
  }
  ```
- **Description:** Sends OTP to user's registered email or mobile

---

### 3. Login OTP Validate (Step 2)

- **Method:** `POST`
- **Endpoint:** `/auth/login-step-2`
- **Request Body:**
  ```json
  {
    "username": "mycreations2015@gmail.com",
    "otp_value": "346258",
    "isLoginMethodEmail": true
  }
  ```
- **Description:** Validates OTP and completes login

---

### 4. Generate Email OTP

- **Method:** `POST`
- **Endpoint:** `/auth/`
- **Request Body:**
  ```json
  {
    "email": "mycreations2015@gmail.com"
  }
  ```

---

### 5. Generate Mobile OTP

- **Method:** `POST`
- **Endpoint:** `/auth/generate-mobile-otp`
- **Request Body:**
  ```json
  {
    "mobile_number": "+919381749159"
  }
  ```

---

### 6. Verify Email

- **Method:** `POST`
- **Endpoint:** `/auth/verify-email`
- **Request Body:**
  ```json
  {
    "email": "mycreations2015@gmail.com",
    "otp": "808901"
  }
  ```

---

### 7. Verify Mobile

- **Method:** `POST`
- **Endpoint:** `/auth/verify-mobile`
- **Request Body:**
  ```json
  {
    "mobile_number": "+919381749159",
    "otp": "211503"
  }
  ```

---

### 8. Check Session

- **Method:** `POST`
- **Endpoint:** `/api/auth/check-session`
- **Headers:** `Authorization: Bearer {{token}}`
- **Description:** Verify current authentication session
- **Response Codes:**
  - `200 OK` - Session is valid
  - `401 Unauthorized` - Session expired or invalid

---

## Barber API

### Booking

#### 1. Get Available Slots

- **Method:** `GET`
- **Endpoint:** `/api/booking/shop/{{shop_id}}/slots`

---

#### 2. Create Booking

- **Method:** `POST`
- **Endpoint:** `/api/booking/shop/{{shop_id}}/create`
- **Request Body:**
  ```json
  {
    "service_ids": ["{{service_id}}"],
    "date": "2024-09-20",
    "time": "10:00:00",
    "user_id": "{{user_id}}",
    "total_price": 1000
  }
  ```

---

#### 3. Update Booking Status

- **Method:** `POST`
- **Endpoint:** `/api/booking/update_booking_status`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "booking_id": "{{booking_id}}",
    "status": "2"
  }
  ```

---

#### 4. Get Shop Upcoming Bookings

- **Method:** `GET`
- **Endpoint:** `/api/booking/shop/{{shop_id}}/get_bookings?status=1`

---

#### 5. Get All Bookings

- **Method:** `GET`
- **Endpoint:** `/api/booking/shop/{{shop_id}}/get_all_bookings`
- **Headers:** Authorization required

---

### Shop Service

#### 1. Create Shop Service

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/add-service`
- **Content-Type:** `multipart/form-data`

---

#### 2. Update Shop Service

- **Method:** `PUT`
- **Endpoint:** `/api/shop/{{shop_id}}/service/{{service_id}}/update-service`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "name": "Waxing123",
    "description": "Updated description 1",
    "price": 19.99,
    "duration": 45
  }
  ```

---

#### 3. Create Shop Preferences

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/create-preferences`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "booking_enable": true,
    "confirmation_required": true,
    "disable_weekend": true,
    "start_time": "09:00:00",
    "end_time": "17:00:00",
    "period_of_each_booking": "30",
    "max_booking_per_time": 3
  }
  ```

---

#### 4. Update Shop Preferences

- **Method:** `PUT`
- **Endpoint:** `/api/shop/{{shop_id}}/update-preferences`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "booking_enable": false,
    "confirmation_required": true,
    "start_time": "10:00:00",
    "end_time": "18:00:00",
    "max_booking_per_day": 0,
    "period_of_each_booking": ""
  }
  ```

---

#### 5. Disable Time Slot

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/disable-slot`
- **Request Body:**
  ```json
  {
    "time": "10:00"
  }
  ```

---

### Shop Profile

#### 1. Create Shop Profile

- **Method:** `POST`
- **Endpoint:** `/api/shop/create-profile`
- **Content-Type:** `multipart/form-data`

---

#### 2. Update Shop Profile

- **Method:** `PUT`
- **Endpoint:** `/api/shop/{{shop_id}}/update-profile`
- **Content-Type:** `multipart/form-data`

---

### Shop Barber Management

#### 1. Create Barber Details

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/create-barber-details`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "barber_name": "John Doe",
    "phone_number": "+123456780"
  }
  ```

---

#### 2. Get All Barbers

- **Method:** `GET`
- **Endpoint:** `/api/shop/{{shop_id}}/get-barbers`
- **Headers:** Authorization required

---

#### 3. Update Barber Details

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/{{barber_id}}/update-barber-details`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "barber_name": "John Doe",
    "phone_number": "+123456780"
  }
  ```

---

#### 4. Delete Barber Details

- **Method:** `POST`
- **Endpoint:** `/api/shop/{{shop_id}}/{{barber_id}}/delete-barber-details`
- **Headers:** Authorization required

---

#### 5. Shop Earnings

- **Method:** `GET`
- **Endpoint:** `/api/shop/{{shop_id}}/earnings`

---

## User API

### 1. Register User

- **Method:** `POST`
- **Endpoint:** `/api/user/register`
- **Content-Type:** `multipart/form-data`

---

### 2. Create User Profile

- **Method:** `POST`
- **Endpoint:** `/api/user/{{user_id}}/profile/create`
- **Content-Type:** `multipart/form-data`

---

### 3. Update User Profile

- **Method:** `PUT`
- **Endpoint:** `/api/user/{{user_id}}/profile/update`
- **Content-Type:** `multipart/form-data`

---

### 4. Get User Bookings

- **Method:** `GET`
- **Endpoint:** `/api/user/{{user_id}}/get-bookings`

---

### 5. Create User Bookmark

- **Method:** `POST`
- **Endpoint:** `/api/user/{{user_id}}/create-bookmark`
- **Request Body:**
  ```json
  {
    "shop_id": "{{shop_id}}",
    "bookmark_flag": true
  }
  ```

---

### 6. Get User Bookmarks

- **Method:** `GET`
- **Endpoint:** `/api/user/{{user-id}}/bookmarks?page=1&page_size=2`

---

### 7. Add Shop Review

- **Method:** `POST`
- **Endpoint:** `/api/shop-settings/shop/{{shop_id}}/add-review`
- **Request Body:**
  ```json
  {
    "review_body": "Yoyo",
    "rating": 5
  }
  ```

---

## App API

### 1. Get Shop Details

- **Method:** `GET`
- **Endpoint:** `/api/app/shop/{{shop_id}}/get_shop_details`

---

### 2. List Shop Services

- **Method:** `GET`
- **Endpoint:** `/api/app/shop/{{shop_id}}/services?page=1&per_page=5`

---

### 3. List Shop Reviews

- **Method:** `GET`
- **Endpoint:** `/api/app/shop/{{shop_id}}/reviews?page=1&per_page=5`

---

### 4. Get Nearby Shops

- **Method:** `GET`
- **Endpoint:** `/api/app/user/{{user_id}}/get_shops_nearby`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "latitude": 12.974,
    "longitude": 77.597,
    "page": 1,
    "per_page": 10
  }
  ```

---

### 5. Sort Shops by Distance/Cost

- **Method:** `GET`
- **Endpoint:** `/api/app/sort_shops?latitude=12.9716&longitude=77.5946&sort_type=cost&page=1&page_size=10`
- **Headers:** Authorization required

---

### 6. Filter Shops by Distance/Cost

- **Method:** `GET`
- **Endpoint:** `/api/app/filter_shops?latitude=12.9716&longitude=77.5946&distance_range=0,10000&page=1&page_size=10&cost_range=1,3000&shop_name=`
- **Headers:** Authorization required

---

## Admin API

### Tax Management

#### 1. Create Tax Detail

- **Method:** `POST`
- **Endpoint:** `/api/billing/create_tax_detail`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "tax_id": "GST002",
    "tax_name": "SGST",
    "tax_percentage": "9.00"
  }
  ```

---

#### 2. Update Tax Detail

- **Method:** `PUT`
- **Endpoint:** `/api/billing/update_tax_detail`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "tax_id": "GST002",
    "tax_name": "SGST",
    "tax_percentage": "9.00"
  }
  ```

---

#### 3. Get All Tax Details

- **Method:** `GET`
- **Endpoint:** `/api/billing/get_tax_details`

---

### Coupon Management

#### 1. Create Coupon

- **Method:** `POST`
- **Endpoint:** `/api/billing/create_coupon`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "discount_percentage": 10,
    "expiration_date": "2025-12-31",
    "description": "Special holiday discount",
    "terms_and_conditions": "Valid only once per user.",
    "is_active": true
  }
  ```

---

#### 2. Update Coupon

- **Method:** `PUT`
- **Endpoint:** `/api/billing/update_coupon/{{coupon_id}}`
- **Headers:** Authorization required
- **Request Body:**
  ```json
  {
    "discount_percentage": 15,
    "expiration_date": "2025-12-31",
    "description": "Special holiday discount 1",
    "terms_and_conditions": "Valid only once per user.",
    "is_active": true
  }
  ```

---

## Billing API

### 1. Calculate Cart Value

- **Method:** `GET`
- **Endpoint:** `/api/billing/cal_cart_value`
- **Request Body:**
  ```json
  {
    "gross_cost": 200,
    "other_charges": 50
  }
  ```

---

## Payment API

### 1. Payment Handler

- **Method:** `GET`
- **Endpoint:** `/api/payment/payment_handler`
- **Request Body:**
  ```json
  {
    "razorpay_payment_id": "",
    "razorpay_order_id": "",
    "razorpay_signature": ""
  }
  ```

---

## Environment Variables

| Variable     | Value                               |
| ------------ | ----------------------------------- |
| `url`        | `http://api.zkutz.com`              |
| `token`      | Bearer token (obtained after login) |
| `shop_id`    | Shop ID from the system             |
| `user_id`    | User ID from the system             |
| `service_id` | Service ID from the system          |
| `booking_id` | Booking ID from the system          |
| `barber_id`  | Barber ID from the system           |
| `coupon_id`  | Coupon ID from the system           |

---

## Authentication

Most endpoints require a Bearer token in the Authorization header:

```
Authorization: Bearer {{token}}
```

---

## Notes

- All timestamps should be in ISO 8601 format or as specified in the API
- Phone numbers should include country codes (e.g., +91 for India)
- Pagination uses `page` and `per_page` (or `page_size`) parameters
- File uploads use `multipart/form-data` content type
