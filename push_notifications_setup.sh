#!/bin/bash

# SevenChat Push Notifications Setup - Complete Guide
# One-stop script cho toàn bộ push notification setup

echo "🚀 SEVENCHAT PUSH NOTIFICATIONS SETUP"
echo "====================================="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

echo ""
echo -e "${PURPLE}📋 OVERVIEW${NC}"
echo "----------"
echo "This script helps you setup push notifications for SevenChat."
echo "Push notifications require both server and iOS configuration."
echo ""

echo -e "${BLUE}What we'll check:${NC}"
echo "✅ Server readiness (sevenchat.space)"
echo "✅ iOS project configuration"
echo "✅ Apple Developer requirements"
echo "✅ Build and testing setup"

echo ""
echo -e "${YELLOW}Press Enter to start comprehensive check...${NC}"
read

echo ""
echo "🌐 STEP 1: CHECKING SERVER"
echo "========================="
./test_push_server.sh | tail -20

echo ""
echo -e "${YELLOW}Press Enter to continue to iOS configuration check...${NC}"
read

echo ""
echo "📱 STEP 2: CHECKING iOS CONFIGURATION"
echo "====================================="
./check_ios_push_config.sh | tail -25

echo ""
echo -e "${YELLOW}Press Enter to see next steps...${NC}"
read

echo ""
echo -e "${BLUE}📋 STEP 3: SETUP STATUS SUMMARY${NC}"
echo "==============================="

# Check server status
SERVER_STATUS="❓"
if curl -s https://sevenchat.space > /dev/null 2>&1; then
    SERVER_STATUS="✅"
else
    SERVER_STATUS="❌"
fi

# Check iOS config status
IOS_STATUS="❓"
if [ -f "app.yml" ] && grep -q "DEVELOPMENT_TEAM:" app.yml && ! grep -q "YOUR_TEAM_ID" app.yml; then
    IOS_STATUS="✅"
else
    IOS_STATUS="⚠️"
fi

# Check project status
PROJECT_STATUS="❓"
if [ -d "SevenChat.xcodeproj" ]; then
    PROJECT_STATUS="✅"
else
    PROJECT_STATUS="❌"
fi

echo ""
echo -e "${BLUE}Current Status:${NC}"
echo "   $SERVER_STATUS Server (sevenchat.space): Ready for push notifications"
echo "   $IOS_STATUS iOS Configuration: Development team configured"
echo "   $PROJECT_STATUS Xcode Project: Generated and ready"

echo ""
echo -e "${BLUE}🎯 WHAT'S NEXT?${NC}"
echo "==============="

if [[ $SERVER_STATUS == "✅" ]] && [[ $IOS_STATUS == "✅" ]] && [[ $PROJECT_STATUS == "✅" ]]; then
    echo -e "${GREEN}🎉 Great! Everything looks ready!${NC}"
    echo ""
    echo "Choose your next action:"
    echo "   1. 🧪 Test local push notifications (simulator)"
    echo "   2. 📱 Build & test on real device"
    echo "   3. 📖 Read detailed documentation"
    echo "   4. 🔧 Open Xcode for manual configuration"
    echo ""
    read -p "Select option (1-4): " -n 1 -r NEXT_ACTION
    echo
    
    case $NEXT_ACTION in
        1)
            echo -e "${BLUE}Testing local push notifications...${NC}"
            ./test_push_simulator.sh
            ;;
        2)
            echo -e "${BLUE}Building for device...${NC}"
            ./build_and_test.sh
            ;;
        3)
            echo -e "${BLUE}Available documentation:${NC}"
            echo "   📖 cat iOS_Push_Configuration_Steps.md"
            echo "   📖 cat APNs_Configuration_Guide.md"
            echo "   📖 cat debug_push_notifications.md"
            ;;
        4)
            echo -e "${BLUE}Opening Xcode...${NC}"
            open SevenChat.xcodeproj
            echo "Manual steps:"
            echo "1. Select device/simulator"
            echo "2. Build & Run (Cmd+R)"
            echo "3. Allow notifications"
            ;;
        *)
            echo "Invalid option"
            ;;
    esac
    
