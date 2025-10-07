import { Account } from '../models/Account';
import { TOTP } from '../utils/TOTP';
import { StorageManager } from '../utils/StorageManager';

/**
 * 验证码项数据
 */
export class TokenItem {
  account: Account;
  code: string;
  remainingSeconds: number;
  progress: number; // 0-1 的进度值

  constructor(account: Account, code: string, remainingSeconds: number, progress: number) {
    this.account = account;
    this.code = code;
    this.remainingSeconds = remainingSeconds;
    this.progress = progress;
  }
}

/**
 * OtpAuth URI 解析结果接口
 */
export interface OtpAuthParseResult {
  issuer: string;
  accountName: string;
  secret: string;
  digits: number;
  period: number;
}

/**
 * 验证器视图模型
 */
export class AuthenticatorViewModel {
  private accounts: Account[] = [];
  private updateCallback: (() => void) | null = null;
  private timer: number = -1;

  /**
   * 初始化
   */
  async init(context: Context): Promise<void> {
    await StorageManager.init(context);
    await this.loadAccounts();
  }

  /**
   * 设置更新回调
   */
  setUpdateCallback(callback: () => void): void {
    this.updateCallback = callback;
  }

  /**
   * 开始自动更新
   */
  startAutoUpdate(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }

    this.timer = setInterval(() => {
      if (this.updateCallback) {
        this.updateCallback();
      }
    }, 1000);
  }

  /**
   * 停止自动更新
   */
  stopAutoUpdate(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  /**
   * 加载账户
   */
  async loadAccounts(): Promise<void> {
    this.accounts = await StorageManager.loadAccounts();
  }

  /**
   * 获取所有 Token 项
   */
  async getTokenItems(): Promise<TokenItem[]> {
    const items: TokenItem[] = [];

    for (const account of this.accounts) {
      const code = await TOTP.generate(account.secret, account.digits, account.period, account.algorithm);
      const remainingSeconds = TOTP.getRemainingSeconds(account.period);
      const progress = remainingSeconds / account.period;
      
      items.push(new TokenItem(account, code, remainingSeconds, progress));
    }

    return items;
  }

  /**
   * 添加账户
   */
  async addAccount(
    issuer: string,
    accountName: string,
    secret: string,
    digits: number = 6,
    period: number = 30
  ): Promise<boolean> {
    try {
      const id = Date.now().toString() + Math.random().toString(36).substring(2, 9);
      const account = new Account(id, issuer, accountName, secret.toUpperCase(), digits, period);
      
      await StorageManager.addAccount(account);
      await this.loadAccounts();
      
      return true;
    } catch (error) {
      console.error('Add account error:', error);
      return false;
    }
  }

  /**
   * 删除账户
   */
  async deleteAccount(accountId: string): Promise<void> {
    await StorageManager.deleteAccount(accountId);
    await this.loadAccounts();
  }

  /**
   * 获取账户数量
   */
  getAccountCount(): number {
    return this.accounts.length;
  }

  /**
   * 解析 otpauth URI
   * 格式：otpauth://totp/Label?secret=SECRET&issuer=Issuer&digits=6&period=30
   */
  parseOtpauthUri(uri: string): OtpAuthParseResult | null {
    try {
      if (!uri.startsWith('otpauth://')) {
        return null;
      }

      const url = new URL(uri);
      const pathParts = url.pathname.substring(1).split('/');
      const label = decodeURIComponent(pathParts[pathParts.length - 1]);
      
      let issuer = url.searchParams.get('issuer') || '';
      let accountName = label;

      // 如果 label 包含冒号，分割为 issuer 和 accountName
      if (label.includes(':')) {
        const colonIndex = label.indexOf(':');
        issuer = label.substring(0, colonIndex);
        accountName = label.substring(colonIndex + 1);
      }

      const secret = url.searchParams.get('secret') || '';
      const digits = parseInt(url.searchParams.get('digits') || '6');
      const period = parseInt(url.searchParams.get('period') || '30');

      if (!secret) {
        return null;
      }

      const result: OtpAuthParseResult = { 
        issuer: issuer, 
        accountName: accountName, 
        secret: secret, 
        digits: digits, 
        period: period 
      };
      return result;
    } catch (error) {
      console.error('Parse otpauth URI error:', error);
      return null;
    }
  }
}

/**
 * URL 类的简单实现（如果系统不支持）
 */
class URL {
  protocol: string = '';
  hostname: string = '';
  pathname: string = '';
  searchParams: URLSearchParams;

  constructor(url: string) {
    const protocolMatch = url.match(/^([a-z]+):\/\//);
    if (protocolMatch) {
      this.protocol = protocolMatch[1];
      url = url.substring(protocolMatch[0].length);
    }

    const pathStart = url.indexOf('/');
    const queryStart = url.indexOf('?');

    if (pathStart !== -1) {
      this.hostname = url.substring(0, pathStart);
      if (queryStart !== -1) {
        this.pathname = url.substring(pathStart, queryStart);
        this.searchParams = new URLSearchParams(url.substring(queryStart + 1));
      } else {
        this.pathname = url.substring(pathStart);
        this.searchParams = new URLSearchParams('');
      }
    } else if (queryStart !== -1) {
      this.hostname = url.substring(0, queryStart);
      this.pathname = '';
      this.searchParams = new URLSearchParams(url.substring(queryStart + 1));
    } else {
      this.hostname = url;
      this.pathname = '';
      this.searchParams = new URLSearchParams('');
    }
  }
}

class URLSearchParams {
  private params: Map<string, string> = new Map();

  constructor(query: string) {
    if (query) {
      const pairs = query.split('&');
      for (const pair of pairs) {
        const parts = pair.split('=');
        const key = parts[0];
        const value = parts[1] || '';
        this.params.set(key, value);
      }
    }
  }

  get(key: string): string | null {
    return this.params.get(key) || null;
  }
}
