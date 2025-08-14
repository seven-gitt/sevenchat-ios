#!/bin/bash

# Check iOS Push Configuration cho SevenChat
# Verify tất cả cấu hình iOS cần thiết cho push notifications

echo "📱 CHECKING iOS PUSH NOTIFICATION CONFIGURATION"
echo "=============================================="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo ""
echo -e "${BLUE}1. PROJECT CONFIGURATION${NC}"
echo "------------------------"

# Check app.yml
if [ -f "app.yml" ]; then
    echo -e "${GREEN}✅ app.yml found${NC}"
    
    BASE_BUNDLE=$(grep "BASE_BUNDLE_IDENTIFIER:" app.yml | awk '{print $2}')
    DEV_TEAM=$(grep "DEVELOPMENT_TEAM:" app.yml | awk '{print $2}')
    
    echo "   BASE_BUNDLE_IDENTIFIER: $BASE_BUNDLE"
    
    if [ -z "$DEV_TEAM" ] || [ "$DEV_TEAM" = "YOUR_TEAM_ID" ]; then
        echo -e "${RED}   ❌ DEVELOPMENT_TEAM not configured${NC}"
        echo -e "${YELLOW}   → Need to set your Apple Developer Team ID${NC}"
    else
        echo -e "${GREEN}   ✅ DEVELOPMENT_TEAM: $DEV_TEAM${NC}"
    fi
else
    echo -e "${RED}❌ app.yml not found${NC}"
fi

# Check project.yml
if [ -f "project.yml" ]; then
    APS_ENV=$(grep "APS_ENVIRONMENT:" project.yml | awk '{print $2}')
    echo -e "${GREEN}✅ project.yml found${NC}"
    echo "   APS_ENVIRONMENT: $APS_ENV"
else
    echo -e "${RED}❌ project.yml not found${NC}"
fi

echo ""
echo -e "${BLUE}2. BUNDLE IDENTIFIERS${NC}"
echo "-------------------"

echo "Expected Bundle IDs:"
echo "   Main App: io.sevenchat.sevenchat"
echo "   NSE: io.sevenchat.sevenchat.nse"
echo "   Share Extension: io.sevenchat.sevenchat.shareExtension"

# Check target configurations
if [ -f "ElementX/SupportingFiles/target.yml" ]; then
    echo -e "${GREEN}✅ Main app target config found${NC}"
else
    echo -e "${RED}❌ Main app target config missing${NC}"
fi

if [ -f "NSE/SupportingFiles/target.yml" ]; then
    echo -e "${GREEN}✅ NSE target config found${NC}"
else
    echo -e "${RED}❌ NSE target config missing${NC}"
fi

echo ""
echo -e "${BLUE}3. ENTITLEMENTS${NC}"
echo "---------------"

# Check main app entitlements
if [ -f "ElementX/SupportingFiles/ElementX.entitlements" ]; then
    echo -e "${GREEN}✅ Main app entitlements found${NC}"
    
    if grep -q "aps-environment" "ElementX/SupportingFiles/ElementX.entitlements"; then
        echo -e "${GREEN}   ✅ APNs environment configured${NC}"
    else
        echo -e "${RED}   ❌ APNs environment missing${NC}"
    fi
    
    if grep -q "com.apple.developer.usernotifications.communication" "ElementX/SupportingFiles/ElementX.entitlements"; then
        echo -e "${GREEN}   ✅ Communication notifications enabled${NC}"
    else
        echo -e "${YELLOW}   ⚠️  Communication notifications not found${NC}"
    fi
    
    if grep -q "com.apple.security.application-groups" "ElementX/SupportingFiles/ElementX.entitlements"; then
        echo -e "${GREEN}   ✅ App Groups configured${NC}"
    else
        echo -e "${RED}   ❌ App Groups missing${NC}"
    fi
else
    echo -e "${RED}❌ Main app entitlements not found${NC}"
fi

# Check NSE entitlements
if [ -f "NSE/SupportingFiles/NSE.entitlements" ]; then
    echo -e "${GREEN}✅ NSE entitlements found${NC}"
    
    if grep -q "com.apple.developer.usernotifications.filtering" "NSE/SupportingFiles/NSE.entitlements"; then
        echo -e "${GREEN}   ✅ Notification filtering enabled${NC}"
    else
        echo -e "${RED}   ❌ Notification filtering missing${NC}"
    fi
else
    echo -e "${RED}❌ NSE entitlements not found${NC}"
fi

echo ""
echo -e "${BLUE}4. XCODE PROJECT${NC}"
echo "---------------"

if [ -d "SevenChat.xcodeproj" ]; then
    echo -e "${GREEN}✅ Xcode project found${NC}"
    
    # Check if project was generated recently
    PROJECT_DATE=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M" "SevenChat.xcodeproj" 2>/dev/null)
    echo "   Last modified: $PROJECT_DATE"
    
    # Check if Package.resolved exists
    if [ -f "SevenChat.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved" ]; then
        echo -e "${GREEN}   ✅ Package dependencies resolved${NC}"
    else
        echo -e "${YELLOW}   ⚠️  Package.resolved missing - run xcodebuild -resolvePackageDependencies${NC}"
    fi
