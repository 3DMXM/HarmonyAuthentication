# 相机扫码功能使用指南

## 功能概述

本应用已实现基本的相机扫码功能框架，包括：
- 相机权限管理
- 相机预览
- 定时拍照
- 闪光灯控制
- 手动输入备选方案

## 当前实现状态

### ✅ 已完成
1. **权限管理**
   - 自动检查相机权限
   - 动态请求权限
   - 权限被拒绝的友好提示

2. **相机功能**
   - 相机预览显示
   - 后置摄像头优先
   - 自动对焦
   - 闪光灯开关
   - 定时拍照（每秒一次）

3. **UI界面**
   - 扫描框指示
   - 状态提示
   - 手动输入备选方案
   - 返回按钮
   - 闪光灯按钮

### ⚠️ 待完善
1. **二维码识别**
   - 目前 `QRCodeDetector.detectFromBuffer()` 返回 null
   - 需要集成第三方二维码识别库

## 集成二维码识别库

### 方案一：使用 HarmonyOS ScanKit（推荐）

如果 HarmonyOS 提供了官方的扫码能力，可以直接使用：

```typescript
// 在 QRCodeDetector.ets 中
import scanBarcode from '@ohos.scanBarcode'; // 假设的API

static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    const result = await scanBarcode.decode({
      data: imageBuffer,
      format: scanBarcode.BarcodeFormat.QR_CODE
    });
    return result?.text || null;
  } catch (error) {
    return null;
  }
}
```

### 方案二：集成 ZXing 库

1. **安装依赖**（如果有 HarmonyOS 版本）
```bash
ohpm install @ohos/zxing
```

2. **更新 QRCodeDetector.ets**
```typescript
import { BarcodeReader, BarcodeFormat } from '@ohos/zxing';

static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    const reader = new BarcodeReader();
    const result = await reader.decode(imageBuffer, {
      formats: [BarcodeFormat.QR_CODE],
      tryHarder: true
    });
    return result?.text || null;
  } catch (error) {
    return null;
  }
}
```

### 方案三：使用云端 API

对于临时方案，可以使用云端识别服务：

```typescript
static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    // 将图像转换为 base64
    const base64 = arrayBufferToBase64(imageBuffer);
    
    // 调用云端 API
    const response = await fetch('https://api.example.com/qr-decode', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ image: base64 })
    });
    
    const data = await response.json();
    return data?.text || null;
  } catch (error) {
    return null;
  }
}
```

### 方案四：纯 JavaScript 实现

使用 jsQR 等纯 JS 库（性能可能较差）：

```typescript
// 需要先将图像转换为 ImageData 格式
import jsQR from 'jsqr';

static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
  try {
    // 将 ArrayBuffer 转换为 ImageData
    const imageData = await convertToImageData(imageBuffer);
    
    const code = jsQR(
      imageData.data,
      imageData.width,
      imageData.height,
      {
        inversionAttempts: "dontInvert",
      }
    );
    
    return code?.data || null;
  } catch (error) {
    return null;
  }
}
```

## 使用说明

### 基本使用流程

1. **启动扫码**
   - 进入"扫描二维码"页面
   - 应用会自动请求相机权限
   - 授权后相机自动启动

2. **扫描二维码**
   - 将二维码对准屏幕中央的扫描框
   - 应用会自动识别（每秒检测一次）
   - 识别成功后会震动反馈并自动返回

3. **使用闪光灯**
   - 点击右上角的"💡"按钮
   - 可在暗光环境下提高识别率

4. **手动输入**
   - 如果扫码失败，可点击"手动输入"按钮
   - 粘贴或输入 otpauth:// 格式的 URI
   - 点击"确认添加"完成

### 权限说明

应用需要以下权限：
- **ohos.permission.CAMERA**: 用于访问相机进行二维码扫描

权限配置位置：`entry/src/main/module.json5`

```json5
"requestPermissions": [
  {
    "name": "ohos.permission.CAMERA",
    "reason": "$string:camera_permission_reason",
    "usedScene": {
      "abilities": ["EntryAbility"],
      "when": "inuse"
    }
  }
]
```

## 性能优化建议

### 1. 降低扫描频率
```typescript
// 在 startScanning() 中调整间隔
this.scanInterval = setInterval(() => {
  if (this.photoOutput && !this.showManualInput) {
    this.capturePhoto();
  }
}, 2000); // 改为2秒扫描一次，降低CPU占用
```

### 2. 降低图像分辨率
```typescript
// 在 createImageReceiver() 中
const size = { width: 1280, height: 720 }; // 使用较低分辨率
```

### 3. 图像预处理
```typescript
// 在 processImage() 中添加
const preprocessed = await QRCodeDetector.preprocessImage(buffer);
const result = await this.detectQRCode(preprocessed);
```

### 4. 区域检测
只检测中央区域的图像，提高识别速度：
```typescript
// 裁剪图像中央部分
const croppedBuffer = cropImageCenter(buffer, 800, 800);
const result = await this.detectQRCode(croppedBuffer);
```

## 故障排除

### 相机无法启动
1. 检查权限是否授予
2. 检查设备是否有相机
3. 检查其他应用是否占用相机

### 识别速度慢
1. 降低扫描频率
2. 降低图像分辨率
3. 使用更高效的识别库
4. 启用图像预处理

### 识别率低
1. 确保光线充足
2. 调整相机对焦
3. 保持二维码清晰
4. 增加图像预处理步骤

## 测试建议

### 测试用例

1. **正常扫码测试**
   - 生成测试二维码
   - 在不同光线条件下测试
   - 测试不同距离

2. **权限测试**
   - 首次使用测试
   - 权限拒绝场景
   - 权限撤销后再次请求

3. **异常测试**
   - 扫描非二维码图案
   - 扫描损坏的二维码
   - 相机被占用情况

4. **性能测试**
   - 长时间扫描电量消耗
   - CPU 占用率
   - 内存占用

### 测试二维码

可以使用以下 URI 生成测试二维码：

```
otpauth://totp/TestApp:test@example.com?secret=JBSWY3DPEHPK3PXP&issuer=TestApp
```

在线生成工具：
- https://www.qr-code-generator.com/
- https://www.the-qrcode-generator.com/

## 后续改进

1. **增强识别能力**
   - 集成更强大的识别库
   - 支持批量识别
   - 支持更多二维码格式

2. **用户体验优化**
   - 添加扫描动画
   - 添加声音反馈
   - 优化 UI 交互

3. **功能扩展**
   - 支持从相册选择
   - 支持识别历史
   - 支持手电筒亮度调节

4. **稳定性提升**
   - 更完善的错误处理
   - 资源管理优化
   - 崩溃保护

## 相关文件

- `entry/src/main/ets/pages/QRCodeScanPage.ets` - 扫码页面
- `entry/src/main/ets/utils/QRCodeDetector.ets` - 二维码检测工具
- `entry/src/main/ets/utils/QRCodeScanner.ets` - 二维码解析工具
- `entry/src/main/module.json5` - 权限配置

## 参考资料

- [HarmonyOS 相机开发指南](https://developer.harmonyos.com/cn/docs/documentation/doc-guides/camera-overview-0000001064968881)
- [HarmonyOS 权限管理](https://developer.harmonyos.com/cn/docs/documentation/doc-guides/security-permissions-overview-0000001058144485)
- [ZXing 项目](https://github.com/zxing/zxing)

## 贡献

欢迎提交 Issue 和 Pull Request 来改进扫码功能！
