# 📱 APNs Configuration Guide - SevenChat

## 🔍 APNs là gì?

**Apple Push Notification Service (APNs)** là dịch vụ của Apple cho phép gửi push notifications đến các thiết bị iOS/macOS từ server. 

### Kiến trúc APNs:
```
[Your Server] → [APNs Gateway] → [iOS Device] → [Your App]
```

## 🏗 Kiến trúc Push Notifications trong SevenChat

### Flow hoàn chỉnh:
```
[Matrix Server] → [Push Gateway] → [APNs] → [iPhone] → [SevenChat App]
      ↓              ↓              ↓         ↓           ↓
   synapse.py → sevenchat.space → Apple → Device → NotificationManager
```

### Các thành phần:

1. **Matrix Server (Synapse)**: Tạo ra events khi có tin nhắn mới
2. **Push Gateway**: Bridge giữa Matrix và APNs (`sevenchat.space`)
3. **APNs**: Apple's infrastructure
4. **Device**: iPhone/iPad với SevenChat app
5. **NSE (Notification Service Extension)**: Xử lý notifications

## ⚙️ Cấu hình hiện tại trong SevenChat

### 1. Bundle Configuration (`app.yml`):
```yaml
APP_DISPLAY_NAME: SevenChat
BASE_BUNDLE_IDENTIFIER: io.sevenchat.sevenchat
APP_GROUP_IDENTIFIER: group.io.sevenchat.sevenchat
DEVELOPMENT_TEAM: [YOUR_TEAM_ID]
```

### 2. Push Gateway Configuration (`AppSettings.swift`):
```swift
// Push Gateway URL
pushGatewayBaseURL: "https://sevenchat.space"
pushGatewayNotifyEndpoint: "https://sevenchat.space/_matrix/push/v1/notify"

// App ID cho pusher registration
pusherAppID: 
  - Debug: "io.sevenchat.sevenchat.ios.dev"
  - Release: "io.sevenchat.sevenchat.ios.prod"
```

### 3. APNs Environment (`project.yml`):
```yaml
APS_ENVIRONMENT: production  # hoặc development
```

### 4. Entitlements:

#### Main App (`ElementX.entitlements`):
```xml
<key>aps-environment</key>
<string>production</string>
<key>com.apple.developer.usernotifications.communication</key>
<true/>
```

#### NSE (`NSE.entitlements`):
```xml
<key>com.apple.developer.usernotifications.filtering</key>
<true/>
```

## 🔐 Yêu cầu APNs Certificates & Provisioning

### 1. Apple Developer Account
- Cần Apple Developer Program ($99/năm)
- Team ID phải khớp với `DEVELOPMENT_TEAM`

### 2. App ID Registration
- Bundle ID: `io.sevenchat.sevenchat`
- Capabilities cần enable:
  - **Push Notifications**
  - **App Groups**
  - **Background App Refresh** 
  - **Associated Domains**

### 3. APNs Certificates

#### Option A: APNs Auth Key (Khuyên dùng)
```bash
# Tạo APNs Auth Key (.p8 file)
# Trong Apple Developer Portal:
# Certificates, Identifiers & Profiles → Keys → Create a Key
# - Tên: SevenChat APNs Key
# - Services: Apple Push Notifications service (APNs)
# Download file .p8 và lưu key ID
```

#### Option B: APNs Certificates (.p12 file)
```bash
# Tạo APNs Certificate
# Certificates → Create a Certificate
# - Type: Apple Push Notification service SSL (Sandbox & Production)
# - App ID: io.sevenchat.sevenchat
```

### 4. Provisioning Profiles
Cần tạo cho:
- **Main App**: `io.sevenchat.sevenchat`
- **NSE**: `io.sevenchat.sevenchat.nse`
- **Share Extension**: `io.sevenchat.sevenchat.shareExtension`

## 🛠 Các bước cấu hình APNs

### BƯỚC 1: Apple Developer Portal

1. **Tạo App ID**:
   ```
   Bundle ID: io.sevenchat.sevenchat
   Capabilities: Push Notifications, App Groups, Associated Domains
   ```

2. **Tạo APNs Key/Certificate**:
   - Auth Key (.p8) - recommended
   - Hoặc Certificate (.p12)

