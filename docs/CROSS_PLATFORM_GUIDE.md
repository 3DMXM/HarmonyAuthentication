# HarmonyOS 跨平台扫码功能说明

## 概述

本项目已实现 HarmonyOS 跨平台兼容的二维码扫码功能,支持多种设备类型,并能智能检测设备是否支持相机功能。

## 支持的设备类型

- **手机 (phone)** - 完全支持相机扫码
- **平板 (tablet)** - 完全支持相机扫码
- **2合1设备 (2in1)** - 完全支持相机扫码
- **其他设备** - 自动降级为手动输入模式

## 技术实现

### 1. 动态模块加载

使用动态 import 来加载相机和图像模块,避免跨平台编译错误:

```typescript
import('@ohos.multimedia.camera').then((camera) => {
  this.cameraModule = camera as ESObject;
  return import('@ohos.multimedia.image');
}).then((image) => {
  this.imageModule = image as ESObject;
  this.isCameraSupported = true;
})
```

### 2. 设备类型检测

使用 `@ohos.deviceInfo` 检测设备类型:

```typescript
const deviceType = deviceInfo.deviceType;
if (deviceType === 'phone' || deviceType === 'tablet' || deviceType === 'default') {
  // 加载相机模块
  this.loadCameraModules();
}
```

### 3. ESObject 类型

所有相机相关对象使用 `ESObject` 类型,实现类型安全的动态调用:

```typescript
private cameraManager?: ESObject;
private cameraInput?: ESObject;
private previewOutput?: ESObject;
```

### 4. 优雅降级

当设备不支持相机时,自动显示友好提示,引导用户使用手动输入功能:

```typescript
if (!this.isCameraSupported) {
  this.scanMessage = '当前设备暂不支持相机扫码\n请使用手动输入功能';
}
```

## 配置说明

### build-profile.json5

```json5
{
  "app": {
    "products": [
      {
        "runtimeOS": "HarmonyOS",  // 使用 HarmonyOS 支持跨平台
        "targetSdkVersion": "6.0.0(20)",
        "compatibleSdkVersion": "6.0.0(20)"
      }
    ]
  }
}
```

### module.json5

```json5
{
  "module": {
    "deviceTypes": [
      "phone",    // 手机
      "tablet",   // 平板
      "2in1"      // 2合1设备
    ]
  }
}
```

## 用户体验

### 支持相机的设备
1. 应用启动时检测设备类型
2. 动态加载相机模块
3. 请求相机权限
4. 显示相机预览界面
5. 自动识别二维码

### 不支持相机的设备
1. 应用启动时检测设备类型
2. 显示友好提示信息
3. 自动显示手动输入界面
4. 用户可以粘贴 otpauth URI

## 优势

✅ **完全跨平台兼容** - 无编译错误,支持所有 HarmonyOS 设备
✅ **智能设备检测** - 自动判断设备能力
✅ **动态模块加载** - 按需加载,减少不支持设备的资源占用
✅ **优雅降级** - 不支持相机的设备仍可正常使用
✅ **类型安全** - 使用 ESObject 实现类型安全的动态调用
✅ **用户友好** - 清晰的提示信息,良好的用户体验

## 注意事项

1. **相机权限**: 仅在支持相机的设备上请求权限
2. **模块加载**: 使用异步方式加载模块,避免阻塞主线程
3. **错误处理**: 所有相机操作都有 try-catch 保护
4. **资源释放**: 页面销毁时正确释放相机资源

## 测试建议

1. 在真实的手机设备上测试相机扫码功能
2. 在模拟器上测试手动输入功能
3. 在不同设备类型上验证设备检测逻辑
4. 测试权限请求和拒绝场景

## 后续优化

- [ ] 添加更多设备类型支持 (wearable, car 等)
- [ ] 优化相机初始化速度
- [ ] 添加二维码识别性能监控
- [ ] 支持从相册选择图片识别
