# Debug Push Notifications - SevenChat

## 🔍 Xác định vấn đề: Server hay iOS App?

### BƯỚC 1: Kiểm tra iOS App (Client Side)

#### 1.1 Kiểm tra Logs trong Xcode Console
```
# Khi chạy app, filter với các keywords:
- "NotificationManager"
- "set pusher succeeded"
- "set pusher failed" 
- "permission granted"
- "device token"
```

**✅ Logs mong muốn:**
```
[NotificationManager] permission granted: true
[NotificationManager] set pusher succeeded
```

**❌ Logs báo lỗi:**
```
[NotificationManager] set pusher failed: <error>
[NotificationManager] device token registration failed
```

#### 1.2 Kiểm tra Notification Permissions
```
# Trong app:
Settings → Notifications 
# Hoặc
iOS Settings → SevenChat → Notifications
```

**✅ Phải enabled:**
- Allow Notifications: ON
- Sounds: ON  
- Badges: ON
- Lock Screen: ON

#### 1.3 Test với device thật (không simulator)
```
# Push notifications không hoạt động trên simulator
# Cần test trên iPhone/iPad thật
```

### BƯỚC 2: Kiểm tra Server (Matrix + ntfy)

#### 2.1 Test ntfy server connectivity
```bash
# Test base URL
curl -I https://sevenchat.space

# Test ntfy endpoint
curl -X POST "https://sevenchat.space/ntfy" \
  -H "Content-Type: application/json" \
  -d '{"topic":"test","message":"hello"}'

# Test Matrix push endpoint
curl -X POST "https://sevenchat.space/_matrix/push/v1/notify" \
  -H "Content-Type: application/json" \
  -d '{
    "notification": {
      "id": "test",
      "devices": []
    }
  }'
```

#### 2.2 Kiểm tra Docker containers
```bash
# Check container status
docker ps

# Check ntfy logs
docker logs ntfy

# Check synapse logs for push events
docker logs synapse | grep -i push

# Check caddy logs
docker logs caddy
```

#### 2.3 Kiểm tra Matrix homeserver push config
```bash
# Check homeserver.yaml push settings
cat matrix-synapse/homeserver.yaml | grep -A 10 -B 10 push
```

### BƯỚC 3: Test End-to-End

#### 3.1 Enable debug logs
```bash
# Trong app Settings → Advanced → Enable Debug Logs
```

#### 3.2 Test scenario
```
1. Login vào SevenChat app
2. Allow notifications khi được hỏi
3. App về background (home button)
4. Từ Element Web/desktop: gửi message
5. Đợi 10-30 giây
6. Check có notification không
```

#### 3.3 Kiểm tra Matrix pusher registration
```bash
# Trong Matrix client console (Element Web):
# F12 → Console → chạy:
# await matrixClient.getPushers()
# 
# Hoặc check trong homeserver admin
```

### BƯỚC 4: Phân tích kết quả

#### ✅ iOS App OK nếu thấy:
```
- "set pusher succeeded" trong logs
- Device token được generate
- Notification permissions granted
- App đăng ký pusher thành công với Matrix
```

#### ✅ Server OK nếu thấy:
```
- ntfy container running
- synapse container running  
- curl tests trả về HTTP 200/400 (không phải 000/timeout)
- Matrix homeserver nhận được pusher registration
```

#### ❌ iOS App có vấn đề nếu:
```
- "set pusher failed" 
- Không có device token
- Notification permissions denied
- Certificate/signing issues
```

#### ❌ Server có vấn đề nếu:
```
- Container không chạy
- Network connectivity failed
- ntfy không nhận được requests
- Matrix không forward push đến ntfy
```

### BƯỚC 5: Debug specifics

#### Nếu iOS App có vấn đề:
```
1. Check NSE entitlements (đã fix)
2. Check bundle IDs match
3. Check certificates (dev vs prod)
4. Clean build và rebuild
5. Check app groups configuration
```

#### Nếu Server có vấn đề:
```
1. Restart containers
2. Check firewall/network
3. Check SSL certificates
4. Check ntfy configuration
5. Check Matrix push settings
```

### BƯỚC 6: Quick Tests

#### Test 1: iOS App Registration
```swift
// Trong Xcode Console, tìm logs:
// - Có device token được tạo không?
// - Có gọi setPusher không?
// - setPusher có success không?
```

#### Test 2: Server Connectivity  
```bash
# Chạy từ máy khác (không phải server):
curl -v https://sevenchat.space/_matrix/push/v1/notify

# Expect: Connection successful (400/404 OK, 000/timeout NOT OK)
```

#### Test 3: Matrix → ntfy flow
```bash
# Check synapse logs khi có message mới:
docker logs synapse --tail=50 | grep -i push

# Check ntfy logs đồng thời:
docker logs ntfy --tail=50
```

### KẾT LUẬN:

**Có thể xác định vấn đề bằng cách:**

1. **iOS logs**: Nếu "set pusher failed" → **Vấn đề iOS App**
2. **Server connectivity**: Nếu curl timeout → **Vấn đề Server**  
3. **No logs**: Nếu không có logs gì → **Vấn đề iOS App registration**
4. **Server logs**: Nếu không thấy push events → **Vấn đề Server Matrix config**

**Chạy test theo thứ tự để tìm ra vấn đề!**