3. **Tạo Provisioning Profiles**:
   - Development profile cho testing
   - Distribution profile cho production

### BƯỚC 2: Xcode Configuration

1. **Team & Signing**:
   ```bash
   # Trong project.yml
   DEVELOPMENT_TEAM: YOUR_TEAM_ID
   ```

2. **Bundle IDs**:
   ```
   Main App: io.sevenchat.sevenchat
   NSE: io.sevenchat.sevenchat.nse
   Share Extension: io.sevenchat.sevenchat.shareExtension
   ```

3. **Capabilities**:
   - Push Notifications: ✅
   - Background App Refresh: ✅
   - App Groups: ✅

### BƯỚC 3: Server Configuration

1. **Push Gateway Server** (`sevenchat.space`):
   ```bash
   # Server cần có APNs credentials:
   # - APNs Auth Key (.p8) + Key ID + Team ID
   # hoặc
   # - APNs Certificate (.p12) + password
   ```

2. **Matrix Synapse Config**:
   ```yaml
   # homeserver.yaml
   push:
     include_content: false
     group_unread_count_by_room: false
   ```

### BƯỚC 4: Testing

1. **Build trên device thật**:
   ```bash
   # APNs không hoạt động trên simulator
   xcodebuild -project SevenChat.xcodeproj -scheme SevenChat -destination "platform=iOS,name=YOUR_DEVICE"
   ```

2. **Check logs trong Xcode Console**:
   ```
   # Tìm logs:
   [NotificationManager] permission granted: true
   [NotificationManager] set pusher succeeded
   ```

## ⚠️ Troubleshooting APNs

### Lỗi thường gặp:

1. **"set pusher failed"**:
   ```
   Nguyên nhân: Server không nhận được APNs credentials
   Fix: Check push gateway configuration
   ```

2. **"device token registration failed"**:
   ```
   Nguyên nhân: Provisioning profile không có Push Notifications
   Fix: Regenerate provisioning profile với Push capability
   ```

3. **Notifications không hiện**:
   ```
   Nguyên nhân: 
   - App đang foreground (notifications bị ẩn)
   - NSE không chạy được
   - APNs certificate hết hạn
   ```

### Debug Commands:

```bash
# Test push gateway connectivity
curl -v https://sevenchat.space/_matrix/push/v1/notify

# Check APNs certificate expiry
openssl x509 -in certificate.pem -text -noout | grep "Not After"

# Check app capabilities
codesign -d --entitlements - SevenChat.app
```

## 📋 Checklist cấu hình APNs

### Apple Developer Portal:
- [ ] App ID với Push Notifications capability
- [ ] APNs Auth Key (.p8) hoặc Certificate (.p12)
- [ ] Provisioning Profiles cho tất cả targets
- [ ] Team ID chính xác

### Xcode Project:
- [ ] Bundle IDs khớp với App IDs
- [ ] Signing & Capabilities configured
- [ ] Entitlements files chính xác
- [ ] APS_ENVIRONMENT = production/development

### Server:
- [ ] Push gateway có APNs credentials
- [ ] Matrix synapse config push settings
- [ ] Network connectivity đến APNs
- [ ] SSL certificates valid

### Testing:
- [ ] Build trên device thật
- [ ] Check notification permissions
- [ ] Test end-to-end push flow
- [ ] Monitor logs cho errors

## 🔄 Development vs Production

### Development:
```yaml
APS_ENVIRONMENT: development
pusherAppID: io.sevenchat.sevenchat.ios.dev
APNs Endpoint: gateway.sandbox.push.apple.com
```

### Production:
```yaml
APS_ENVIRONMENT: production  
pusherAppID: io.sevenchat.sevenchat.ios.prod
APNs Endpoint: gateway.push.apple.com
```

## 🎯 Next Steps

1. **Verify current configuration**:
   ```bash
   # Check current certificates
   ls ~/Desktop/sevenchat-certificates/
   
   # Test push gateway
   curl -I https://sevenchat.space
   ```

2. **Update certificates if needed**
3. **Test push notifications trên device thật**
4. **Monitor logs và debug nếu cần**

---

*Tài liệu này giải thích đầy đủ về APNs và cách cấu hình cho SevenChat app. Follow từng bước để đảm bảo push notifications hoạt động correctly.*
