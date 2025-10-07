/**
 * 账户数据模型
 */
export class Account {
  id: string; // 唯一标识
  issuer: string; // 发行者（如：Google, GitHub）
  accountName: string; // 账户名称（如：user@example.com）
  secret: string; // Base32 编码的密钥
  digits: number; // 验证码位数，默认6位
  period: number; // 刷新周期（秒），默认30秒
  algorithm: string; // 算法，默认SHA1
  type: string; // 类型：totp 或 hotp

  constructor(
    id: string,
    issuer: string,
    accountName: string,
    secret: string,
    digits: number = 6,
    period: number = 30,
    algorithm: string = 'SHA1',
    type: string = 'totp'
  ) {
    this.id = id;
    this.issuer = issuer;
    this.accountName = accountName;
    this.secret = secret;
    this.digits = digits;
    this.period = period;
    this.algorithm = algorithm;
    this.type = type;
  }
}
