#!/bin/bash

echo "Testing device token registration with SevenChat server..."

# Test device token (32 bytes hex string - typical APNS device token)
DEVICE_TOKEN="1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef"

# Test pusher registration payload
curl -X POST https://sevenchat.space/_matrix/client/v3/pushers/set \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{
    "pushkey": "'$DEVICE_TOKEN'",
    "kind": "http",
    "app_id": "io.sevenchat.sevenchat",
    "app_display_name": "SevenChat (iOS)",
    "device_display_name": "iPhone Test",
    "profile_tag": "test_profile",
    "lang": "en",
    "data": {
      "url": "https://sevenchat.space/_matrix/push/v1/notify",
      "format": "event_id_only",
      "default_payload": "{\"aps\":{\"alert\":{\"title\":\"SevenChat\",\"body\":\"Bạn có tin nhắn mới\"},\"mutable-content\":1}}"
    }
  }'

echo ""
echo "Test completed. Check the server logs for results."