else
    echo -e "${YELLOW}🔧 Setup needs completion:${NC}"
    echo ""
    
    if [[ $SERVER_STATUS != "✅" ]]; then
        echo -e "${RED}❌ Server Issues:${NC}"
        echo "   • Check sevenchat.space server status"
        echo "   • Verify Matrix Synapse configuration"
        echo "   • Check push gateway setup"
    fi
    
    if [[ $IOS_STATUS != "✅" ]]; then
        echo -e "${YELLOW}⚠️  iOS Configuration Needed:${NC}"
        echo "   • Set DEVELOPMENT_TEAM in app.yml"
        echo "   • Create App IDs in Apple Developer Portal"
        echo "   • Generate APNs Auth Key (.p8 file)"
        echo ""
        echo -e "${BLUE}Quick fix:${NC}"
        echo "   1. Update app.yml with your Team ID"
        echo "   2. Run: xcodegen"
        echo "   3. Run this script again"
    fi
    
    if [[ $PROJECT_STATUS != "✅" ]]; then
        echo -e "${RED}❌ Project Issues:${NC}"
        echo "   • Run: xcodegen"
        echo "   • Check for build errors"
    fi
fi

echo ""
echo -e "${BLUE}🛠️  AVAILABLE TOOLS${NC}"
echo "=================="
echo ""
echo -e "${GREEN}Configuration Checks:${NC}"
echo "   ./check_ios_push_config.sh     # Check iOS setup"
echo "   ./check_apns_config.sh          # Check project config"
echo "   ./test_push_server.sh           # Test server readiness"
echo ""
echo -e "${GREEN}Build & Testing:${NC}"
echo "   ./build_and_test.sh             # Build and deploy to device"
echo "   ./test_push_simulator.sh        # Test local push (simulator)"
echo ""
echo -e "${GREEN}Documentation:${NC}"
echo "   cat iOS_Push_Configuration_Steps.md     # Step-by-step iOS setup"
echo "   cat APNs_Configuration_Guide.md         # Complete APNs guide"
echo "   cat debug_push_notifications.md         # Troubleshooting"

echo ""
echo -e "${BLUE}🚨 IMPORTANT REMINDERS${NC}"
echo "======================"
echo ""
echo -e "${YELLOW}📱 Device Requirements:${NC}"
echo "   • APNs only works on REAL devices (iPhone/iPad)"
echo "   • Simulator can only test local push notifications"
echo "   • Device must have iOS 17.6+ for SevenChat"
echo ""
echo -e "${YELLOW}🍎 Apple Developer Requirements:${NC}"
echo "   • Active Apple Developer membership (\$99/year)"
echo "   • App IDs created with Push Notifications capability"
echo "   • APNs Auth Key (.p8) or Certificates (.p12)"
echo "   • Provisioning Profiles for development/distribution"
echo ""
echo -e "${YELLOW}🔐 Security Notes:${NC}"
echo "   • Never commit .p8/.p12 files to git"
echo "   • Store certificates securely"
echo "   • Use different certificates for dev/production"

echo ""
echo -e "${GREEN}🎯 END-TO-END TEST FLOW${NC}"
echo "======================="
echo ""
echo "When everything is setup:"
echo "   1. 📱 Build app to iPhone/iPad"
echo "   2. 🔔 Allow notifications in app"
echo "   3. 🏠 Put app in background"
echo "   4. 💬 Send message from Element Web/desktop"
echo "   5. 🎉 Notification should appear on device!"

echo ""
echo -e "${PURPLE}✅ Setup guide complete!${NC}"
echo -e "${BLUE}Run this script anytime to check status or get help.${NC}"
