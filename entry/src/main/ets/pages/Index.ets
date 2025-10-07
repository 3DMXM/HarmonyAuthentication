import { AuthenticatorViewModel, TokenItem } from '../viewmodels/AuthenticatorViewModel';
import { QRCodeScanner } from '../utils/QRCodeScanner';
import router from '@ohos.router';

@Entry
@Component
struct Index {
  @State tokenItems: TokenItem[] = [];
  @State showAddDialog: boolean = false;
  @State showAddMethodDialog: boolean = false;
  @State newIssuer: string = '';
  @State newAccountName: string = '';
  @State newSecret: string = '';
  
  private viewModel: AuthenticatorViewModel = new AuthenticatorViewModel();
  private context: Context = getContext(this) as Context;

  async aboutToAppear() {
    // 初始化 ViewModel
    await this.viewModel.init(this.context);
    
    // 设置更新回调
    this.viewModel.setUpdateCallback(() => {
      this.refreshTokens();
    });
    
    // 加载初始数据
    await this.refreshTokens();
    
    // 开始自动更新
    this.viewModel.startAutoUpdate();

    // 检查是否有扫描结果返回
    const params = router.getParams() as Record<string, string>;
    if (params?.scanResult) {
      this.handleScanResult(params.scanResult);
    }
  }

  aboutToDisappear() {
    // 停止自动更新
    this.viewModel.stopAutoUpdate();
  }

