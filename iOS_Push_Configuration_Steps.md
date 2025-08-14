# 📱 iOS Push Notification Configuration - SevenChat

## 🎯 OVERVIEW: Server OK ✅ → Cần cấu hình iOS

Server `sevenchat.space` đã sẵn sàng! Bây giờ cần cấu hình iOS project để connect với APNs.

---

## ⚡ QUICK CHECKLIST

### Bạn cần có:
- [ ] Apple Developer Account ($99/năm)
- [ ] iPhone/iPad thật để test (simulator không hỗ trợ APNs)
- [ ] Xcode 15+ 
- [ ] macOS với Xcode Command Line Tools

---

## 🛠 BƯỚC 1: APPLE DEVELOPER PORTAL

### 1.1 Tạo App IDs
Truy cập [developer.apple.com](https://developer.apple.com) → Certificates, Identifiers & Profiles

#### **Main App ID:**
```
Description: SevenChat
Bundle ID: io.sevenchat.sevenchat (EXACT match với app.yml)
Capabilities cần enable:
✅ Push Notifications
✅ App Groups  
✅ Background App Refresh
✅ Associated Domains
```

#### **NSE App ID:**
```
Description: SevenChat NSE
Bundle ID: io.sevenchat.sevenchat.nse
Capabilities cần enable:
✅ Push Notifications
✅ App Groups
```

### 1.2 Tạo APNs Auth Key (Khuyên dùng)
```
Keys → Create a Key
Name: SevenChat APNs Key
Services: ✅ Apple Push Notifications service (APNs)
```
**Lưu ý**: Download file `.p8` và note lại Key ID và Team ID!

### 1.3 Tạo Provisioning Profiles

#### **Development Profile:**
```
Type: iOS App Development
App ID: io.sevenchat.sevenchat
Devices: Select your test devices
Name: SevenChat Development
```

#### **NSE Development Profile:**
```
Type: iOS App Development  
App ID: io.sevenchat.sevenchat.nse
Devices: Select your test devices
Name: SevenChat NSE Development
```

---

## 🔧 BƯỚC 2: XCODE PROJECT CONFIGURATION

### 2.1 Kiểm tra Bundle IDs
```bash
# Verify current configuration
cat app.yml | grep BASE_BUNDLE_IDENTIFIER
# Should show: io.sevenchat.sevenchat
```

### 2.2 Team & Signing
```bash
# Update DEVELOPMENT_TEAM in app.yml
# Replace với your Team ID từ Apple Developer
```

```yaml
# In app.yml
DEVELOPMENT_TEAM: YOUR_TEAM_ID_HERE
```

### 2.3 Regenerate Project
```bash
# Sau khi update team ID:
xcodegen
```

---

## 📋 BƯỚC 3: VERIFY CONFIGURATION

### 3.1 Check Current Setup
```bash
./check_apns_config.sh
```

### 3.2 Verify Entitlements
```bash
# Check main app entitlements
cat ElementX/SupportingFiles/ElementX.entitlements

# Should have:
# <key>aps-environment</key>
# <string>$(APS_ENVIRONMENT)</string>
```

### 3.3 Check Targets Configuration
```bash
# In project.yml, verify:
grep -A5 -B5 "APS_ENVIRONMENT" project.yml
# Should show: APS_ENVIRONMENT: production (or development)
```

---

## 🏗 BƯỚC 4: BUILD & SIGNING SETUP

### 4.1 Open Xcode Project
```bash
open SevenChat.xcodeproj
```

### 4.2 Configure Signing (cho mỗi target):

#### **SevenChat Target:**
1. Select `SevenChat` target
2. Signing & Capabilities tab
3. **Team**: Select your development team
4. **Bundle Identifier**: `io.sevenchat.sevenchat`
5. **Provisioning Profile**: Automatic or select manually

#### **Capabilities cần có:**
- ✅ Push Notifications
- ✅ Background App Refresh
- ✅ App Groups (group.io.sevenchat.sevenchat)
- ✅ Associated Domains

#### **NSE Target:**
1. Select `NSE` target  
2. **Bundle Identifier**: `io.sevenchat.sevenchat.nse`
3. **Team**: Same as main app
4. **Capabilities**: Push Notifications, App Groups

### 4.3 Fix Signing Issues
Common issues và solutions:

```bash
# If "Failed to create provisioning profile"
# → Create manual provisioning profiles in Developer Portal

# If "Bundle identifier is not available"  
# → Verify bundle ID in Developer Portal matches exactly

# If "No signing certificate found"
# → Add development certificate in Xcode preferences
```

---

## 📱 BƯỚC 5: DEVICE TESTING

### 5.1 Connect Real Device
```bash
# Connect iPhone/iPad via USB
# Trust computer when prompted
```

### 5.2 Build to Device
```bash
# In Xcode:
# 1. Select your device from device list
# 2. Product → Build (Cmd+B)
# 3. Product → Run (Cmd+R)
```

### 5.3 Enable Notifications
```
1. App sẽ hỏi notification permission → Allow
2. iOS Settings → SevenChat → Notifications → ON
3. Allow: Sounds, Badges, Lock Screen
```

---

## 🧪 BƯỚC 6: TESTING

### 6.1 Test Local Push (Simulator)
```bash
# Chỉ để test UI, không phải real APNs
./test_push_simulator.sh
```

### 6.2 Test Real APNs (Device only)
```bash
# 1. Login vào SevenChat app trên device
# 2. Accept notification permissions
# 3. Put app vào background (home button)
# 4. Từ Element Web/desktop: gửi message
# 5. Check notification xuất hiện trên device
```

### 6.3 Monitor Logs
```bash
# In Xcode Console, filter với:
# - "NotificationManager"  
# - "device token"
# - "set pusher"

# ✅ Good logs:
# [NotificationManager] permission granted: true
# [NotificationManager] set pusher succeeded

# ❌ Bad logs:
# [NotificationManager] set pusher failed
# [NotificationManager] device token registration failed
```

---

## 🚨 TROUBLESHOOTING

### Lỗi thường gặp:

#### **1. "No provisioning profiles found"**
```bash
# Fix: Tạo provisioning profile manually trong Developer Portal
# Hoặc: Xcode → Preferences → Accounts → Download Manual Profiles
```

#### **2. "set pusher failed"**
```bash
# Check: Server có APNs certificates không?
# Check: Bundle ID khớp với server config không?
# Check: Device token được generate không?
```

#### **3. "Notifications không hiện"**
```bash
# Check: App có ở background không? (foreground sẽ không hiện notification)
# Check: Notification permissions enabled không?
# Check: Device không bật Do Not Disturb?
```

#### **4. "Build failed with signing error"**
```bash
# Fix: Clean build folder (Cmd+Shift+K)
# Fix: Regenerate project: xcodegen
# Fix: Check Team ID trong app.yml
```

---

## 📋 DEVELOPMENT vs PRODUCTION

### Development Setup:
```yaml
# project.yml
APS_ENVIRONMENT: development

# Use development APNs certificates
# Test với development provisioning profiles
```

### Production Setup:
```yaml
# project.yml  
APS_ENVIRONMENT: production

# Use production APNs certificates
# Use App Store/Ad Hoc distribution profiles
```

---

## ✅ SUCCESS CRITERIA

### Bạn biết setup thành công khi:

1. **Build successful** trên device thật
2. **No signing errors** trong Xcode
3. **Notification permission** granted in app
4. **Device token** generated (check logs)
5. **"set pusher succeeded"** trong logs
6. **Test message** từ Element Web tạo ra notification trên device

---

## 🎯 NEXT ACTIONS

### Immediate steps:
1. **Verify Apple Developer Account** có active không
2. **Create App IDs** với correct bundle identifiers  
3. **Generate APNs Auth Key** (.p8 file)
4. **Update DEVELOPMENT_TEAM** trong app.yml
5. **Regenerate project**: `xcodegen`
6. **Build to device** và test

### If stuck:
- Check `./check_apns_config.sh` output
- Review Xcode signing errors
- Verify bundle IDs match exactly
- Ensure using real device, not simulator

---

**🚀 Với server sẵn sàng, iOS configuration là bước cuối để hoàn thành push notifications!**
