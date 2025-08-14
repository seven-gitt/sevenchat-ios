#!/bin/bash

# Check APNs Configuration cho SevenChat
# Script để verify toàn bộ APNs setup

echo "🔍 CHECKING APNs CONFIGURATION FOR SEVENCHAT"
echo "============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}1. PROJECT CONFIGURATION${NC}"
echo "------------------------"

# Check project files
if [ -f "project.yml" ]; then
    echo -e "${GREEN}✅ project.yml found${NC}"
    APS_ENV=$(grep "APS_ENVIRONMENT:" project.yml | awk '{print $2}')
    echo "   APS_ENVIRONMENT: $APS_ENV"
else
    echo -e "${RED}❌ project.yml not found${NC}"
fi

if [ -f "app.yml" ]; then
    echo -e "${GREEN}✅ app.yml found${NC}"
    BASE_BUNDLE=$(grep "BASE_BUNDLE_IDENTIFIER:" app.yml | awk '{print $2}')
    echo "   BASE_BUNDLE_IDENTIFIER: $BASE_BUNDLE"
else
    echo -e "${RED}❌ app.yml not found${NC}"
fi

echo ""
echo -e "${BLUE}2. ENTITLEMENTS FILES${NC}"
echo "-------------------"

# Check entitlements
if [ -f "ElementX/SupportingFiles/ElementX.entitlements" ]; then
    echo -e "${GREEN}✅ Main app entitlements found${NC}"
    if grep -q "aps-environment" "ElementX/SupportingFiles/ElementX.entitlements"; then
        echo -e "${GREEN}   ✅ aps-environment configured${NC}"
    else
        echo -e "${RED}   ❌ aps-environment missing${NC}"
    fi
else
    echo -e "${RED}❌ Main app entitlements not found${NC}"
fi

if [ -f "NSE/SupportingFiles/NSE.entitlements" ]; then
    echo -e "${GREEN}✅ NSE entitlements found${NC}"
    if grep -q "usernotifications.filtering" "NSE/SupportingFiles/NSE.entitlements"; then
        echo -e "${GREEN}   ✅ usernotifications.filtering configured${NC}"
    else
        echo -e "${RED}   ❌ usernotifications.filtering missing${NC}"
    fi
else
    echo -e "${RED}❌ NSE entitlements not found${NC}"
fi

echo ""
echo -e "${BLUE}3. PUSH GATEWAY CONNECTIVITY${NC}"
echo "----------------------------"

# Test push gateway
echo "Testing https://sevenchat.space..."
if curl -s -I "https://sevenchat.space" > /dev/null; then
    echo -e "${GREEN}✅ Base URL accessible${NC}"
else
    echo -e "${RED}❌ Base URL not accessible${NC}"
fi

echo "Testing Matrix push endpoint..."
PUSH_ENDPOINT="https://sevenchat.space/_matrix/push/v1/notify"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$PUSH_ENDPOINT" \
    -H "Content-Type: application/json" \
    -d '{}')

if [ "$HTTP_CODE" = "400" ] || [ "$HTTP_CODE" = "405" ]; then
    echo -e "${GREEN}✅ Push endpoint responding (HTTP $HTTP_CODE)${NC}"
elif [ "$HTTP_CODE" = "000" ]; then
    echo -e "${RED}❌ Push endpoint timeout/unreachable${NC}"
else
    echo -e "${YELLOW}⚠️  Push endpoint responding with HTTP $HTTP_CODE${NC}"
fi

echo ""
echo -e "${BLUE}4. XCODE PROJECT STATUS${NC}"
echo "----------------------"

# Check if xcodeproj exists
if [ -d "SevenChat.xcodeproj" ]; then
    echo -e "${GREEN}✅ Xcode project found${NC}"
    
    # Check if Package.resolved exists
    if [ -f "SevenChat.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved" ]; then
        echo -e "${GREEN}✅ Package dependencies resolved${NC}"
    else
        echo -e "${YELLOW}⚠️  Package.resolved not found - run 'xcodebuild -resolvePackageDependencies'${NC}"
    fi
else
    echo -e "${RED}❌ Xcode project not found - run 'xcodegen'${NC}"
fi

echo ""
echo -e "${BLUE}5. CERTIFICATES (if available)${NC}"
echo "-----------------------------"

CERT_DIR="~/Desktop/sevenchat-certificates"
if [ -d "$CERT_DIR" ]; then
    echo -e "${GREEN}✅ Certificates directory found${NC}"
    echo "   Location: $CERT_DIR"
else
    echo -e "${YELLOW}⚠️  Certificates directory not found${NC}"
    echo "   Expected: $CERT_DIR"
fi

echo ""
echo -e "${BLUE}6. SIMULATOR vs DEVICE TESTING${NC}"
echo "------------------------------"
echo -e "${YELLOW}📝 Important Notes:${NC}"
echo "   • APNs works ONLY on real devices, not simulator"
echo "   • Simulator can test LOCAL push notifications only"
echo "   • Use ./test_push_simulator.sh for local testing"
echo "   • Use real device for end-to-end APNs testing"

echo ""
echo -e "${BLUE}7. NEXT STEPS${NC}"
echo "-------------"
echo "If any checks failed above:"
echo ""
echo "🔧 Fix project configuration:"
echo "   xcodegen"
echo "   xcodebuild -resolvePackageDependencies -project SevenChat.xcodeproj -scheme SevenChat"
echo ""
echo "📱 Test on device:"
echo "   1. Connect iPhone/iPad via USB"
echo "   2. Build & run app on device"
echo "   3. Check Xcode Console for notification logs"
echo ""
echo "🚀 Test push notifications:"
echo "   1. Enable notifications in app"
echo "   2. Put app in background"
echo "   3. Send message from another client"
echo "   4. Check for notification"
echo ""
echo "📖 For detailed setup instructions:"
echo "   cat APNs_Configuration_Guide.md"

echo ""
echo -e "${GREEN}✅ APNs Configuration Check Complete!${NC}"
