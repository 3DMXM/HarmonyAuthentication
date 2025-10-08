import router from '@ohos.router';
import { QRCodeScanner } from '../utils/QRCodeScanner';
import { QRCodeDetector } from '../utils/QRCodeDetector';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';
import abilityAccessCtrl, { Permissions } from '@ohos.abilityAccessCtrl';
import hilog from '@ohos.hilog';
import deviceInfo from '@ohos.deviceInfo';

interface RouterParams {
  scanResult: string;
}

interface ImageSize {
  width: number;
  height: number;
}

interface PhotoSettings {
  quality: ESObject;
}

@Entry
@Component
struct QRCodeScanPage {
  @State inputUri: string = '';
  @State errorMessage: string = '';
  @State showManualInput: boolean = false;
  @State isScanning: boolean = false;
  @State scanMessage: string = '正在初始化相机...';
  @State hasPermission: boolean = false;
  @State currentStrategy: string = '';
  @State isTestMode: boolean = false;
  @State isCameraSupported: boolean = false;
  
  private surfaceId: string = '';
  private cameraManager?: ESObject;
  private cameraInput?: ESObject;
  private previewOutput?: ESObject;
  private photoOutput?: ESObject;
  private captureSession?: ESObject;
  private xComponentController: XComponentController = new XComponentController();
  private mReceiver?: ESObject;
  private scanInterval: number = -1;
  private context = getContext(this) as common.UIAbilityContext;
  private cameraModule?: ESObject;
  private imageModule?: ESObject;

  aboutToAppear(): void {
    // 检查设备是否支持相机
    this.checkCameraSupport();
    
    // 获取当前扫描策略
    this.currentStrategy = QRCodeDetector.getCurrentStrategy();
    hilog.info(0xFF00, 'QRCodeScanPage', 'Using scan strategy: %{public}s', this.currentStrategy);
    
    if (this.isCameraSupported) {
      this.checkCameraPermission();
    } else {
      this.scanMessage = '当前设备暂不支持相机扫码\n请使用手动输入功能';
      hilog.info(0xFF00, 'QRCodeScanPage', 'Camera not supported on this device');
    }
  }

  private checkCameraSupport(): void {
    try {
      // 检查设备类型，只在手机和平板上支持相机
      const deviceType = deviceInfo.deviceType;
      hilog.info(0xFF00, 'QRCodeScanPage', 'Device type: %{public}s', deviceType);
      
      // 只在 phone 和 tablet 设备上启用相机功能
      if (deviceType === 'phone' || deviceType === 'tablet' || deviceType === 'default') {
        // 动态导入相机模块
        this.loadCameraModules();
      } else {
        this.isCameraSupported = false;
        hilog.info(0xFF00, 'QRCodeScanPage', 'Camera not supported on device type: %{public}s', deviceType);
      }
    } catch (err) {
      this.isCameraSupported = false;
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to check camera support: %{public}s', JSON.stringify(err));
    }
  }

  private loadCameraModules(): void {
    try {
      // 动态加载相机和图像模块
      import('@ohos.multimedia.camera').then((camera: ESObject): Promise<ESObject> => {
        this.cameraModule = camera as ESObject;
        return import('@ohos.multimedia.image');
      }).then((image: ESObject): void => {
        this.imageModule = image as ESObject;
        this.isCameraSupported = true;
        hilog.info(0xFF00, 'QRCodeScanPage', 'Camera modules loaded successfully');
      }).catch((err: BusinessError): void => {
        this.isCameraSupported = false;
        this.scanMessage = '当前设备暂不支持相机扫码\n请使用手动输入功能';
        hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to load camera modules: %{public}s', JSON.stringify(err));
      });
    } catch (err) {
      this.isCameraSupported = false;
      hilog.error(0xFF00, 'QRCodeScanPage', 'Error loading camera modules: %{public}s', JSON.stringify(err));
    }
  }

  aboutToDisappear(): void {
    if (this.isCameraSupported) {
      this.releaseCamera();
    }
    if (this.scanInterval !== -1) {
      clearInterval(this.scanInterval);
      this.scanInterval = -1;
    }
  }

