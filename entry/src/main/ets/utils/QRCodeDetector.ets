import hilog from '@ohos.hilog';
import image from '@ohos.multimedia.image';
import { ScanStrategyManager } from './ScanStrategy';

/**
 * 二维码检测服务
 * 用于处理图像数据的二维码识别
 * 使用策略模式支持多种扫描方案
 */
export class QRCodeDetector {
  private static readonly TAG = 'QRCodeDetector';
  private static readonly DOMAIN = 0xFF00;
  private static strategyManager: ScanStrategyManager | null = null;

  /**
   * 初始化策略管理器
   */
  private static getStrategyManager(): ScanStrategyManager {
    if (!QRCodeDetector.strategyManager) {
      QRCodeDetector.strategyManager = ScanStrategyManager.getInstance();
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Initialized with strategy: %{public}s', 
        QRCodeDetector.strategyManager.getCurrentStrategyName());
    }
    return QRCodeDetector.strategyManager;
  }

  /**
   * 从图像缓冲区检测二维码
   * @param imageBuffer 图像数据缓冲区
   * @returns 检测到的二维码内容，如果没有检测到则返回 null
   */
  static async detectFromBuffer(imageBuffer: ArrayBuffer): Promise<string | null> {
    try {
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 'Starting QR code detection...');

      const manager = QRCodeDetector.getStrategyManager();
      const result = await manager.scan(imageBuffer);
      
      if (result) {
        hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
          'QR code detected successfully via %{public}s', manager.getCurrentStrategyName());
        return result;
      }

      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'QR code detection completed - no code found');
      return null;
      
    } catch (error) {
      hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'QR code detection failed: %{public}s', JSON.stringify(error));
      return null;
    }
  }

  /**
   * 从像素数据检测二维码
   * @param pixelMap 像素映射数据
   * @returns 检测到的二维码内容
   */
  static async detectFromPixelMap(pixelMap: image.PixelMap): Promise<string | null> {
    try {
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 'Detecting QR code from pixel map...');

      // 获取图像信息
      const imageInfo = await pixelMap.getImageInfo();
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Image size: %{public}d x %{public}d', imageInfo.size.width, imageInfo.size.height);

      // 转换为 ArrayBuffer
      try {
        const bufferSize = imageInfo.size.width * imageInfo.size.height * 4;
        const buffer = new ArrayBuffer(bufferSize);
        await pixelMap.readPixelsToBuffer(buffer);
        return await QRCodeDetector.detectFromBuffer(buffer);
      } catch (bufferError) {
        hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
          'Buffer conversion failed: %{public}s', JSON.stringify(bufferError));
      }
      
      return null;
      
    } catch (error) {
      hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Pixel map detection failed: %{public}s', JSON.stringify(error));
      return null;
    }
  }

  /**
   * 从图像组件检测二维码
   * @param imageComponent 图像组件数据
   * @returns 检测到的二维码内容
   */
  static async detectFromImageComponent(imageComponent: image.Component): Promise<string | null> {
    try {
      // 注意：byteBuffer 在某些平台可能不可用
      // 这里仅作为备用方案
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Detecting from image component (limited support)');
      
      return null; // 暂不支持，使用其他方法
    } catch (error) {
      hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Image component detection failed: %{public}s', JSON.stringify(error));
      return null;
    }
  }

  /**
   * 检查是否支持二维码扫描
   * @returns 是否支持扫描功能
   */
  static isSupported(): boolean {
    try {
      const manager = QRCodeDetector.getStrategyManager();
      const supported = manager.isAvailable();
      
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Scan support check: %{public}s (using %{public}s)', 
        supported ? 'available' : 'unavailable',
        manager.getCurrentStrategyName());
      
      return supported;
    } catch (error) {
      return false;
    }
  }

  /**
   * 获取当前使用的扫描策略名称
   * @returns 策略名称
   */
  static getCurrentStrategy(): string {
    try {
      const manager = QRCodeDetector.getStrategyManager();
      return manager.getCurrentStrategyName();
    } catch (error) {
      return 'Unknown';
    }
  }

  /**
   * 启用测试模式（使用模拟扫描）
   * @param testUri 测试用的 URI
   */
  static enableTestMode(testUri?: string): void {
    try {
      const manager = QRCodeDetector.getStrategyManager();
      manager.useMockStrategy();
      
      if (testUri) {
        const mockStrategy = manager.getMockStrategy();
        mockStrategy?.setTestUri(testUri);
      }
      
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Test mode enabled with mock scanner');
    } catch (error) {
      hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
        'Failed to enable test mode: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 获取支持的二维码格式
   * @returns 支持的格式列表
   */
  static getSupportedFormats(): string[] {
    return [
      'QR_CODE',
      'DATA_MATRIX',
      'AZTEC',
      'PDF_417',
      'CODE_128',
      'CODE_39',
      'EAN_13',
      'EAN_8'
    ];
  }

  /**
   * 预处理图像以提高检测精度
   * @param imageBuffer 原始图像缓冲区
   * @returns 预处理后的图像缓冲区
   */
  static async preprocessImage(imageBuffer: ArrayBuffer): Promise<ArrayBuffer> {
    try {
      // TODO: 实现图像预处理逻辑
      // 可以包括：调整对比度、锐化、降噪、二值化等
      
      hilog.info(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 'Image preprocessing completed');
      return imageBuffer;
      
    } catch (error) {
      hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 'Image preprocessing failed: %{public}s', JSON.stringify(error));
      return imageBuffer;
    }
  }

  /**
   * 验证检测结果是否为有效的 TOTP URI
   * @param text 检测到的文本
   * @returns 是否为有效的 TOTP URI
   */
  static validateTotpUri(text: string): boolean {
    if (!text || typeof text !== 'string') {
      return false;
    }

    // 检查是否以 otpauth:// 开头
    if (!text.startsWith('otpauth://')) {
      return false;
    }

    try {
      // 简单的格式验证
      const url = text.substring(10); // 移除 "otpauth://"
      const typeEnd = url.indexOf('/');
      if (typeEnd === -1) return false;

      const type = url.substring(0, typeEnd);
      const rest = url.substring(typeEnd + 1);
      
      // 检查类型
      if (!['totp', 'hotp'].includes(type.toLowerCase())) {
        return false;
      }

      // 检查是否包含密钥
      const queryStart = rest.indexOf('?');
      if (queryStart === -1) return false;

      const queryString = rest.substring(queryStart + 1);
      return queryString.includes('secret=');

    } catch (error) {
      return false;
    }
  }

  /**
   * 从文本中提取可能的二维码内容
   * @param text 文本内容
   * @returns 提取的内容数组
   */
  static extractPotentialQRCodes(text: string): string[] {
    const results: string[] = [];
    
    // 提取 otpauth:// 链接
    const otpauthRegex = /otpauth:\/\/[^\s]+/g;
    const matches = text.match(otpauthRegex);
    
    if (matches) {
      results.push(...matches);
    }
    
    return results;
  }

  /**
   * 批量检测多个图像
   * @param imageBuffers 图像缓冲区数组
   * @returns 检测结果数组
   */
  static async detectBatch(imageBuffers: ArrayBuffer[]): Promise<(string | null)[]> {
    const results: (string | null)[] = [];
    
    for (const buffer of imageBuffers) {
      try {
        const result = await QRCodeDetector.detectFromBuffer(buffer);
        results.push(result);
      } catch (error) {
        hilog.error(QRCodeDetector.DOMAIN, QRCodeDetector.TAG, 
          'Batch detection failed for image: %{public}s', JSON.stringify(error));
        results.push(null);
      }
    }
    
    return results;
  }
}