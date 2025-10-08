import router from '@ohos.router';
import { QRCodeScanner } from '../utils/QRCodeScanner';

/**
 * 测试用二维码生成页面
 * 用于生成测试二维码以验证扫码功能
 */
@Entry
@Component
struct QRCodeTestPage {
  @State issuer: string = 'TestApp';
  @State accountName: string = 'test@example.com';
  @State secret: string = 'JBSWY3DPEHPK3PXP';
  @State generatedUri: string = '';
  @State qrCodeSize: number = 280;

  aboutToAppear(): void {
    this.generateUri();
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

        Text('测试二维码生成')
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

      Scroll() {
        Column() {
          // 二维码显示区域
          Column() {
            Text('扫描此二维码进行测试')
              .fontSize(16)
              .fontColor('#666666')
              .margin({ bottom: 20 })

            // 二维码占位
            Column() {
              Text('📱')
                .fontSize(80)
                .margin({ bottom: 10 })

              Text('二维码显示区域')
                .fontSize(14)
                .fontColor('#999999')
                .margin({ bottom: 5 })

              Text('需要集成二维码生成库')
                .fontSize(12)
                .fontColor('#CCCCCC')
            }
            .width(this.qrCodeSize)
            .height(this.qrCodeSize)
            .backgroundColor('#F5F5F5')
            .border({
              width: 2,
              color: '#0A59F7',
              style: BorderStyle.Solid
            })
            .borderRadius(12)
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 20 })

            // URI 显示
            Column() {
              Text('生成的 URI：')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              TextArea({ text: this.generatedUri })
                .width('100%')
                .height(80)
                .fontSize(12)
                .backgroundColor('#F5F5F5')
                .borderRadius(8)
                .enabled(false)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ bottom: 20 })
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 参数配置
          Column() {
            Text('配置参数')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            // 发行者
            Column() {
              Text('发行者 (Issuer)')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              TextInput({ text: this.issuer })
                .width('100%')
                .height(44)
                .fontSize(15)
                .onChange((value: string) => {
                  this.issuer = value;
                  this.generateUri();
                })
            }
            .width('100%')
            .margin({ bottom: 16 })

            // 账户名
            Column() {
              Text('账户名 (Account)')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              TextInput({ text: this.accountName })
                .width('100%')
                .height(44)
                .fontSize(15)
                .onChange((value: string) => {
                  this.accountName = value;
                  this.generateUri();
                })
            }
            .width('100%')
            .margin({ bottom: 16 })

            // 密钥
            Column() {
              Text('密钥 (Secret)')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              TextInput({ text: this.secret })
                .width('100%')
                .height(44)
                .fontSize(15)
                .maxLength(32)
                .onChange((value: string) => {
                  this.secret = value.toUpperCase();
                  this.generateUri();
                })

              Text('仅支持 Base32 字符：A-Z, 2-7')
                .fontSize(12)
                .fontColor('#999999')
                .margin({ top: 4 })
            }
            .width('100%')
            .margin({ bottom: 16 })

            // 预设测试账户
            Column() {
              Text('快速测试')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 8 })

              Row({ space: 8 }) {
                Button('Google 账户')
                  .fontSize(14)
                  .height(36)
                  .backgroundColor('#F0F0F0')
                  .fontColor('#333333')
                  .onClick(() => {
                    this.issuer = 'Google';
                    this.accountName = 'user@gmail.com';
                    this.secret = 'JBSWY3DPEHPK3PXP';
                    this.generateUri();
                  })

                Button('GitHub 账户')
                  .fontSize(14)
                  .height(36)
                  .backgroundColor('#F0F0F0')
                  .fontColor('#333333')
                  .onClick(() => {
                    this.issuer = 'GitHub';
                    this.accountName = 'developer';
                    this.secret = 'JBSWY3DPEHPK3PXQ';
                    this.generateUri();
                  })

                Button('微软账户')
                  .fontSize(14)
                  .height(36)
                  .backgroundColor('#F0F0F0')
                  .fontColor('#333333')
                  .onClick(() => {
                    this.issuer = 'Microsoft';
                    this.accountName = 'user@outlook.com';
                    this.secret = 'JBSWY3DPEHPK3PXR';
                    this.generateUri();
                  })
              }
              .width('100%')
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 操作按钮
          Column({ space: 12 }) {
            Button('复制 URI')
              .width('100%')
              .height(48)
              .fontSize(16)
              .backgroundColor('#0A59F7')
              .fontColor(Color.White)
              .onClick(() => {
                // TODO: 实现复制到剪贴板功能
                // import pasteboard from '@ohos.pasteboard';
                AlertDialog.show({
                  message: 'URI 已复制到剪贴板（功能待实现）',
                  autoCancel: true
                });
              })

            Button('使用在线工具生成')
              .width('100%')
              .height(48)
              .fontSize(16)
              .backgroundColor('#F0F0F0')
              .fontColor('#333333')
              .onClick(() => {
                AlertDialog.show({
                  title: '在线生成工具',
                  message: '请访问以下网站生成二维码：\n\n' +
                  '1. https://www.qr-code-generator.com/\n' +
                  '2. https://www.the-qrcode-generator.com/\n\n' +
                  '将上方的 URI 粘贴到工具中生成',
                  autoCancel: true
                });
              })
          }
          .width('100%')
          .padding(20)

          // 说明
          Column() {
            Text('使用说明')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 12 })

            Text('1. 配置上方的参数\n' +
              '2. 使用在线工具生成二维码\n' +
              '3. 或在其他设备上显示二维码\n' +
              '4. 使用本应用的扫码功能进行测试')
              .fontSize(14)
              .fontColor('#666666')
              .lineHeight(24)
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFF8E1')
          .borderRadius(12)
          .margin({ bottom: 20 })
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F5F5F5')
    }
    .width('100%')
    .height('100%')
  }

  // 生成 URI
  private generateUri(): void {
    if (this.issuer && this.accountName && this.secret) {
      this.generatedUri = QRCodeScanner.generateExampleUri(
        this.issuer,
        this.accountName,
        this.secret
      );
    } else {
      this.generatedUri = '';
    }
  }
}
