#!/bin/bash

# Build & Test SevenChat trên Device thật
# Script để build app và test push notifications

echo "🚀 BUILD & TEST SEVENCHAT ON DEVICE"
echo "==================================="

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo ""
echo -e "${BLUE}1. PRE-BUILD CHECKS${NC}"
echo "------------------"

# Check if we have a device connected
echo "Checking for connected devices..."
DEVICES=$(xcrun simctl list devices | grep -E "\(Booted\)" | wc -l | xargs)
PHYSICAL_DEVICES=$(system_profiler SPUSBDataType 2>/dev/null | grep -i "iphone\|ipad" | wc -l | xargs)

echo "Connected simulators (booted): $DEVICES"
echo "Connected physical devices: $PHYSICAL_DEVICES"

if [ "$PHYSICAL_DEVICES" -eq 0 ]; then
    echo -e "${YELLOW}⚠️  No physical iOS devices detected${NC}"
    echo "   Please connect iPhone/iPad via USB and trust this computer"
    echo ""
    echo -e "${BLUE}Available actions:${NC}"
    echo "   1. Test local push on simulator: ./test_push_simulator.sh"
    echo "   2. Connect device and run this script again"
    echo "   3. Open Xcode manually and build to device"
    echo ""
    read -p "Continue anyway? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
else
    echo -e "${GREEN}✅ Physical device(s) detected${NC}"
fi

echo ""
echo -e "${BLUE}2. PROJECT PREPARATION${NC}"
echo "---------------------"

# Ensure project is up to date
echo "Regenerating Xcode project..."
if xcodegen > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Project regenerated successfully${NC}"
else
    echo -e "${RED}❌ Failed to regenerate project${NC}"
    exit 1
fi

# Resolve package dependencies
echo "Resolving package dependencies..."
if xcodebuild -resolvePackageDependencies -project SevenChat.xcodeproj -scheme SevenChat > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Package dependencies resolved${NC}"
else
    echo -e "${YELLOW}⚠️  Package dependency resolution had issues (continuing anyway)${NC}"
fi

echo ""
echo -e "${BLUE}3. BUILD OPTIONS${NC}"
echo "---------------"

echo "Available build targets:"
echo "   1. Build for Simulator (local push testing only)"
echo "   2. Build for Device (real APNs testing)"
echo "   3. Open Xcode (manual configuration)"
echo ""

read -p "Select option (1-3): " -n 1 -r BUILD_OPTION
echo

case $BUILD_OPTION in
    1)
        echo -e "${BLUE}Building for Simulator...${NC}"
        DESTINATION="platform=iOS Simulator,name=iPhone 15"
        ;;
    2)
        echo -e "${BLUE}Building for Device...${NC}"
        # Try to find a connected device
        DEVICE_NAME=$(xcrun xctrace list devices | grep -E "iPhone|iPad" | grep -v "Simulator" | head -1 | cut -d'(' -f1 | xargs)
        if [ ! -z "$DEVICE_NAME" ]; then
            DESTINATION="platform=iOS,name=$DEVICE_NAME"
            echo "Target device: $DEVICE_NAME"
        else
            echo -e "${YELLOW}⚠️  Could not detect device name, using generic iOS destination${NC}"
            DESTINATION="generic/platform=iOS"
        fi
        ;;
    3)
        echo -e "${BLUE}Opening Xcode...${NC}"
        open SevenChat.xcodeproj
        echo "Manual steps in Xcode:"
        echo "1. Select your device from device list"
        echo "2. Fix any signing issues in target settings"
        echo "3. Build & Run (Cmd+R)"
        echo "4. Allow notifications when prompted"
        exit 0
        ;;
    *)
        echo -e "${RED}Invalid option${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${BLUE}4. BUILDING PROJECT${NC}"
echo "------------------"

echo "Building with destination: $DESTINATION"
echo "This may take a few minutes..."

BUILD_LOG="build_output.log"
if xcodebuild -project SevenChat.xcodeproj \
               -scheme SevenChat \
               -destination "$DESTINATION" \
               -configuration Debug \
               build > "$BUILD_LOG" 2>&1; then
    
    echo -e "${GREEN}✅ Build successful!${NC}"
    
    # Check for warnings
    WARNING_COUNT=$(grep -c "warning:" "$BUILD_LOG" 2>/dev/null || echo "0")
    if [ "$WARNING_COUNT" -gt 0 ]; then
        echo -e "${YELLOW}⚠️  Build completed with $WARNING_COUNT warnings${NC}"
    fi
    
