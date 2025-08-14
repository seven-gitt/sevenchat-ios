#!/bin/bash

# Check Server APNs Configuration
# Verify server có APNs credentials hay chưa

echo "🔍 CHECKING SERVER APNs CONFIGURATION"
echo "===================================="

SERVER="sevenchat.space"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo ""
echo -e "${BLUE}Testing server APNs setup for: $SERVER${NC}"
echo ""

# Test 1: Basic push gateway
echo "1. Testing push gateway response..."
PUSH_RESPONSE=$(curl -s -X POST "https://$SERVER/_matrix/push/v1/notify" \
    -H "Content-Type: application/json" \
    -d '{}')

if echo "$PUSH_RESPONSE" | grep -q "rejected"; then
    echo -e "${GREEN}✅ Push gateway responding correctly${NC}"
else
    echo -e "${RED}❌ Push gateway not responding correctly${NC}"
    echo "Response: $PUSH_RESPONSE"
fi

# Test 2: Test with invalid push key to see error handling
echo ""
echo "2. Testing APNs configuration (with test payload)..."
TEST_PAYLOAD='{
  "notification": {
    "id": "test_$(date +%s)",
    "room_id": "!test:sevenchat.space",
    "event_id": "$test_event_id",
    "sender": "@test:sevenchat.space",
    "type": "m.room.message",
    "content": {
      "msgtype": "m.text", 
      "body": "Test message"
    },
    "devices": [
      {
        "app_id": "io.sevenchat.sevenchat.ios.prod",
        "pushkey": "test_device_token_base64",
        "pushkey_ts": $(date +%s)
      }
    ]
  }
}'

APNs_TEST_RESPONSE=$(curl -s -X POST "https://$SERVER/_matrix/push/v1/notify" \
    -H "Content-Type: application/json" \
    -d "$TEST_PAYLOAD")

echo "Response: $APNs_TEST_RESPONSE"

# Analyze response for APNs-related clues
if echo "$APNs_TEST_RESPONSE" | grep -q "rejected"; then
    REJECTED_COUNT=$(echo "$APNs_TEST_RESPONSE" | jq '.rejected | length' 2>/dev/null || echo "unknown")
    echo -e "${GREEN}✅ Server processed request (rejected: $REJECTED_COUNT)${NC}"
    
    if [ "$REJECTED_COUNT" = "0" ]; then
        echo -e "${GREEN}   → Server attempted to send to APNs${NC}"
    else
        echo -e "${YELLOW}   → Server rejected some notifications (normal for test data)${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Unexpected response format${NC}"
fi

echo ""
echo -e "${BLUE}3. What this tells us about APNs config:${NC}"
echo ""

if echo "$APNs_TEST_RESPONSE" | grep -q "rejected"; then
    echo -e "${GREEN}✅ Push gateway is functional${NC}"
    echo -e "${GREEN}✅ Server can process push requests${NC}"
    echo ""
    echo -e "${YELLOW}📋 To confirm APNs credentials are working:${NC}"
    echo "   • Server admin needs to check push gateway logs"
    echo "   • Test with real device token from iOS app"
    echo "   • Monitor for APNs connection errors in server logs"
else
    echo -e "${RED}❌ Push gateway may have configuration issues${NC}"
fi

echo ""
echo -e "${BLUE}4. APNs Auth Key Requirements (Server-side):${NC}"
echo ""
echo "Server sevenchat.space needs:"
echo "   📄 APNs Auth Key (.p8 file)"
echo "   🔑 Key ID (from Apple Developer Portal)"
echo "   👥 Team ID (from Apple Developer Portal)"
echo "   📦 Topic/Bundle ID: io.sevenchat.sevenchat"
echo ""
echo "Example server config:"
echo "   apns_auth_key_path: /path/to/AuthKey_XXXXXXXXXX.p8"
echo "   apns_key_id: XXXXXXXXXX"
echo "   apns_team_id: C828KUUV54"
echo "   apns_topic: io.sevenchat.sevenchat"

echo ""
echo -e "${BLUE}5. iOS App Requirements (Client-side):${NC}"
echo ""
echo "iOS app chỉ cần:"
echo "   ✅ Correct bundle ID: io.sevenchat.sevenchat"
echo "   ✅ Push notifications entitlement"
echo "   ✅ Valid provisioning profile"
echo "   ✅ Device token registration với server"

echo ""
echo -e "${YELLOW}📝 NOTE: APNs Auth Key (.p8) NEVER goes in iOS project!${NC}"
echo "   • .p8 file stays on server only"
echo "   • iOS app just needs proper entitlements and bundle ID"
echo "   • Device token connects iOS app to server's APNs config"

echo ""
echo -e "${GREEN}✅ Server APNs check complete!${NC}"