else
    echo -e "${RED}❌ Xcode project not found${NC}"
    echo -e "${YELLOW}   → Run 'xcodegen' to generate project${NC}"
fi

echo ""
echo -e "${BLUE}5. BACKGROUND MODES${NC}"
echo "-----------------"

# Check background modes in target.yml
if [ -f "ElementX/SupportingFiles/target.yml" ]; then
    if grep -q "UIBackgroundModes" "ElementX/SupportingFiles/target.yml"; then
        echo -e "${GREEN}✅ Background modes configured${NC}"
        
        if grep -A5 "UIBackgroundModes" "ElementX/SupportingFiles/target.yml" | grep -q "fetch"; then
            echo -e "${GREEN}   ✅ Background fetch enabled${NC}"
        fi
        
        if grep -A5 "UIBackgroundModes" "ElementX/SupportingFiles/target.yml" | grep -q "processing"; then
            echo -e "${GREEN}   ✅ Background processing enabled${NC}"
        fi
    else
        echo -e "${RED}❌ Background modes not configured${NC}"
    fi
fi

echo ""
echo -e "${BLUE}6. APPLE DEVELOPER REQUIREMENTS${NC}"
echo "------------------------------"

echo -e "${YELLOW}📋 To complete setup, you need:${NC}"
echo ""
echo "   🍎 Apple Developer Account:"
echo "   • Active membership (\$99/year)"
echo "   • Team ID for DEVELOPMENT_TEAM"
echo ""
echo "   📋 App IDs needed in Developer Portal:"
echo "   • io.sevenchat.sevenchat (with Push Notifications)"
echo "   • io.sevenchat.sevenchat.nse (with Push Notifications)"
echo ""
echo "   🔑 APNs Authentication:"
echo "   • Auth Key (.p8 file) - RECOMMENDED"
echo "   • OR APNs Certificates (.p12 files)"
echo ""
echo "   📄 Provisioning Profiles:"
echo "   • Development profile for main app"
echo "   • Development profile for NSE"
echo "   • Distribution profiles for production"

echo ""
echo -e "${BLUE}7. DEVICE REQUIREMENTS${NC}"
echo "---------------------"

echo -e "${YELLOW}📱 Testing Requirements:${NC}"
echo "   • iPhone/iPad thật (iOS 17.6+)"
echo "   • APNs KHÔNG hoạt động trên simulator"
echo "   • Device phải trust development certificate"
echo "   • Device phải enable Developer Mode (iOS 16+)"

echo ""
echo -e "${BLUE}8. NEXT STEPS${NC}"
echo "-------------"

echo ""
echo -e "${GREEN}If DEVELOPMENT_TEAM missing:${NC}"
echo "   1. Login vào developer.apple.com"
echo "   2. Copy Team ID từ Membership tab"
echo "   3. Update app.yml: DEVELOPMENT_TEAM: YOUR_TEAM_ID"
echo "   4. Run: xcodegen"

echo ""
echo -e "${GREEN}If App IDs chưa tạo:${NC}"
echo "   1. developer.apple.com → Certificates, Identifiers & Profiles"
echo "   2. Identifiers → App IDs → Create App ID"
echo "   3. Bundle ID: io.sevenchat.sevenchat"
echo "   4. Enable: Push Notifications, App Groups"
echo "   5. Repeat cho NSE với .nse suffix"

echo ""
echo -e "${GREEN}If APNs Auth Key chưa có:${NC}"
echo "   1. Keys → Create a Key"
echo "   2. Name: SevenChat APNs Key"
echo "   3. Enable: Apple Push Notifications service"
echo "   4. Download .p8 file và save Key ID"

echo ""
echo -e "${GREEN}Ready to test:${NC}"
echo "   1. Connect iPhone/iPad via USB"
echo "   2. Open SevenChat.xcodeproj in Xcode"
echo "   3. Select device từ device list"
echo "   4. Fix any signing issues"
echo "   5. Build & Run (Cmd+R)"
echo "   6. Allow notifications khi app hỏi"
echo "   7. Test với ./test_push_simulator.sh (local)"
echo "   8. Test real push bằng cách gửi message"

echo ""
echo -e "${BLUE}CONFIGURATION STATUS:${NC}"
if [ ! -z "$DEV_TEAM" ] && [ "$DEV_TEAM" != "YOUR_TEAM_ID" ]; then
    echo -e "${GREEN}✅ Ready to build to device${NC}"
else
    echo -e "${YELLOW}⚠️  Need to configure DEVELOPMENT_TEAM first${NC}"
fi

echo ""
echo -e "${GREEN}📖 For detailed instructions: cat iOS_Push_Configuration_Steps.md${NC}"
