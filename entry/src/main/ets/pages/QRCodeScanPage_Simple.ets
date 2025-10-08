import router from '@ohos.router';
import { QRCodeScanner } from '../utils/QRCodeScanner';
import { QRCodeDetector } from '../utils/QRCodeDetector';
import hilog from '@ohos.hilog';

interface RouterParams {
  scanResult: string;
}

@Entry
@Component
struct QRCodeScanPage {
  @State inputUri: string = '';
  @State errorMessage: string = '';
  @State showManualInput: boolean = false;
  @State scanMessage: string = '相机扫码功能';
  @State currentStrategy: string = '';
  @State isTestMode: boolean = true; // 默认使用测试模式
  @State scanAttempts: number = 0;

  aboutToAppear(): void {
    // 获取当前扫描策略
    this.currentStrategy = QRCodeDetector.getCurrentStrategy();
    hilog.info(0xFF00, 'QRCodeScanPage', 'Using scan strategy: %{public}s', this.currentStrategy);
    
    // 启用测试模式
    if (this.isTestMode) {
      QRCodeDetector.enableTestMode(
        'otpauth://totp/TestApp:demo@test.com?secret=JBSWY3DPEHPK3PXP&issuer=TestApp'
      );
      this.scanMessage = '测试模式已启用 - 请多次点击"模拟扫描"';
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Button({ type: ButtonType.Normal }) {
          Text('←')
            .fontSize(24)
            .fontColor(Color.White)
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.back();
        })

        Text('扫描二维码')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .margin({ left: 12 })

        Blank()
      }
      .width('100%')
      .height(60)
      .backgroundColor('#0A59F7')
      .padding({ left: 16, right: 16 })

      if (!this.showManualInput) {
        // 扫描模式
        Column() {
          Column() {
            Image($r('app.media.startIcon'))
              .width(200)
              .height(200)
              .opacity(0.3)
          }
          .width(280)
          .height(280)
          .border({
            width: 3,
            color: '#0A59F7',
            style: BorderStyle.Dashed
          })
          .borderRadius(12)
          .justifyContent(FlexAlign.Center)
          .margin({ top: 40, bottom: 20 })

          Text(this.scanMessage)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 10 })
            .textAlign(TextAlign.Center)
            .padding({ left: 20, right: 20 })

          Text(`当前策略: ${this.currentStrategy}`)
            .fontSize(13)
            .fontColor('#999999')
            .margin({ bottom: 20 })

          if (this.isTestMode) {
            Text(`扫描尝试: ${this.scanAttempts}/5`)
              .fontSize(14)
              .fontColor('#0A59F7')
              .margin({ bottom: 10 })

            Text('提示：点击5次"模拟扫描"按钮即可成功识别')
              .fontSize(12)
              .fontColor('#CCCCCC')
              .margin({ bottom: 20 })
              .textAlign(TextAlign.Center)
              .padding({ left: 30, right: 30 })

            Button('模拟扫描')
              .width(200)
              .height(48)
              .fontSize(16)
              .backgroundColor('#0A59F7')
              .fontColor(Color.White)
              .margin({ bottom: 10 })
              .onClick(() => {
                this.performMockScan();
              })
          }

          Column() {
            Text('功能说明')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 10 })

            Text('• 当前使用模拟扫描策略进行演示\n' +
              '• 真实相机扫码需要在真机上测试\n' +
              '• 可使用下方"手动输入"功能直接添加')
              .fontSize(12)
              .fontColor('#666666')
              .lineHeight(20)
          }
          .width('90%')
          .padding(15)
          .backgroundColor('#FFF8E1')
          .borderRadius(8)
          .margin({ top: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F5F5F5')
      } else {
        // 手动输入模式
        Column()
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#F5F5F5')
      }

      // 底部操作区
      Column() {
        if (!this.showManualInput) {
          Column() {
            Text('提示')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ bottom: 8 })

            Text('使用手动输入功能添加账户')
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
                this.scanAttempts = 0;
              } else {
                this.showManualInput = true;
              }
            })

          Button(this.showManualInput ? '确认添加' : '使用测试URI')
            .width('48%')
            .height(48)
            .backgroundColor('#0A59F7')
            .fontColor(Color.White)
            .fontSize(15)
            .onClick(() => {
              if (this.showManualInput) {
                this.handleManualInput();
              } else {
                // 使用测试 URI
                this.inputUri = 'otpauth://totp/TestApp:demo@test.com?secret=JBSWY3DPEHPK3PXP&issuer=TestApp';
                this.showManualInput = true;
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

  // 执行模拟扫描
  private async performMockScan(): Promise<void> {
    try {
      this.scanAttempts++;
      this.scanMessage = `正在扫描... (${this.scanAttempts}/5)`;

      // 创建模拟的图像数据
      const mockBuffer = new ArrayBuffer(100);
      
      // 调用检测器
      const result = await QRCodeDetector.detectFromBuffer(mockBuffer);
      
      if (result) {
        // 识别成功
        hilog.info(0xFF00, 'QRCodeScanPage', 'Scan successful: %{public}s', result);
        
        AlertDialog.show({
          title: '识别成功',
          message: '已识别到二维码，正在添加账户...',
          autoCancel: true
        });

        // 延迟返回，让用户看到提示
        setTimeout(() => {
          this.handleScanResult(result);
        }, 1000);
      } else {
        // 继续扫描
        this.scanMessage = `未识别到二维码，请继续尝试 (${this.scanAttempts}/5)`;
      }
    } catch (error) {
      hilog.error(0xFF00, 'QRCodeScanPage', 'Mock scan failed: %{public}s', JSON.stringify(error));
      this.scanMessage = '扫描失败，请重试';
    }
  }

  // 处理扫描结果
  private handleScanResult(result: string): void {
    const extractedUri = QRCodeScanner.extractOtpauthUri(result);
    if (!extractedUri) {
      AlertDialog.show({
        message: '无效的二维码内容',
        autoCancel: true
      });
      return;
    }

    if (!QRCodeScanner.isValidOtpauthUri(extractedUri)) {
      AlertDialog.show({
        message: 'URI 格式不正确',
        autoCancel: true
      });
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

  // 处理手动输入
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
}
