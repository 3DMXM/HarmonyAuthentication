/**
 * 扫描策略接口
 * 定义不同扫描方案的统一接口
 */
export interface IScanStrategy {
  /**
   * 从缓冲区扫描
   */
  scanFromBuffer(buffer: ArrayBuffer): Promise<string | null>;
  
  /**
   * 检查是否可用
   */
  isAvailable(): boolean;
  
  /**
   * 获取策略名称
   */
  getName(): string;
}

/**
 * 扫描结果接口
 */
interface ScanResult {
  originalValue?: string;
  text?: string;
}

/**
 * HarmonyOS ScanKit 策略
 */
export class ScanKitStrategy implements IScanStrategy {
  private scanBarcode: object | null = null;
  private scanCore: object | null = null;

  constructor() {
    // ScanKit 在真机上可用，模拟器可能不可用
    // 这里保留接口，实际使用时会自动降级到 Mock 策略
  }

  async scanFromBuffer(buffer: ArrayBuffer): Promise<string | null> {
    // TODO: 当 HarmonyOS ScanKit API 可用时，在这里实现
    // 示例代码（需要实际 API 支持）：
    // try {
    //   const options = {
    //     scanTypes: [2], // QR_CODE
    //     enableMultiMode: false
    //   };
    //   const result = await scanBarcode.decode(buffer, options);
    //   if (result && result.length > 0) {
    //     return result[0].originalValue || result[0].text;
    //   }
    // } catch (error) {
    //   console.warn('ScanBarcode failed:', error);
    // }
    
    return null;
  }

  isAvailable(): boolean {
    // 当前返回 false，因为 ScanKit API 可能不可用
    // 在真机上如果 API 可用，这里应该返回 true
    return false;
  }

  getName(): string {
    return 'HarmonyOS ScanKit';
  }
}

/**
 * 模拟扫描策略（用于测试和演示）
 */
export class MockScanStrategy implements IScanStrategy {
  private scanCount: number = 0;
  private testUri: string = 'otpauth://totp/TestApp:demo@test.com?secret=JBSWY3DPEHPK3PXP&issuer=TestApp';

  async scanFromBuffer(buffer: ArrayBuffer): Promise<string | null> {
    // 模拟扫描延迟
    await new Promise<void>(resolve => setTimeout(resolve, 500));
    
    // 每 5 次扫描成功一次（模拟识别过程）
    this.scanCount++;
    if (this.scanCount >= 5) {
      this.scanCount = 0;
      console.info('Mock scan: QR code detected');
      return this.testUri;
    }
    
    return null;
  }

  isAvailable(): boolean {
    return true;
  }

  getName(): string {
    return 'Mock Scanner (for testing)';
  }

  /**
   * 设置测试 URI
   */
  setTestUri(uri: string): void {
    this.testUri = uri;
  }
}

/**
 * 扫描策略管理器
 */
export class ScanStrategyManager {
  private static instance: ScanStrategyManager;
  private strategies: IScanStrategy[] = [];
  private currentStrategy: IScanStrategy | null = null;

  private constructor() {
    // 初始化所有策略
    this.strategies.push(new ScanKitStrategy());
    this.strategies.push(new MockScanStrategy());
    
    // 选择第一个可用的策略
    this.selectStrategy();
  }

  static getInstance(): ScanStrategyManager {
    if (!ScanStrategyManager.instance) {
      ScanStrategyManager.instance = new ScanStrategyManager();
    }
    return ScanStrategyManager.instance;
  }

  /**
   * 选择可用的策略
   */
  private selectStrategy(): void {
    for (const strategy of this.strategies) {
      if (strategy.isAvailable()) {
        this.currentStrategy = strategy;
        console.info(`Selected scan strategy: ${strategy.getName()}`);
        return;
      }
    }
    console.warn('No available scan strategy found');
  }

  /**
   * 执行扫描
   */
  async scan(buffer: ArrayBuffer): Promise<string | null> {
    if (!this.currentStrategy) {
      console.error('No scan strategy available');
      return null;
    }

    try {
      return await this.currentStrategy.scanFromBuffer(buffer);
    } catch (error) {
      console.error('Scan failed:', error);
      return null;
    }
  }

  /**
   * 获取当前策略名称
   */
  getCurrentStrategyName(): string {
    return this.currentStrategy?.getName() || 'None';
  }

  /**
   * 检查是否可用
   */
  isAvailable(): boolean {
    return this.currentStrategy !== null && this.currentStrategy.isAvailable();
  }

  /**
   * 强制使用模拟策略（用于测试）
   */
  useMockStrategy(): void {
    const mockStrategy = this.strategies.find(s => s instanceof MockScanStrategy);
    if (mockStrategy) {
      this.currentStrategy = mockStrategy;
      console.info('Switched to Mock strategy for testing');
    }
  }

  /**
   * 获取模拟策略实例
   */
  getMockStrategy(): MockScanStrategy | null {
    const strategy = this.strategies.find(s => s instanceof MockScanStrategy);
    return strategy as MockScanStrategy || null;
  }
}
