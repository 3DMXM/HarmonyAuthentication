# 🧪 扫描功能测试指南

## 快速测试步骤

### 1. 启动应用并进入扫描页面
```
主页 → 点击"+ 添加账户" → 选择"扫描二维码"
```

### 2. 测试相机扫描功能

#### 方法一：模拟扫描测试
1. 在扫描界面点击 **"模拟扫描"** 按钮
2. 选择测试账户：
   - **Google 测试**：会添加 Google 测试账户
   - **GitHub 测试**：会添加 GitHub 测试账户
3. 验证账户是否成功添加并生成验证码

#### 方法二：手动输入测试
1. 点击右上角 ✏️ 图标切换到手动输入模式
2. 复制以下测试 URI 之一：

**Google 测试账户：**
```
otpauth://totp/Google:test@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google
```

**GitHub 测试账户：**
```
otpauth://totp/GitHub:dev@github.com?secret=HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ&issuer=GitHub
```

**Microsoft 测试账户：**
```
otpauth://totp/Microsoft:user@outlook.com?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Microsoft
```

3. 粘贴到输入框中
4. 点击 **"确认添加"**

### 3. 验证功能正常性

#### ✅ 检查项目清单

- [ ] 相机预览正常显示
- [ ] 扫描框和装饰显示正确
- [ ] 扫描状态指示正常
- [ ] 模式切换功能工作
- [ ] 模拟扫描能添加账户
- [ ] 手动输入能添加账户
- [ ] 验证码正常生成和刷新
- [ ] 删除账户功能正常

## 🔧 问题排查

### 常见问题及解决方案

#### 1. 相机黑屏
**可能原因：**
- 相机权限未授权
- 其他应用占用相机
- XComponent 初始化失败

**解决步骤：**
```
1. 检查设置 → 应用管理 → 身份验证器 → 权限 → 相机权限
2. 关闭其他可能使用相机的应用
3. 重启应用
4. 如仍有问题，使用手动输入模式
```

#### 2. 模拟扫描无反应
**检查：**
- 点击 AlertDialog 中的选项按钮
- 确认页面跳转正常
- 查看主页是否添加了账户

#### 3. 手动输入提示错误
**常见错误：**
- `无效的 URI 格式`：确保以 `otpauth://` 开头
- `URI 格式不正确`：检查密钥是否为 Base32 格式
- `请输入 URI`：确保输入框不为空

#### 4. 验证码不正确
**排查步骤：**
1. 确认设备时间准确
2. 检查密钥是否输入正确
3. 验证算法和参数设置

## 📊 性能测试

### 相机启动测试
```
预期：XComponent onLoad 后 100ms 内初始化相机
实际：查看日志中的时间戳
```

### 扫描响应测试
```
预期：模拟扫描 < 1 秒响应
实际：从点击到页面跳转的时间
```

### 内存管理测试
```
测试步骤：
1. 多次进入/退出扫描页面
2. 切换扫描/手动输入模式
3. 观察内存使用情况
```

## 🐛 调试信息

### 关键日志标识
```bash
# 相机相关
QRCodeScanPage: XComponent onLoad
QRCodeScanPage: Initializing camera
QRCodeScanPage: Camera initialized successfully

# 扫描相关  
QRCodeDetector: Starting QR code detection
QRCodeDetector: QR code detection completed

# 错误信息
QRCodeScanPage: Init camera error
QRCodeDetector: QR code detection failed
```

### 日志查看命令
```bash
# HarmonyOS 设备日志
hdc shell hilog | grep "QRCode"
hdc shell hilog | grep "Camera"
```

## 📋 测试报告模板

```markdown
## 扫描功能测试报告

### 测试环境
- 设备型号: _______________
- HarmonyOS 版本: _________
- 应用版本: v1.2.0

### 功能测试结果
- [ ] 相机预览: ✅ 正常 / ❌ 异常
- [ ] 扫描界面: ✅ 正常 / ❌ 异常  
- [ ] 模拟扫描: ✅ 正常 / ❌ 异常
- [ ] 手动输入: ✅ 正常 / ❌ 异常
- [ ] 模式切换: ✅ 正常 / ❌ 异常
- [ ] 验证码生成: ✅ 正常 / ❌ 异常

### 遇到的问题
1. _________________________________
2. _________________________________
3. _________________________________

### 建议改进
1. _________________________________
2. _________________________________
3. _________________________________
```

## 🎯 高级测试

### 边界条件测试

#### 1. 权限处理
```
测试步骤：
1. 拒绝相机权限
2. 进入扫描页面
3. 验证是否优雅降级到手动输入
```

#### 2. 异常URI处理
测试以下异常输入：
```
- 空字符串: ""
- 错误协议: "http://example.com"  
- 缺少密钥: "otpauth://totp/test"
- 无效密钥: "otpauth://totp/test?secret=INVALID"
- 超长URI: "otpauth://..." (>1000字符)
```

#### 3. 网络状况
```
- 测试完全离线使用
- 验证不依赖网络连接
- 确认本地处理功能
```

### 压力测试
```
1. 连续扫描测试：多次快速切换模式
2. 长时间运行：保持扫描页面开启30分钟
3. 资源清理：频繁进入退出扫描页面
```

## 🔗 相关链接

- [扫描功能使用指南](SCAN_GUIDE.md)
- [二维码格式说明](QRCODE_GUIDE.md)
- [项目架构文档](ARCHITECTURE.md)
- [完整 README](README.md)

---

💡 **提示**: 如果遇到问题，优先使用手动输入模式，这是最稳定的添加方式。

🆘 **求助**: 如有疑问，请在 GitHub Issues 中反馈，附上测试报告和日志信息。