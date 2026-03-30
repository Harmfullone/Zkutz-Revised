#!/bin/bash

# Test Shop Creation with curl
# This matches the Postman request structure

TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VyX2lkIjoiMTQ2YjIxODctYmQxYS00NTEyLTlmODMtMzZkMzY4YjE0YWUyIiwidXNlcl9yb2xlIjoibWVyY2hhbnQiLCJpYXQiOjE3NzA2NTgzNjcsImV4cCI6MTc3NDI1ODM2N30.3w-KBT1wCba90EB9w6m7qqfNl3JNc9gKhYVEXO3axtk"
USER_ID="146b2187-bd1a-4512-9f83-36d368b14ae2"

echo "============================================"
echo "Testing Shop Creation API"
echo "============================================"
echo ""
echo "Token: ${TOKEN:0:50}..."
echo "User ID: $USER_ID"
echo ""

# Create a test image file first
echo "Creating test image..."
convert -size 100x100 xc:blue /tmp/test_shop.jpg 2>/dev/null || touch /tmp/test_shop.jpg

curl --location 'http://api.zkutz.com/api/shop/create-profile' \
  --header "Authorization: Bearer $TOKEN" \
  --form 'shop_name="Super Styles"' \
  --form 'about_us="run by Super User"' \
  --form 'email="superuser@123.com"' \
  --form 'phone_number="6868686868"' \
  --form 'address="Station1"' \
  --form 'latitude="12.9716"' \
  --form 'longitude="77.5946"' \
  --form 'files=@"/tmp/test_shop.jpg"' \
  --form 'venue_amenities="venue1"' \
  --form 'venue_amenities="venue2"' \
  --form "user_id=$USER_ID" \
  --form 'country="india"' \
  --form 'landmark="park"' \
  --form 'pincode="57689"' \
  --form 'shopnumber="465473989"' \
  --form 'state="kahi"' \
  --verbose

echo ""
echo "============================================"
echo "Test Complete"
echo "============================================"
