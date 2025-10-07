# HarmonyOS 身份验证器

一个基于 HarmonyOS 的双因素身份验证器应用，类似于 Google Authenticator。

## 功能特性

✅ **TOTP 算法支持** - 完整实现 RFC 6238 标准的 TOTP (Time-based One-Time Password) 算法
✅ **账户管理** - 添加、删除账户，支持多个服务
✅ **二维码扫描** - 支持通过 otpauth URI 快速添加账户（手动输入模式）
✅ **实时更新** - 验证码每 30 秒自动刷新，带倒计时显示
✅ **数据持久化** - 使用 HarmonyOS Preferences 安全存储账户信息
✅ **美观界面** - 现代化 UI 设计，流畅的动画效果
✅ **滑动删除** - 左滑删除不需要的账户
✅ **Base32 编解码** - 支持标准的 Base32 格式密钥

## 项目结构

```
entry/src/main/ets/
├── models/              # 数据模型
│   └── Account.ets      # 账户数据模型
├── utils/               # 工具类
│   ├── Base32.ets       # Base32 编解码工具
│   ├── TOTP.ets         # TOTP 算法实现
│   ├── QRCodeScanner.ets # 二维码扫描工具
│   └── StorageManager.ets # 数据存储管理
├── viewmodels/          # 视图模型
│   └── AuthenticatorViewModel.ets # 主要业务逻辑
└── pages/               # 页面
    ├── Index.ets        # 主页面
    └── QRCodeScanPage.ets # 二维码扫描页面
```

## 核心技术

### 1. TOTP 算法实现

基于 RFC 6238 标准实现，关键步骤：
- 使用 HMAC-SHA1/SHA256/SHA512 计算哈希
- 动态截断生成 6 位数字验证码
- 30 秒时间窗口自动刷新

### 2. 数据存储

使用 HarmonyOS 的 Preferences API 实现数据持久化：
```typescript
// 保存账户列表
await preferences.put(KEY_ACCOUNTS, JSON.stringify(accounts));
await preferences.flush();
```

### 3. 加密支持

使用 HarmonyOS 的 `@ohos.security.cryptoFramework` 进行 HMAC 计算：
```typescript
const mac = cryptoFramework.createMac('HMACSHA1');
await mac.init(symKey);
await mac.update(dataBlob);
const result = await mac.doFinal();
```

## 如何使用

### 1. 添加账户

有三种方式添加账户：

#### 方式一：扫描二维码（推荐）
1. 点击底部的 "添加账户" 按钮
2. 选择 "扫描二维码"
3. 点击 "手动输入" 按钮
4. 粘贴或输入 `otpauth://` 格式的 URI
5. 点击 "确认添加"

示例 URI：
```
otpauth://totp/Google:user@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google
```

详细说明请参考 [二维码扫描指南](QRCODE_GUIDE.md)

#### 方式二：手动输入
1. 点击底部的 "添加账户" 按钮
2. 选择 "手动输入"
3. 填写发行者名称（如：Google、GitHub、Microsoft）
4. 填写账户名（如：user@example.com）
5. 输入 Base32 格式的密钥
6. 点击 "添加" 按钮

#### 方式三：相机实时扫描（开发中）
- 未来版本将支持相机实时扫描二维码

### 2. 查看验证码

- 打开应用即可看到所有账户的当前验证码
- 验证码每 30 秒自动刷新
- 右侧显示倒计时和进度环

### 3. 删除账户

- 左滑账户项
- 点击红色的删除按钮

## 获取密钥

大多数支持双因素认证的网站会提供：
1. **二维码** - 包含 otpauth:// URI
2. **密钥文本** - Base32 编码的字符串

例如：
```
密钥格式：JBSWY3DPEHPK3PXP
URI 格式：otpauth://totp/Example:user@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example
```

## 测试示例

可以使用以下测试账户验证功能：

**测试账户 1:**
- 发行者：TestService
- 账户名：test@example.com
- 密钥：JBSWY3DPEHPK3PXP

**测试账户 2:**
- 发行者：GitHub
- 账户名：developer@github.com
- 密钥：HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ

## 安全说明

⚠️ **重要提示：**

1. **备份密钥** - 务必在其他地方保存好你的密钥，以防数据丢失
2. **设备安全** - 确保设备有密码/指纹锁保护
3. **谨慎分享** - 永远不要将密钥分享给他人
4. **生产环境** - 建议在生产环境中增加以下功能：
   - 加密存储密钥
   - 生物识别验证
   - 云备份（加密）

## 构建和运行

### 前置条件
- HarmonyOS SDK API 9 或更高版本
- DevEco Studio 4.0 或更高版本

### 构建步骤
1. 使用 DevEco Studio 打开项目
2. 连接 HarmonyOS 设备或启动模拟器
3. 点击 Run 按钮或按 Shift+F10

### 调试
```bash
# 查看日志
hdc shell hilog | grep "Authenticator"
```

## 技术栈

- **语言**: ArkTS (TypeScript 超集)
- **框架**: ArkUI
- **加密**: @ohos.security.cryptoFramework
- **存储**: @ohos.data.preferences
- **路由**: @ohos.router
- **架构**: MVVM

## 待实现功能

✅ otpauth URI 解析支持
🔲 相机实时扫描二维码
🔲 从相册选择二维码
🔲 导入/导出功能
🔲 生物识别保护
🔲 云同步备份
🔲 搜索功能
🔲 分类管理
🔲 自定义主题
🔲 HOTP 支持（基于计数器）
🔲 Steam Guard 支持

## 参考资料

- [RFC 6238 - TOTP](https://tools.ietf.org/html/rfc6238)
- [RFC 4226 - HOTP](https://tools.ietf.org/html/rfc4226)
- [HarmonyOS 开发文档](https://developer.harmonyos.com/)
- [Google Authenticator](https://github.com/google/google-authenticator)

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！

## 作者

HarmonyOS 社区开发者

---

⭐ 如果这个项目对你有帮助，请给个 Star！
