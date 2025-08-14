#!/bin/bash

# Test script for push notification
echo "Testing push notification with SevenChat server..."

# Test device token (you need to replace this with a real device token from your iOS app)
DEVICE_TOKEN="test_device_token_here"

# Test notification payload
curl -X POST https://sevenchat.space/_matrix/push/v1/notify \
  -H "Content-Type: application/json" \
  -d '{
    "notification": {
      "id": "test_notification_123",
      "event_id": "test_event_123",
      "room_id": "test_room_123",
      "sender": "@testuser:sevenchat.space",
      "sender_display_name": "Test User",
      "room_name": "Test Room",
      "counts": {
        "unread": 1
      },
      "pusher_notification_client_identifier": "test_client_123"
    },
    "devices": [
      {
        "pushkey": "'$DEVICE_TOKEN'",
        "app_id": "io.sevenchat.sevenchat"
      }
    ]
  }'

echo ""
echo "Test completed. Check the server logs for results."
