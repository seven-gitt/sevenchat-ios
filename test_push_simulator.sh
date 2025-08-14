#!/bin/bash

# Test Push Notifications trên iOS Simulator
# Dành cho SevenChat app

echo "🔍 Checking available simulators..."
xcrun simctl list devices | grep -E "(Booted|iPhone|iPad)"

echo ""
echo "📱 Tìm simulator đang chạy (Booted)..."
BOOTED_DEVICE=$(xcrun simctl list devices | grep "Booted" | head -1 | sed -E 's/.*\(([^)]*)\).*/\1/')

if [ -z "$BOOTED_DEVICE" ]; then
    echo "❌ Không có simulator nào đang chạy!"
    echo "   Hãy mở Xcode và chạy app trên simulator trước."
    exit 1
fi

echo "✅ Tìm thấy simulator: $BOOTED_DEVICE"

echo ""
echo "🚀 Gửi test push notification..."
xcrun simctl push "$BOOTED_DEVICE" io.sevenchat.sevenchat test_push.json

echo ""
echo "✅ Push notification đã được gửi!"
echo "   Kiểm tra notification trên simulator."
echo ""
echo "📝 Lưu ý:"
echo "   - App phải đang chạy hoặc được cài đặt"
echo "   - Notification permissions phải được cho phép"
echo "   - App có thể cần phải ở background để thấy notification"
