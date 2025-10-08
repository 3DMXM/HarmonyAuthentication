# 二维码扫描功能使用指南

## 功能说明

应用现在支持通过二维码扫描添加账户。由于 HarmonyOS 相机 API 的复杂性，当前版本提供了手动输入 otpauth URI 的方式作为过渡方案。

## 使用步骤

### 方式一：扫描二维码（开发中）

1. 点击主页面的 "添加账户" 按钮
2. 选择 "扫描二维码"
3. 等待相机功能实现

**注意**：相机扫描功能正在开发中，请使用手动输入方式。

### 方式二：手动输入 URI（推荐）

1. 点击主页面的 "添加账户" 按钮
2. 选择 "扫描二维码"
3. 点击 "手动输入" 按钮
4. 粘贴或输入 otpauth URI
5. 点击 "确认添加"

## otpauth URI 格式

标准的 otpauth URI 格式：

```
otpauth://totp/Issuer:account@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Issuer&digits=6&period=30
```

### URI 参数说明

- **协议**: `otpauth://`
- **类型**: `totp` 或 `hotp`
- **标签**: `Issuer:account@example.com`
  - 格式: `发行者:账户名`
  - 可以只有账户名
- **参数**:
  - `secret` (必需): Base32 编码的密钥
  - `issuer` (可选): 发行者名称
  - `digits` (可选): 验证码位数，默认 6
  - `period` (可选): 时间周期（秒），默认 30
  - `algorithm` (可选): 算法，默认 SHA1

## 测试示例

以下是一些可以直接使用的测试 URI：

### 示例 1: Google 账户
```
otpauth://totp/Google:user@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google
```

### 示例 2: GitHub 账户
```
otpauth://totp/GitHub:developer@github.com?secret=HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ&issuer=GitHub
```

### 示例 3: Microsoft 账户
```
otpauth://totp/Microsoft:user@outlook.com?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Microsoft
```

### 示例 4: 自定义参数
```
otpauth://totp/MyService:test@example.com?secret=MFRGGZDFMZTWQ2LK&issuer=MyService&digits=8&period=60&algorithm=SHA256
```

## 如何获取真实的 otpauth URI

### 方法一：从二维码中提取

当服务提供商显示二维码时：

1. 使用其他设备的二维码扫描器
2. 或者截图后使用在线工具解析
3. 获取完整的 otpauth URI

### 方法二：从服务网站获取

某些服务提供 URI 的文本版本：

1. 在服务的安全设置中找到"两步验证"
2. 选择"使用验证器应用"
3. 查找"手动输入密钥"或类似选项
4. 复制提供的密钥或完整 URI

## 生成二维码（用于测试）

可以使用在线工具生成测试二维码：

### 推荐网站
- https://www.qr-code-generator.com/
- https://stefansundin.github.io/2fa-qr/

### 生成步骤
1. 访问上述网站
2. 输入 otpauth URI
3. 生成二维码
4. 使用手机扫描测试

## 支持的服务

理论上支持所有遵循 TOTP 标准的服务，包括但不限于：

✅ Google
✅ GitHub
✅ Microsoft
✅ Facebook
✅ Twitter
✅ Amazon
✅ Discord
✅ Dropbox
✅ LinkedIn
✅ Reddit
✅ Slack
✅ Cloudflare
✅ npm
✅ DigitalOcean
✅ 以及更多...

## 常见问题

### Q: 为什么不能直接扫描二维码？

A: HarmonyOS 的相机和二维码扫描 API 需要复杂的权限和配置。当前版本先提供手动输入方式，相机扫描功能将在后续版本中完善。

### Q: 如何从其他验证器应用迁移？

A: 大多数验证器应用不支持导出，需要：
1. 在原服务网站重新生成二维码
2. 使用本应用添加
3. 验证成功后再删除旧应用的账户

### Q: URI 格式错误怎么办？

A: 确保 URI：
- 以 `otpauth://` 开头
- 包含 `secret` 参数
- 密钥是有效的 Base32 格式
- 没有多余的空格或换行

### Q: 可以分享 URI 吗？

A: ⚠️ **绝对不要！** URI 包含密钥信息，泄露后他人可以生成你的验证码。

## 安全提示

🔒 **重要安全事项：**

1. **不要截图 URI** - 避免在不安全的地方保存
2. **不要分享** - URI 等同于你的账户访问权限
3. **安全传输** - 如果必须传输，使用加密方式
4. **及时删除** - 测试完成后删除测试账户
5. **备份安全** - 备份时确保存储位置安全

## 开发路线图

### v1.1.0（计划中）
- [ ] 集成 HarmonyOS 相机 API
- [ ] 实时二维码扫描
- [ ] 从相册选择二维码

### v1.2.0（计划中）
- [ ] 自动识别和解析
- [ ] 批量导入支持
- [ ] 扫描历史记录

## 技术实现

### 当前实现

```typescript
// URI 解析
QRCodeScanner.parseOtpauthUri(uri)

// URI 验证
QRCodeScanner.isValidOtpauthUri(uri)

// 提取 URI
QRCodeScanner.extractOtpauthUri(text)
```

### 后续计划

```typescript
// 相机扫描
CameraScanner.scan()

// 图片识别
ImageScanner.scanFromFile(imagePath)
```

## 反馈与建议

如果您：
- 发现 URI 解析问题
- 有功能建议
- 想贡献代码

请提交 Issue 或 Pull Request！

---

📱 **提示**: 建议先用测试 URI 熟悉功能，再添加真实账户。
