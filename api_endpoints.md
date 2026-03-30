# User App API Documentation

## Overview
**Total User App Endpoints: 11**

This documentation covers all API endpoints for the User App in the Barber Booking System.

---

## Table of Contents
1. [Authentication Endpoints](#authentication-endpoints) (3 endpoints)
2. [User Profile Endpoints](#user-profile-endpoints) (3 endpoints)
3. [User Review Endpoints](#user-review-endpoints) (2 endpoints)
4. [User Booking Endpoints](#user-booking-endpoints) (1 endpoint)
5. [User Bookmark Endpoints](#user-bookmark-endpoints) (2 endpoints)

---

## Authentication Endpoints

### 1. Register User
**Endpoint:** `POST {{url}}/api/user/register`

**Description:** Register a new user in the system

**Request Type:** `form-data`

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| email | string | User's email address |
| mobile_number | string | User's mobile number |

**Example Request:**
```
email: yoyo1
mobile_number: 1234560021
```

**Response:** User registration confirmation with user_id

---

### 2. Generate Email OTP
**Endpoint:** `POST {{url}}/auth/generate-email-otp`

**Description:** Generate OTP for email verification

**Request Type:** `raw (JSON)`

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| email | string | User's email address |

**Example Request:**
```json
{
    "email": "mycreations2015@gmail.com"
}
```

---

### 3. Verify Email
**Endpoint:** `POST {{url}}/auth/verify-email`

**Description:** Verify user's email with OTP

**Request Type:** `raw (JSON)`

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| email | string | User's email address |
| otp | string | OTP received on email |

**Example Request:**
```json
{
    "email": "mycreations2015@gmail.com",
    "otp": "808901"
}
```

---

## User Profile Endpoints

### 4. Create User Profile
**Endpoint:** `POST {{url}}/api/user/{{user_id}}/profile/create`

**Description:** Create user profile with personal details

**Request Type:** `form-data`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| first_name | string | User's first name |
| last_name | string | User's last name |
| profile_picture | file | User's profile picture (image file) |

**Example Request:**
```
first_name: kanna
last_name: karthik
profile_picture: [image file]
```

---

### 5. Update User Profile
**Endpoint:** `PUT {{url}}/api/user/{{user_id}}/profile/update`

**Description:** Update existing user profile

**Request Type:** `form-data`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Optional Fields:**
| Field | Type | Description |
|-------|------|-------------|
| first_name | string | User's first name |
| last_name | string | User's last name |
| profile_picture | file | User's profile picture (image file) |

**Example Request:**
```
first_name: yoyo
last_name: hello
profile_picture: [image file]
```

---

### 6. Get User Details
**Endpoint:** `GET {{url}}/api/user/{{user_id}}/get-bookings`

**Description:** Retrieve user details and information

**Request Type:** `GET`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Response:** User profile information

---

## User Review Endpoints

### 7. Add Shop Review
**Endpoint:** `POST {{url}}/api/shop/{{shop_id}}/add-review`

**Description:** Add a review and rating for a shop

**Request Type:** `raw (JSON)`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| shop_id | string (UUID) | Unique shop identifier |

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| user_id | string (UUID) | Unique user identifier |
| review_body | string | Review text content |
| rating | integer | Rating value (1-5) |

**Example Request:**
```json
{
    "user_id": "{{user_id}}",
    "review_body": "Yoyo",
    "rating": 5
}
```

---

### 8. Add Shop Service Review
**Endpoint:** `POST {{url}}/api/shop/shop-service/{{service_id}}/add-shop-service-review`

**Description:** Add a review and rating for a specific shop service

**Request Type:** `raw (JSON)`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| service_id | string (UUID) | Unique service identifier |

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| user_id | string (UUID) | Unique user identifier |
| review_body | string | Review text content |
| rating | integer | Rating value (1-5) |

**Example Request:**
```json
{
    "user_id": "{{user_id}}",
    "review_body": "Yoyo",
    "rating": 5
}
```

---

## User Booking Endpoints

### 9. Get User Bookings
**Endpoint:** `GET {{url}}/api/user/{{user_id}}/get-bookings`

**Description:** Retrieve all bookings made by the user

**Request Type:** `GET`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Response:** List of user bookings with details

---

## User Bookmark Endpoints

### 10. Create Bookmark
**Endpoint:** `POST {{url}}/api/user/{{user_id}}/create-bookmark`

**Description:** Add or remove a shop from user's bookmarks

**Request Type:** `raw (JSON)`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Required Fields:**
| Field | Type | Description |
|-------|------|-------------|
| shop_id | string (UUID) | Shop to bookmark/unbookmark |
| bookmark_flag | boolean | true to bookmark, false to remove |

**Example Request:**
```json
{
    "shop_id": "{{shop_id}}",
    "bookmark_flag": true
}
```

---

### 11. Get User Bookmarks
**Endpoint:** `GET {{url}}/api/user/{{user_id}}/bookmarks`

**Description:** Retrieve all bookmarked shops for the user

**Request Type:** `GET`

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| user_id | string (UUID) | Unique user identifier |

**Query Parameters:**
| Parameter | Type | Description | Required |
|-----------|------|-------------|----------|
| page | integer | Page number for pagination | Yes |
| page_size | integer | Number of items per page | Yes |

**Example Request:**
```
GET {{url}}/api/user/{{user_id}}/bookmarks?page=1&page_size=2
```

**Response:** Paginated list of bookmarked shops

---

## General Notes

### Authentication
- Most endpoints require Bearer token authentication
- Add header: `Authorization: Bearer {{token}}`

### Base URL
- Production: `http://dev.zkutz.com`
- Replace `{{url}}`, `{{user_id}}`, `{{shop_id}}`, `{{service_id}}` with actual values

### Response Format
All endpoints return JSON responses with appropriate HTTP status codes:
- 200: Success
- 400: Bad Request
- 401: Unauthorized
- 404: Not Found
- 500: Server Error

### Data Types
- **UUID**: Universally Unique Identifier (e.g., `8d0a6bb6-bf4b-4c0b-8a76-123456789abc`)
- **String**: Text data
- **Integer**: Whole numbers
- **Boolean**: true/false
- **File**: Binary file upload (images, documents)

---

## Integration Checklist

- [ ] Set up base URL configuration
- [ ] Implement authentication flow (register, OTP, verify)
- [ ] Handle user profile creation and updates
- [ ] Implement review submission functionality
- [ ] Set up booking retrieval
- [ ] Implement bookmark management
- [ ] Add error handling for all endpoints
- [ ] Implement token refresh mechanism
- [ ] Add loading states for async operations
- [ ] Implement proper file upload handling for profile pictures