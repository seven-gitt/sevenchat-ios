# 🔐 APNs Auth Key (.p8) - Complete Guide

## ❓ **APNs Auth Key (.p8) đặt ở đâu?**

### ❌ **KHÔNG ĐẶT TRONG iOS PROJECT**

**APNs Auth Key (.p8) file TUYỆT ĐỐI KHÔNG được đặt trong:**
- ❌ iOS project folder
- ❌ Xcode project 
- ❌ Git repository
- ❌ Client-side code
- ❌ App bundle
- ❌ Bất kỳ đâu mà user có thể access

### ✅ **ĐẶT Ở SERVER - sevenchat.space**

APNs Auth Key (.p8) phải được đặt **AN TOÀN** trên server:

```bash
# Server sevenchat.space structure:
/opt/sevenchat/
├── certs/
│   ├── AuthKey_ABC123DEF4.p8    # ← APNs Auth Key ở đây
│   └── ssl-certs/
├── config/
│   ├── homeserver.yaml          # Matrix Synapse config
│   └── push-gateway.yml         # Push gateway config
└── docker/
    └── docker-compose.yml
```

---

## 🔄 **APNs Flow - Server vs Client**

### **Server-side (sevenchat.space):**
```
1. Có APNs Auth Key (.p8) + Key ID + Team ID
2. Nhận device token từ iOS app
3. Khi có message → gửi push qua APNs
4. APNs deliver notification đến device
```

### **Client-side (iOS App):**
```
1. Có correct bundle ID + entitlements
2. Generate device token
3. Gửi device token lên server
4. Nhận notifications từ APNs
```

---

## 📋 **Tạo và Cấu hình APNs Auth Key**

### **BƯỚC 1: Tạo Auth Key trên Apple Developer Portal**

1. **Login vào [developer.apple.com](https://developer.apple.com)**
2. **Certificates, Identifiers & Profiles → Keys**
3. **Create a Key (+)**
4. **Configuration:**
   ```
   Key Name: SevenChat APNs Key
   ✅ Apple Push Notifications service (APNs)
   ```
5. **Continue → Register → Download**

**Quan trọng:** Download file sẽ có format `AuthKey_XXXXXXXXXX.p8`

### **BƯỚC 2: Lưu thông tin quan trọng**

Sau khi tạo, note lại:
```bash
Key ID: ABC123DEF4                    # Từ filename và portal
Team ID: C828KUUV54                   # Từ Membership tab  
Auth Key Path: AuthKey_ABC123DEF4.p8  # Downloaded file
```

### **BƯỚC 3: Server Configuration**

Server admin cần cấu hình:

```yaml
# push-gateway.yml
apns:
  auth_key_path: "/opt/sevenchat/certs/AuthKey_ABC123DEF4.p8"
  key_id: "ABC123DEF4"
  team_id: "C828KUUV54"
  topic: "io.sevenchat.sevenchat"
  environment: "production"  # hoặc "development"
```

---

## 🔒 **Security Best Practices**

### **1. Server Storage:**
```bash
# Secure file permissions
chmod 600 /opt/sevenchat/certs/AuthKey_ABC123DEF4.p8
chown root:root /opt/sevenchat/certs/AuthKey_ABC123DEF4.p8

# Backup securely
cp AuthKey_ABC123DEF4.p8 /secure/backup/location/
```

### **2. Never commit to Git:**
```bash
# .gitignore should have:
*.p8
*.p12
/certs/
/secrets/
```

### **3. Environment Variables:**
```bash
# Server có thể dùng env vars:
export APNS_KEY_PATH="/opt/sevenchat/certs/AuthKey_ABC123DEF4.p8"
export APNS_KEY_ID="ABC123DEF4"
export APNS_TEAM_ID="C828KUUV54"
```

---

## 🧪 **Testing APNs Configuration**

### **Test 1: Check server có Auth Key chưa**
```bash
./check_server_apns_config.sh
```

### **Test 2: Test iOS connection**
```bash
# Build app lên device thật
./build_and_test.sh

# Check logs trong Xcode Console:
# ✅ [NotificationManager] set pusher succeeded
# ❌ [NotificationManager] set pusher failed
```

### **Test 3: End-to-end test**
```bash
1. iOS app register device token với server
2. Server save device token
3. Gửi message từ Element Web
4. Server dùng .p8 key gửi push notification
5. APNs deliver đến iOS device
```

---

## 🚨 **Troubleshooting**

### **Lỗi thường gặp:**

#### **1. "APNs authentication failed"**
```bash
Nguyên nhân: Server không có .p8 file hoặc sai config
Fix: Verify server có correct .p8 file và key ID
```

#### **2. "Invalid topic"**  
```bash
Nguyên nhân: Bundle ID không khớp với topic trong server config
Fix: Đảm bảo topic = "io.sevenchat.sevenchat"
```

#### **3. "Certificate expired"**
```bash
Nguyên nhân: Auth Key hết hạn (after 1 year)
Fix: Tạo Auth Key mới trong Apple Developer Portal
```

#### **4. "set pusher failed" trong iOS logs**
```bash
Nguyên nhân: iOS app không connect được với server
Fix: Check server push gateway config và network
```

---

## 📋 **Development vs Production**

### **Development:**
```yaml
# Server config cho development:
apns:
  environment: "development"
  topic: "io.sevenchat.sevenchat"
  auth_key_path: "/path/to/AuthKey_DEV.p8"
```

### **Production:**
```yaml
# Server config cho production:
apns:
  environment: "production" 
  topic: "io.sevenchat.sevenchat"
  auth_key_path: "/path/to/AuthKey_PROD.p8"
```

**Note:** Có thể dùng cùng Auth Key cho cả dev và prod, chỉ khác `environment`.

---

## ✅ **Checklist hoàn chỉnh**

### **Apple Developer Portal:**
- [ ] ✅ Auth Key created với APNs capability
- [ ] ✅ Key ID và Team ID được note lại
- [ ] ✅ .p8 file downloaded securely

### **Server (sevenchat.space):**
- [ ] ✅ .p8 file uploaded và stored securely
- [ ] ✅ Push gateway configured với correct key path
- [ ] ✅ Environment (dev/prod) correct
- [ ] ✅ Topic matches bundle ID

### **iOS Project:**
- [ ] ✅ Bundle ID: `io.sevenchat.sevenchat`
- [ ] ✅ Push notifications entitlement
- [ ] ✅ Correct Team ID in project
- [ ] ✅ NO .p8 files in project

### **Testing:**
- [ ] ✅ Server can process push requests
- [ ] ✅ iOS app can register device token
- [ ] ✅ End-to-end push flow working

---

## 🎯 **TÓM TẮT QUAN TRỌNG:**

1. **APNs Auth Key (.p8) = SERVER-SIDE ONLY**
2. **iOS Project = CLIENT-SIDE, chỉ cần bundle ID + entitlements**
3. **Device token** là cầu nối giữa iOS app và server's APNs config
4. **Security first**: Never commit .p8 files to git
5. **Testing**: Cần device thật để test APNs đầy đủ

### **iOS Developer chỉ cần worry về:**
- ✅ Correct bundle ID
- ✅ Push notifications entitlement  
- ✅ Valid provisioning profile
- ✅ Device token registration

### **Server admin worry về:**
- ✅ APNs Auth Key (.p8) storage và config
- ✅ Push gateway setup
- ✅ Matrix Synapse integration
- ✅ Security và permissions

**→ Bạn là iOS developer, focus vào iOS project config. Server config là server admin's job!** 🚀
