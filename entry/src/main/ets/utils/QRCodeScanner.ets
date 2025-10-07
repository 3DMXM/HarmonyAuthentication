/**
 * 二维码扫描工具类
 * 简化版实现，用于演示
 */

/**
 * OtpAuth 解析结果接口
 */
export interface OtpAuthResult {
  issuer: string;
  accountName: string;
  secret: string;
  digits: number;
  period: number;
  algorithm: string;
}

export class QRCodeScanner {
  /**
   * 解析 otpauth URI
   * 格式：otpauth://totp/Label?secret=SECRET&issuer=Issuer&digits=6&period=30
   */
  static parseOtpauthUri(uri: string): OtpAuthResult | null {
    try {
      if (!uri || !uri.startsWith('otpauth://')) {
        return null;
      }

      // 解析 URL
      const url = uri.substring(10); // 移除 "otpauth://"
      const typeEnd = url.indexOf('/');
      if (typeEnd === -1) return null;

      const type = url.substring(0, typeEnd);
      const rest = url.substring(typeEnd + 1);
      
      const queryStart = rest.indexOf('?');
      if (queryStart === -1) return null;

      const label = decodeURIComponent(rest.substring(0, queryStart));
      const queryString = rest.substring(queryStart + 1);

      // 解析参数
      const params = new Map<string, string>();
      const pairs = queryString.split('&');
      for (const pair of pairs) {
        const parts = pair.split('=');
        const key = parts[0];
        const value = parts[1];
        if (key && value) {
          params.set(key, decodeURIComponent(value));
        }
      }

      // 提取信息
      let issuer = params.get('issuer') || '';
      let accountName = label;

      // 如果 label 包含冒号，分割为 issuer 和 accountName
      if (label.includes(':')) {
        const colonIndex = label.indexOf(':');
        issuer = label.substring(0, colonIndex);
        accountName = label.substring(colonIndex + 1);
      }

      const secret = params.get('secret') || '';
      if (!secret) {
        return null;
      }

      const digits = parseInt(params.get('digits') || '6');
      const period = parseInt(params.get('period') || '30');
      const algorithm = params.get('algorithm') || 'SHA1';

      const result: OtpAuthResult = {
        issuer: issuer,
        accountName: accountName,
        secret: secret,
        digits: digits,
        period: period,
        algorithm: algorithm
      };
      return result;
    } catch (error) {
      console.error('Parse otpauth URI error:', error);
      return null;
    }
  }

  /**
   * 验证 otpauth URI 格式
   */
  static isValidOtpauthUri(uri: string): boolean {
    if (!uri || !uri.startsWith('otpauth://')) {
      return false;
    }

    const parsed = QRCodeScanner.parseOtpauthUri(uri);
    return parsed !== null && parsed.secret.length >= 16;
  }

  /**
   * 生成示例 otpauth URI（用于测试）
   */
  static generateExampleUri(
    issuer: string,
    accountName: string,
    secret: string
  ): string {
    const label = `${issuer}:${accountName}`;
    return `otpauth://totp/${encodeURIComponent(label)}?secret=${secret}&issuer=${encodeURIComponent(issuer)}`;
  }

  /**
   * 从文本中提取 otpauth URI
   */
  static extractOtpauthUri(text: string): string | null {
    const match = text.match(/otpauth:\/\/[^\s]+/);
    return match ? match[0] : null;
  }
}