  build() {
    Column() {
      Row() {
        Button({ type: ButtonType.Normal }) {
          Text('')
            .fontSize(24)
            .fontColor(Color.White)
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.releaseCamera();
          router.back();
        })

        Text('扫描二维码')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ left: 12 })

        Blank()

        if (this.isCameraSupported && this.isScanning && !this.showManualInput) {
          Button({ type: ButtonType.Normal }) {
            Text('💡')
              .fontSize(20)
          }
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.toggleFlashlight();
          })
        }
      }
      .width('100%')
      .height(60)
      .backgroundColor('#0A59F7')
      .padding({ left: 16, right: 16 })

      if (!this.showManualInput) {
        Stack() {
          // 相机预览
          if (this.isCameraSupported && this.hasPermission && this.isScanning) {
            XComponent({
              id: 'componentId',
              type: 'surface',
              controller: this.xComponentController
            })
              .onLoad(() => {
                this.surfaceId = this.xComponentController.getXComponentSurfaceId();
                this.initCamera();
              })
              .width('100%')
              .height('100%')
          } else {
            Column() {
              Image($r('app.media.startIcon'))
                .width(120)
                .height(120)
                .opacity(0.3)
                .margin({ bottom: 20 })

              Text(this.scanMessage)
                .fontSize(16)
                .fontColor('#666666')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 10, left: 20, right: 20 })

              if (!this.isCameraSupported) {
                Text('请使用下方"手动输入"功能添加账户')
                  .fontSize(14)
                  .fontColor('#999999')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 10 })
              } else if (!this.hasPermission) {
                Button('授予相机权限')
                  .fontSize(15)
                  .backgroundColor('#0A59F7')
                  .fontColor(Color.White)
                  .margin({ top: 20 })
                  .onClick(() => {
                    this.requestCameraPermission();
                  })
              }
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .backgroundColor('#000000')
          }

          // 扫描框 - 仅在支持相机时显示
          if (this.isCameraSupported) {
            Column() {
              Column()
                .width(280)
                .height(280)
                .border({
                  width: 3,
                  color: '#0A59F7',
                  style: BorderStyle.Dashed
                })
                .borderRadius(12)

              Text('将二维码放入框内')
                .fontSize(14)
                .fontColor(Color.White)
                .margin({ top: 20 })
                .backgroundColor('rgba(0, 0, 0, 0.5)')
                .padding(10)
                .borderRadius(8)
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
          }
        }
        .width('100%')
        .layoutWeight(1)
      } else {
        Column()
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#F5F5F5')
      }

      Column() {
        if (!this.showManualInput) {
          Column() {
            Text('提示')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ bottom: 8 })

            Text('对准二维码自动识别')
              .fontSize(13)
              .fontColor('#CCCCCC')
          }
          .width('100%')
          .padding({ bottom: 20 })
        }

        if (this.showManualInput) {
          Column() {
            Text('输入 otpauth URI')
              .fontSize(14)
              .fontColor('#666666')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextArea({ placeholder: '粘贴或输入 otpauth:// 开头的 URI', text: this.inputUri })
              .width('100%')
              .height(100)
              .fontSize(14)
              .onChange((value: string) => {
                this.inputUri = value;
                this.errorMessage = '';
              })
              .margin({ bottom: 16 })

            if (this.errorMessage) {
              Text(this.errorMessage)
                .fontSize(13)
                .fontColor(Color.Red)
                .margin({ bottom: 12 })
            }

            Text('示例格式：')
              .fontSize(12)
              .fontColor('#999999')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 4 })

            Text('otpauth://totp/Google:user@gmail.com?secret=JBSWY3DPEHPK3PXP&issuer=Google')
              .fontSize(11)
              .fontColor('#CCCCCC')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ bottom: 20 })
          }
          .width('100%')
          .padding({ top: 10 })
        }

        Row({ space: 12 }) {
          Button(this.showManualInput ? '取消' : '手动输入')
            .width('48%')
            .height(48)
            .backgroundColor('#F0F0F0')
            .fontColor('#333333')
            .fontSize(15)
            .onClick(() => {
              if (this.showManualInput) {
                this.showManualInput = false;
                this.inputUri = '';
                this.errorMessage = '';
              } else {
                this.showManualInput = true;
              }
            })

          Button(this.showManualInput ? '确认添加' : '从相册选择')
            .width('48%')
            .height(48)
            .backgroundColor('#0A59F7')
            .fontColor(Color.White)
            .fontSize(15)
            .enabled(this.showManualInput) // 相册功能暂不可用
            .opacity(this.showManualInput ? 1 : 0.5)
            .onClick(() => {
              if (this.showManualInput) {
                this.handleManualInput();
              } else {
                AlertDialog.show({
                  message: '相册功能开发中，请使用手动输入',
                  autoCancel: true
                });
              }
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
  }

  private handleManualInput(): void {
    const uri = this.inputUri.trim();

    if (!uri) {
      this.errorMessage = '请输入 URI';
      return;
    }

    const extractedUri = QRCodeScanner.extractOtpauthUri(uri);
    if (!extractedUri) {
      this.errorMessage = '无效的 URI 格式，必须以 otpauth:// 开头';
      return;
    }

    if (!QRCodeScanner.isValidOtpauthUri(extractedUri)) {
      this.errorMessage = 'URI 格式不正确或密钥无效';
      return;
    }

    const result = QRCodeScanner.parseOtpauthUri(extractedUri);
    if (!result) {
      this.errorMessage = '解析 URI 失败';
      return;
    }

    const params: RouterParams = {
      scanResult: extractedUri
    };

    router.back({
      url: 'pages/Index',
      params: params
    });
  }

  // 检查相机权限
  private async checkCameraPermission(): Promise<void> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const permission: Permissions = 'ohos.permission.CAMERA';
      const grantStatus = await atManager.checkAccessToken(
        this.context.applicationInfo.accessTokenId,
        permission
      );

      if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        this.hasPermission = true;
        this.scanMessage = '正在启动相机...';
        this.isScanning = true;
      } else {
        this.hasPermission = false;
        this.scanMessage = '需要相机权限才能扫描二维码';
        await this.requestCameraPermission();
      }
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to check permission: %{public}s', JSON.stringify(err));
      this.scanMessage = '检查权限失败';
    }
  }

  // 请求相机权限
  private async requestCameraPermission(): Promise<void> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const permission: Permissions = 'ohos.permission.CAMERA';
      
      const result = await atManager.requestPermissionsFromUser(
        this.context,
        [permission]
      );

      if (result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        this.hasPermission = true;
        this.scanMessage = '正在启动相机...';
        this.isScanning = true;
      } else {
        this.hasPermission = false;
        this.scanMessage = '相机权限被拒绝，无法扫描';
        AlertDialog.show({
          title: '权限被拒绝',
          message: '需要相机权限才能扫描二维码，请在设置中授予权限',
          autoCancel: true
        });
      }
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to request permission: %{public}s', JSON.stringify(err));
      this.scanMessage = '请求权限失败';
    }
  }

  // 初始化相机
  private async initCamera(): Promise<void> {
    if (!this.isCameraSupported || !this.cameraModule || !this.imageModule) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Camera not supported or modules not loaded');
      this.scanMessage = '相机功能不可用';
      return;
    }

    try {
      hilog.info(0xFF00, 'QRCodeScanPage', 'Initializing camera...');
      
      const camera: ESObject = this.cameraModule;
      
      // 创建相机管理器
      this.cameraManager = camera.getCameraManager(this.context) as ESObject;
      if (!this.cameraManager) {
        throw new Error('Failed to get camera manager');
      }

      // 获取相机列表
      const cameras: ESObject[] = this.cameraManager.getSupportedCameras() as ESObject[];
      if (cameras.length === 0) {
        throw new Error('No camera available');
      }

      // 选择后置相机
      let cameraDevice: ESObject | undefined = cameras.find((cam: ESObject) => 
        cam.cameraPosition === camera.CameraPosition.CAMERA_POSITION_BACK) as ESObject | undefined;
      if (!cameraDevice) {
        cameraDevice = cameras[0] as ESObject;
      }

      // 创建相机输入
      this.cameraInput = this.cameraManager.createCameraInput(cameraDevice) as ESObject;
      await this.cameraInput.open();

      // 获取支持的输出能力
      const profiles: ESObject = this.cameraManager.getSupportedOutputCapability(cameraDevice) as ESObject;
      const previewProfile: ESObject = profiles.previewProfiles[0] as ESObject;
      const photoProfile: ESObject = profiles.photoProfiles[0] as ESObject;

      // 创建预览输出
      this.previewOutput = this.cameraManager.createPreviewOutput(
        previewProfile,
        this.surfaceId
      ) as ESObject;

      // 创建拍照输出（用于获取图像数据进行二维码识别）
      const photoSurfaceId: string = await this.createImageReceiver();
      this.photoOutput = this.cameraManager.createPhotoOutput(photoProfile, photoSurfaceId) as ESObject;

      // 创建会话
      this.captureSession = this.cameraManager.createCaptureSession() as ESObject;
      await this.captureSession.beginConfig();
      this.captureSession.addInput(this.cameraInput);
      this.captureSession.addOutput(this.previewOutput);
      this.captureSession.addOutput(this.photoOutput);
      await this.captureSession.commitConfig();
      await this.captureSession.start();

      hilog.info(0xFF00, 'QRCodeScanPage', 'Camera initialized successfully');
      this.scanMessage = '请将二维码对准扫描框';

      // 启动定时拍照扫描
      this.startScanning();

    } catch (err) {
      const error = err as BusinessError;
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to init camera: %{public}s', JSON.stringify(error));
      this.scanMessage = '相机启动失败: ' + error.message;
      this.isScanning = false;
    }
  }

  // 创建图像接收器
  private async createImageReceiver(): Promise<string> {
    if (!this.imageModule) {
      throw new Error('Image module not loaded');
    }

    const image: ESObject = this.imageModule;
    const size: ImageSize = { width: 1920, height: 1080 };
    this.mReceiver = image.createImageReceiver(
      size.width,
      size.height,
      image.ImageFormat.JPEG,
      8
    ) as ESObject;

    const surfaceId: string = await this.mReceiver.getReceivingSurfaceId() as string;
    
    // 监听图像数据
    this.mReceiver.on('imageArrival', (): void => {
      this.processImage();
    });

    return surfaceId;
  }

  // 开始扫描
  private startScanning(): void {
    if (this.scanInterval !== -1) {
      return;
    }

    // 每秒拍照一次进行二维码识别
    this.scanInterval = setInterval(() => {
      if (this.photoOutput && !this.showManualInput) {
        this.capturePhoto();
      }
    }, 1000);
  }

  // 拍照
  private async capturePhoto(): Promise<void> {
    if (!this.cameraModule) {
      return;
    }

    try {
      if (this.photoOutput) {
        const camera: ESObject = this.cameraModule;
        const photoSettings: PhotoSettings = {
          quality: camera.QualityLevel.QUALITY_LEVEL_MEDIUM as ESObject
        };
        await this.photoOutput.capture(photoSettings);
      }
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to capture photo: %{public}s', JSON.stringify(err));
    }
  }

  // 处理图像
  private async processImage(): Promise<void> {
    if (!this.imageModule) {
      return;
    }

    try {
      if (!this.mReceiver) {
        return;
      }

      const image: ESObject = this.imageModule;
      const img: ESObject = await this.mReceiver.readNextImage() as ESObject;
      const component: ESObject = await img.getComponent(image.ComponentType.JPEG) as ESObject;
      
      if (component && component.byteBuffer) {
        const buffer: ArrayBuffer = component.byteBuffer as ArrayBuffer;
        
        // 尝试识别二维码
        // 注意：这里简化了实现，实际应该使用专门的二维码识别库
        // 可以考虑集成 zxing 或使用 HarmonyOS 的扫码能力
        const result: string | null = await this.detectQRCode(buffer);
        
        if (result) {
          await img.release();
          this.handleScanResult(result);
          return;
        }
      }

      await img.release();
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to process image: %{public}s', JSON.stringify(err));
    }
  }

  // 检测二维码（使用QRCodeDetector）
  private async detectQRCode(buffer: ArrayBuffer): Promise<string | null> {
    try {
      // 使用 QRCodeDetector 进行识别
      const result = await QRCodeDetector.detectFromBuffer(buffer);
      
      if (result && QRCodeDetector.validateTotpUri(result)) {
        return result;
      }
      
      return null;
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to detect QR code: %{public}s', JSON.stringify(err));
      return null;
    }
  }

  // 处理扫描结果
  private handleScanResult(result: string): void {
    if (this.showManualInput) {
      return;
    }

    const extractedUri = QRCodeScanner.extractOtpauthUri(result);
    if (!extractedUri) {
      return;
    }

    if (!QRCodeScanner.isValidOtpauthUri(extractedUri)) {
      return;
    }

    // 停止扫描
    if (this.scanInterval !== -1) {
      clearInterval(this.scanInterval);
      this.scanInterval = -1;
    }

    // 震动反馈
    this.vibrate();

    // 返回结果
    const params: RouterParams = {
      scanResult: extractedUri
    };

    this.releaseCamera();

    router.back({
      url: 'pages/Index',
      params: params
    });
  }

  // 切换闪光灯
  private async toggleFlashlight(): Promise<void> {
    if (!this.cameraModule) {
      return;
    }

    try {
      if (!this.captureSession) {
        return;
      }

      const camera: ESObject = this.cameraModule;
      const isFlashOn: boolean = this.captureSession.hasFlash() as boolean;
      if (isFlashOn) {
        const currentMode: ESObject = this.captureSession.getFlashMode() as ESObject;
        if (currentMode === camera.FlashMode.FLASH_MODE_ALWAYS_OPEN) {
          this.captureSession.setFlashMode(camera.FlashMode.FLASH_MODE_CLOSE);
        } else {
          this.captureSession.setFlashMode(camera.FlashMode.FLASH_MODE_ALWAYS_OPEN);
        }
      }
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to toggle flashlight: %{public}s', JSON.stringify(err));
    }
  }

  // 震动反馈
  private vibrate(): void {
    try {
      // 简单的震动反馈
      // import vibrator from '@ohos.vibrator';
      // vibrator.vibrate(100);
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to vibrate: %{public}s', JSON.stringify(err));
    }
  }

  // 释放相机资源
  private async releaseCamera(): Promise<void> {
    try {
      if (this.scanInterval !== -1) {
        clearInterval(this.scanInterval);
        this.scanInterval = -1;
      }

      if (this.captureSession) {
        try {
          await this.captureSession.stop();
          await this.captureSession.release();
        } catch (err) {
          hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to release captureSession: %{public}s', JSON.stringify(err));
        }
        this.captureSession = undefined;
      }

      if (this.previewOutput) {
        try {
          await this.previewOutput.release();
        } catch (err) {
          hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to release previewOutput: %{public}s', JSON.stringify(err));
        }
        this.previewOutput = undefined;
      }

      if (this.photoOutput) {
        try {
          await this.photoOutput.release();
        } catch (err) {
          hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to release photoOutput: %{public}s', JSON.stringify(err));
        }
        this.photoOutput = undefined;
      }

      if (this.cameraInput) {
        try {
          await this.cameraInput.close();
        } catch (err) {
          hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to close cameraInput: %{public}s', JSON.stringify(err));
        }
        this.cameraInput = undefined;
      }

      if (this.mReceiver) {
        try {
          await this.mReceiver.release();
        } catch (err) {
          hilog.warn(0xFF00, 'QRCodeScanPage', 'Failed to release mReceiver: %{public}s', JSON.stringify(err));
        }
        this.mReceiver = undefined;
      }

      hilog.info(0xFF00, 'QRCodeScanPage', 'Camera released successfully');
    } catch (err) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Failed to release camera: %{public}s', JSON.stringify(err));
    }
  }
}
