# 相机扫码功能 - 快速启动

## 🎯 当前状态

✅ **已完成**
- 相机权限管理
- 相机预览功能
- 图像采集机制
- 手动输入备选方案
- 基础 UI 界面

⚠️ **待完成**
- 二维码识别库集成（核心功能）

## 🚀 快速开始

### 1. 测试手动输入功能（立即可用）

```typescript
// 在主页点击"添加账户" -> "扫描二维码"
// 点击"手动输入"按钮
// 粘贴或输入以下测试 URI：
otpauth://totp/Google:user@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google
```

### 2. 测试相机预览（立即可用）

1. 启动应用
2. 进入"扫描二维码"页面
3. 授予相机权限
4. 查看相机预览是否正常
5. 测试闪光灯开关

### 3. 完成二维码识别功能（需要操作）

#### 选项 A：使用 HarmonyOS ScanKit（推荐）

1. 检查 HarmonyOS 是否提供扫码能力
2. 在 `oh-package.json5` 中添加依赖
3. 更新 `QRCodeDetector.ets`：

```typescript
// 导入扫码库
import scanBarcode from '@ohos.scanBarcode'; // 假设的 API

// 更新 detectFromBuffer 方法
static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    const result = await scanBarcode.decode({
      data: imageBuffer,
      format: scanBarcode.BarcodeFormat.QR_CODE
    });
    return result?.text || null;
  } catch (error) {
    hilog.error(this.DOMAIN, this.TAG, 'Scan failed: %{public}s', JSON.stringify(error));
    return null;
  }
}
```

#### 选项 B：集成第三方库

1. 安装依赖（例如 zxing）：
```bash
ohpm install @ohos/zxing
```

2. 在 `QRCodeDetector.ets` 中集成：
```typescript
import { BarcodeReader } from '@ohos/zxing';

static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    const reader = new BarcodeReader();
    const result = await reader.decode(imageBuffer);
    return result?.text || null;
  } catch (error) {
    return null;
  }
}
```

#### 选项 C：模拟识别（用于演示）

临时修改 `QRCodeDetector.ets` 以模拟识别：

```typescript
static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    // 模拟识别延迟
    await new Promise<void>(resolve => setTimeout(resolve, 1000));
    
    // 模拟识别成功（用于演示）
    // 实际使用时请删除此段代码
    const mockUri = 'otpauth://totp/TestApp:demo@test.com?secret=JBSWY3DPEHPK3PXP&issuer=TestApp';
    
    // 随机返回识别结果（20% 成功率）
    if (Math.random() < 0.2) {
      hilog.info(this.DOMAIN, this.TAG, 'Mock QR code detected');
      return mockUri;
    }
    
    return null;
  } catch (error) {
    return null;
  }
}
```

## 📱 使用流程

### 扫描二维码
1. 打开应用
2. 点击"添加账户"或"扫描二维码"
3. 授予相机权限
4. 将二维码对准扫描框
5. 等待自动识别（每秒检测一次）
6. 识别成功后自动返回

### 手动输入
1. 在扫码页面点击"手动输入"
2. 粘贴或输入 `otpauth://` 开头的 URI
3. 点击"确认添加"
4. 完成账户添加

### 使用闪光灯
1. 在扫码页面（相机模式）
2. 点击右上角的"💡"按钮
3. 闪光灯开启/关闭

## 🧪 测试建议

### 测试 URI 示例

```typescript
// Google 账户
otpauth://totp/Google:user@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google

// GitHub 账户
otpauth://totp/GitHub:developer?secret=JBSWY3DPEHPK3PXQ&issuer=GitHub

// Microsoft 账户
otpauth://totp/Microsoft:user@outlook.com?secret=JBSWY3DPEHPK3PXR&issuer=Microsoft
```

### 生成测试二维码

1. **在线工具**
   - https://www.qr-code-generator.com/
   - https://www.the-qrcode-generator.com/
   
2. **使用测试页面**
   - 在路由中添加测试页面（可选）
   - 配置参数并生成 URI
   - 使用其他设备显示二维码

3. **命令行工具**
   ```bash
   # 使用 qrencode（如果已安装）
   qrencode -o test_qr.png 'otpauth://totp/Test:user@test.com?secret=JBSWY3DPEHPK3PXP&issuer=Test'
   ```

## 🐛 故障排除

### 相机无法启动
- ✅ 检查权限是否已授予
- ✅ 在设置中手动授予相机权限
- ✅ 重启应用

### 识别不到二维码
- ⚠️ 需要先集成识别库
- ✅ 确保光线充足
- ✅ 保持二维码清晰
- ✅ 调整距离（20-30cm）

### 权限被拒绝
- ✅ 点击"授予相机权限"按钮
- ✅ 在系统设置中手动授权
- ✅ 使用"手动输入"作为备选

## 📝 开发检查清单

- [x] 相机权限配置
- [x] 相机预览实现
- [x] 图像采集机制
- [x] 手动输入功能
- [x] UI 界面设计
- [x] 资源管理
- [ ] **二维码识别集成**（待完成）
- [ ] 识别功能测试
- [ ] 性能优化
- [ ] 用户体验优化

## 🔗 相关文档

- 📖 [详细使用指南](./CAMERA_SCAN_GUIDE.md)
- 📊 [实现总结](./CAMERA_IMPLEMENTATION_SUMMARY.md)
- 🔧 [架构文档](./ARCHITECTURE.md)

## 💡 下一步

1. **立即**: 选择并集成二维码识别库
2. **测试**: 在真机上测试扫码功能
3. **优化**: 根据测试结果优化性能
4. **完善**: 添加更多用户反馈

## 📞 需要帮助？

如果遇到问题：
1. 查看 `CAMERA_SCAN_GUIDE.md` 中的故障排除
2. 检查日志输出（搜索 'QRCodeScanPage' 和 'QRCodeDetector'）
3. 确认设备支持相机功能
4. 提交 Issue 描述问题

---

**提示**: 当前可以正常使用手动输入功能添加账户，相机功能需要集成识别库后才能完整使用。