  async refreshTokens() {
    this.tokenItems = await this.viewModel.getTokenItems();
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('身份验证器')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width('100%')
      .height(60)
      .backgroundColor('#0A59F7')
      .padding({ left: 20, right: 20 })
      .justifyContent(FlexAlign.SpaceBetween)

      // 主内容区域
      if (this.tokenItems.length === 0) {
        // 空状态
        Column() {
          Image($r('app.media.startIcon'))
            .width(120)
            .height(120)
            .opacity(0.3)
            .margin({ bottom: 20 })

          Text('没有账户')
            .fontSize(18)
            .fontColor('#999999')
            .margin({ bottom: 10 })

          Text('点击下方按钮添加账户')
            .fontSize(14)
            .fontColor('#CCCCCC')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 账户列表
        List({ space: 12 }) {
          ForEach(this.tokenItems, (item: TokenItem) => {
            ListItem() {
              this.TokenItemView(item)
            }
            .swipeAction({ end: this.DeleteButton(item) })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .divider({ strokeWidth: 1, color: '#F0F0F0' })
      }

      // 添加按钮
      Row() {
        Button('+ 添加账户')
          .width('100%')
          .height(50)
          .fontSize(16)
          .backgroundColor('#0A59F7')
          .onClick(() => {
            this.showAddMethodDialog = true;
          })
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .bindSheet(this.showAddDialog, this.AddAccountSheet(), {
      height: 500,
      dragBar: true,
      onDisappear: () => {
        this.showAddDialog = false;
      }
    })
    .bindSheet(this.showAddMethodDialog, this.AddMethodSheet(), {
      height: 280,
      dragBar: true,
      onDisappear: () => {
        this.showAddMethodDialog = false;
      }
    })
  }

  @Builder
  TokenItemView(item: TokenItem) {
    Column() {
      Row() {
        // 图标
        Column() {
          Text(item.account.issuer.substring(0, 1).toUpperCase())
            .fontSize(24)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        }
        .width(50)
        .height(50)
        .backgroundColor(this.getColorForIssuer(item.account.issuer))
        .borderRadius(25)
        .justifyContent(FlexAlign.Center)
        .margin({ right: 16 })

        // 账户信息和验证码
        Column() {
          // 发行者
          Text(item.account.issuer)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 账户名
          Text(item.account.accountName)
            .fontSize(14)
            .fontColor('#666666')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 验证码和倒计时
        Column() {
          Text(this.formatCode(item.code))
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#0A59F7')
            .letterSpacing(2)

          Row() {
            Text(`${item.remainingSeconds}s`)
              .fontSize(12)
              .fontColor('#999999')
              .margin({ right: 8 })

            Progress({ value: item.remainingSeconds, total: item.account.period, type: ProgressType.Ring })
              .width(20)
              .height(20)
              .color('#0A59F7')
              .style({ strokeWidth: 3 })
          }
          .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  DeleteButton(item: TokenItem) {
    Button({ type: ButtonType.Normal }) {
      Text('删除')
        .fontSize(16)
        .fontColor(Color.White)
    }
    .width(60)
    .height('100%')
    .backgroundColor(Color.Red)
    .onClick(async () => {
      await this.viewModel.deleteAccount(item.account.id);
      await this.refreshTokens();
    })
  }

  @Builder
  AddAccountSheet() {
    Column() {
      Text('添加账户')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 20 })

      // 发行者输入
      Column() {
        Text('发行者 (如: Google, GitHub)')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        TextInput({ placeholder: '输入发行者名称', text: this.newIssuer })
          .width('100%')
          .height(48)
          .onChange((value: string) => {
            this.newIssuer = value;
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ bottom: 16 })

      // 账户名输入
      Column() {
        Text('账户名 (如: user@example.com)')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        TextInput({ placeholder: '输入账户名', text: this.newAccountName })
          .width('100%')
          .height(48)
          .onChange((value: string) => {
            this.newAccountName = value;
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ bottom: 16 })

      // 密钥输入
      Column() {
        Text('密钥 (Base32 格式)')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        TextInput({ placeholder: '输入密钥', text: this.newSecret })
          .width('100%')
          .height(48)
          .onChange((value: string) => {
            this.newSecret = value;
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ bottom: 24 })

      // 按钮组
      Row() {
        Button('取消')
          .width('45%')
          .height(48)
          .backgroundColor('#F0F0F0')
          .fontColor('#333333')
          .onClick(() => {
            this.showAddDialog = false;
            this.clearInputs();
          })

        Button('添加')
          .width('45%')
          .height(48)
          .backgroundColor('#0A59F7')
          .fontColor(Color.White)
          .onClick(async () => {
            if (this.newIssuer && this.newAccountName && this.newSecret) {
              const success = await this.viewModel.addAccount(
                this.newIssuer,
                this.newAccountName,
                this.newSecret.replace(/\s/g, '')
              );
              
              if (success) {
                this.showAddDialog = false;
                this.clearInputs();
                await this.refreshTokens();
              } else {
                // 显示错误提示
                AlertDialog.show({
                  message: '添加失败，请检查密钥是否正确',
                  autoCancel: true
                });
              }
            } else {
              AlertDialog.show({
                message: '请填写所有字段',
                autoCancel: true
              });
            }
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  @Builder
  AddMethodSheet() {
    Column() {
      Text('选择添加方式')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 20, bottom: 30 })

      // 扫描二维码
      Button() {
        Row() {
          Image($r('sys.media.ohos_ic_public_scan'))
            .width(24)
            .height(24)
            .fillColor('#0A59F7')
            .margin({ right: 12 })
          
          Column() {
            Text('扫描二维码')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
            Text('扫描账户的二维码自动添加')
              .fontSize(13)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          
          Blank()
          
          Image($r('sys.media.ohos_ic_public_arrow_right'))
            .width(20)
            .height(20)
            .fillColor('#CCCCCC')
        }
        .width('100%')
        .padding(16)
      }
      .width('90%')
      .height(80)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#00000010',
        offsetX: 0,
        offsetY: 2
      })
      .onClick(() => {
        this.showAddMethodDialog = false;
        // 跳转到扫描页面
        router.pushUrl({
          url: 'pages/QRCodeScanPage'
        }).catch((error: Error) => {
          console.error('Navigate to scan page error:', error);
          // 如果跳转失败，显示手动输入对话框
          this.showAddDialog = true;
        });
      })
      .margin({ bottom: 16 })

      // 手动输入
      Button() {
        Row() {
          Image($r('sys.media.ohos_ic_public_edit'))
            .width(24)
            .height(24)
            .fillColor('#0A59F7')
            .margin({ right: 12 })
          
          Column() {
            Text('手动输入')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
            Text('手动输入账户密钥')
              .fontSize(13)
              .fontColor('#999999')
              .margin({ top: 4 })
          }
          .alignItems(HorizontalAlign.Start)
          
          Blank()
          
          Image($r('sys.media.ohos_ic_public_arrow_right'))
            .width(20)
            .height(20)
            .fillColor('#CCCCCC')
        }
        .width('100%')
        .padding(16)
      }
      .width('90%')
      .height(80)
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#00000010',
        offsetX: 0,
        offsetY: 2
      })
      .onClick(() => {
        this.showAddMethodDialog = false;
        this.showAddDialog = true;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .padding({ top: 10, bottom: 20 })
  }

  private async handleScanResult(scanResult: string) {
    console.info('Handling scan result:', scanResult);
    
    // 解析 otpauth URI
    const parsed = QRCodeScanner.parseOtpauthUri(scanResult);
    
    if (parsed) {
      // 自动添加账户
      const success = await this.viewModel.addAccount(
        parsed.issuer,
        parsed.accountName,
        parsed.secret,
        parsed.digits,
        parsed.period
      );
      
      if (success) {
        await this.refreshTokens();
        AlertDialog.show({
          message: `成功添加账户：${parsed.issuer}`,
          autoCancel: true
        });
      } else {
        AlertDialog.show({
          message: '添加账户失败，请检查二维码信息',
          autoCancel: true
        });
      }
    } else {
      // 解析失败，显示手动输入对话框
      AlertDialog.show({
        message: '无法识别二维码，请尝试手动输入',
        autoCancel: true
      });
      this.showAddDialog = true;
    }
  }

  private clearInputs() {
    this.newIssuer = '';
    this.newAccountName = '';
    this.newSecret = '';
  }

  private formatCode(code: string): string {
    // 将验证码格式化为 XXX XXX 的形式
    if (code.length === 6) {
      return `${code.substring(0, 3)} ${code.substring(3)}`;
    }
    return code;
  }

  private getColorForIssuer(issuer: string): string {
    // 根据发行者名称生成颜色
    const colors = [
      '#FF6B6B', '#4ECDC4', '#45B7D1', '#FFA07A',
      '#98D8C8', '#6C5CE7', '#A29BFE', '#FD79A8',
      '#FDCB6E', '#00B894', '#0984E3', '#E17055'
    ];
    
    let hash = 0;
    for (let i = 0; i < issuer.length; i++) {
      hash = issuer.charCodeAt(i) + ((hash << 5) - hash);
    }
    
    return colors[Math.abs(hash) % colors.length];
  }
}