else
    echo -e "${RED}❌ Build failed${NC}"
    echo ""
    echo -e "${YELLOW}Common build issues and solutions:${NC}"
    echo ""
    
    if grep -q "Signing certificate" "$BUILD_LOG"; then
        echo -e "${RED}• Signing Certificate Issue:${NC}"
        echo "  → Open Xcode → Project Settings → Signing & Capabilities"
        echo "  → Select your development team"
        echo "  → Or use Automatic signing"
    fi
    
    if grep -q "Provisioning profile" "$BUILD_LOG"; then
        echo -e "${RED}• Provisioning Profile Issue:${NC}"
        echo "  → Create provisioning profiles in Apple Developer Portal"
        echo "  → Or use Automatic signing in Xcode"
    fi
    
    if grep -q "Bundle identifier" "$BUILD_LOG"; then
        echo -e "${RED}• Bundle ID Issue:${NC}"
        echo "  → Verify bundle ID matches Apple Developer Portal"
        echo "  → Check app.yml configuration"
    fi
    
    echo ""
    echo "📋 To debug further:"
    echo "   cat $BUILD_LOG | grep -A5 -B5 'error:'"
    echo "   Or open Xcode for detailed error messages"
    
    exit 1
fi

# Clean up build log if successful
rm -f "$BUILD_LOG"

echo ""
echo -e "${BLUE}5. POST-BUILD TESTING${NC}"
echo "--------------------"

if [[ $DESTINATION == *"Simulator"* ]]; then
    echo -e "${GREEN}Simulator build completed!${NC}"
    echo ""
    echo "🧪 Test local push notifications:"
    echo "   ./test_push_simulator.sh"
    echo ""
    echo "📱 For real APNs testing:"
    echo "   1. Connect iPhone/iPad"
    echo "   2. Run this script again with option 2"
    
elif [[ $DESTINATION == *"iOS"* ]]; then
    echo -e "${GREEN}Device build completed!${NC}"
    echo ""
    echo "📱 Next steps for push notification testing:"
    echo ""
    echo "1. 🚀 Launch app on device:"
    echo "   • App should be installed on your device"
    echo "   • Open SevenChat app"
    echo "   • Allow notification permission when prompted"
    echo ""
    echo "2. 🧪 Test notifications:"
    echo "   • Login to SevenChat"
    echo "   • Put app in background (home button)"
    echo "   • Send message from Element Web/desktop"
    echo "   • Check if notification appears"
    echo ""
    echo "3. 🔍 Monitor logs:"
    echo "   • Keep Xcode open with device connected"
    echo "   • View Console logs while testing"
    echo "   • Look for 'NotificationManager' logs"
    echo ""
    echo "4. 🆘 If notifications don't work:"
    echo "   • Check iOS Settings → SevenChat → Notifications"
    echo "   • Verify notification permissions are enabled"
    echo "   • Follow debug guide: cat debug_push_notifications.md"
fi

echo ""
echo -e "${BLUE}6. USEFUL COMMANDS${NC}"
echo "-----------------"

echo "📋 Configuration checks:"
echo "   ./check_ios_push_config.sh    # Check iOS config"
echo "   ./check_apns_config.sh         # Check project config"
echo "   ./test_push_server.sh          # Test server"
echo ""
echo "🧪 Testing tools:"
echo "   ./test_push_simulator.sh       # Test local push (simulator)"
echo ""
echo "📖 Documentation:"
echo "   cat iOS_Push_Configuration_Steps.md    # Detailed setup guide"
echo "   cat APNs_Configuration_Guide.md        # APNs overview"
echo "   cat debug_push_notifications.md        # Troubleshooting guide"

echo ""
echo -e "${GREEN}🎉 Build process completed!${NC}"

if [[ $DESTINATION == *"iOS"* ]]; then
    echo -e "${YELLOW}Ready to test real push notifications on device! 📱${NC}"
else
    echo -e "${YELLOW}Ready to test local push notifications on simulator! 🖥️${NC}"
fi
