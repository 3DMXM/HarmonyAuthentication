import router from '@ohos.router';
import { QRCodeScanner } from '../utils/QRCodeScanner';

interface RouterParams {
  scanResult: string;
}

@Entry
@Component
struct QRCodeScanPage {
  @State inputUri: string = '';
  @State errorMessage: string = '';
  @State showManualInput: boolean = false;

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

      Column() {
        Column() {
          Image($r('app.media.startIcon'))
            .width(240)
            .height(240)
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
        .margin({ top: 60, bottom: 30 })

        Text('相机功能开发中...')
          .fontSize(16)
          .fontColor('#666666')
          .margin({ bottom: 10 })

        Text('请使用手动输入功能')
          .fontSize(14)
          .fontColor('#999999')
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F5F5F5')

      Column() {
        if (!this.showManualInput) {
          Column() {
            Text('提示')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ bottom: 8 })

            Text('请将二维码放入框内')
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
            .onClick(() => {
              if (this.showManualInput) {
                this.handleManualInput();
              } else {
                AlertDialog.show({
                  message: '相册功能开发中，请使用手动输入',
                  autoCancel: true
                });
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
