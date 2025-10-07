/**
 * 应用配置常量
 */
export class AppConfig {
  // TOTP 配置
  static readonly DEFAULT_DIGITS = 6; // 验证码位数
  static readonly DEFAULT_PERIOD = 30; // 时间周期（秒）
  static readonly DEFAULT_ALGORITHM = 'SHA1'; // 默认算法
  static readonly MIN_DIGITS = 6; // 最小位数
  static readonly MAX_DIGITS = 8; // 最大位数
  static readonly MIN_PERIOD = 15; // 最小周期
  static readonly MAX_PERIOD = 60; // 最大周期

  // UI 配置
  static readonly UPDATE_INTERVAL = 1000; // UI 刷新间隔（毫秒）
  static readonly ANIMATION_DURATION = 300; // 动画时长（毫秒）
  
  // 颜色主题
  static readonly PRIMARY_COLOR = '#0A59F7';
  static readonly BACKGROUND_COLOR = '#F5F5F5';
  static readonly CARD_COLOR = '#FFFFFF';
  static readonly TEXT_PRIMARY = '#333333';
  static readonly TEXT_SECONDARY = '#666666';
  static readonly TEXT_HINT = '#999999';
  
  // 账户图标颜色
  static readonly ISSUER_COLORS = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#FFA07A',
    '#98D8C8', '#6C5CE7', '#A29BFE', '#FD79A8',
    '#FDCB6E', '#00B894', '#0984E3', '#E17055'
  ];

  // 存储配置
  static readonly STORAGE_NAME = 'authenticator_data';
  static readonly KEY_ACCOUNTS = 'accounts';
  
  // 验证规则
  static readonly SECRET_MIN_LENGTH = 16; // 密钥最小长度
  static readonly SECRET_PATTERN = /^[A-Z2-7]+=*$/; // Base32 格式验证
  
  // 支持的算法
  static readonly SUPPORTED_ALGORITHMS = ['SHA1', 'SHA256', 'SHA512'];
  
  // 支持的类型
  static readonly SUPPORTED_TYPES = ['totp', 'hotp'];
}

/**
 * 错误消息
 */
export class ErrorMessages {
  static readonly INVALID_SECRET = '密钥格式不正确，请使用 Base32 格式';
  static readonly SECRET_TOO_SHORT = '密钥长度不足';
  static readonly MISSING_FIELDS = '请填写所有必填字段';
  static readonly ADD_FAILED = '添加账户失败，请重试';
  static readonly DELETE_FAILED = '删除账户失败，请重试';
  static readonly LOAD_FAILED = '加载账户失败，请重试';
  static readonly INVALID_URI = '无效的 otpauth URI';
  static readonly STORAGE_NOT_INITIALIZED = '存储未初始化';
}

/**
 * 成功消息
 */
export class SuccessMessages {
  static readonly ACCOUNT_ADDED = '账户添加成功';
  static readonly ACCOUNT_DELETED = '账户已删除';
  static readonly ACCOUNT_UPDATED = '账户已更新';
}

/**
 * 常见发行者配置
 */
export class IssuerConfig {
  static readonly KNOWN_ISSUERS = [
    { name: 'Google', color: '#4285F4' },
    { name: 'GitHub', color: '#24292E' },
    { name: 'Microsoft', color: '#00A4EF' },
    { name: 'Facebook', color: '#1877F2' },
    { name: 'Twitter', color: '#1DA1F2' },
    { name: 'Amazon', color: '#FF9900' },
    { name: 'Discord', color: '#5865F2' },
    { name: 'Dropbox', color: '#0061FF' },
    { name: 'LinkedIn', color: '#0A66C2' },
    { name: 'Apple', color: '#000000' },
  ];

  /**
   * 获取发行者颜色
   */
  static getIssuerColor(issuer: string): string {
    const known = this.KNOWN_ISSUERS.find(
      i => i.name.toLowerCase() === issuer.toLowerCase()
    );
    return known?.color || '';
  }
}
