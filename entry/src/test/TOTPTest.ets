/**
 * TOTP 单元测试示例
 * 用于验证 TOTP 算法的正确性
 */

import { TOTP } from '../../../main/ets/utils/TOTP';
import { Base32 } from '../../../main/ets/utils/Base32';

/**
 * 测试 TOTP 生成
 */
export async function testTOTPGeneration() {
  console.info('开始测试 TOTP 生成...');
  
  // RFC 6238 测试向量
  const testCases = [
    {
      secret: 'JBSWY3DPEHPK3PXP', // "Hello!" 的 Base32 编码
      description: '标准测试密钥',
    },
    {
      secret: 'HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ',
      description: '长密钥测试',
    }
  ];

  for (const testCase of testCases) {
    try {
      const code = await TOTP.generate(testCase.secret);
      console.info(`${testCase.description}: ${code}`);
      console.info(`密钥: ${testCase.secret}`);
      console.info(`验证码: ${code}`);
      console.info(`剩余时间: ${TOTP.getRemainingSeconds()}秒`);
      console.info('---');
    } catch (error) {
      console.error(`测试失败 - ${testCase.description}:`, error);
    }
  }
}

/**
 * 测试 Base32 编解码
 */
export function testBase32() {
  console.info('开始测试 Base32 编解码...');
  
  const testStrings = [
    'JBSWY3DPEHPK3PXP',
    'HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ',
    'MFRGGZDFMZTWQ2LK'
  ];

  for (const testString of testStrings) {
    try {
      // 解码
      const decoded = Base32.decode(testString);
      console.info(`原始: ${testString}`);
      console.info(`解码: ${Array.from(decoded).map(b => b.toString(16).padStart(2, '0')).join(' ')}`);
      
      // 重新编码
      const encoded = Base32.encode(decoded);
      console.info(`重新编码: ${encoded}`);
      
      // 验证
      const matches = testString.replace(/=+$/, '') === encoded.replace(/=+$/, '');
      console.info(`匹配: ${matches ? '✓' : '✗'}`);
      console.info('---');
    } catch (error) {
      console.error(`测试失败 - ${testString}:`, error);
    }
  }
}

/**
 * 测试时间窗口
 */
export async function testTimeWindow() {
  console.info('开始测试时间窗口...');
  
  const secret = 'JBSWY3DPEHPK3PXP';
  const period = 30;
  
  console.info(`密钥: ${secret}`);
  console.info(`周期: ${period}秒`);
  console.info('观察验证码变化（建议在接近周期结束时运行）：');
  
  for (let i = 0; i < 3; i++) {
    const code = await TOTP.generate(secret, 6, period);
    const remaining = TOTP.getRemainingSeconds(period);
    const timestamp = Math.floor(Date.now() / 1000);
    
    console.info(`[${i + 1}] 时间: ${timestamp}, 验证码: ${code}, 剩余: ${remaining}s`);
    
    // 等待 1 秒
    await new Promise(resolve => setTimeout(resolve, 1000));
  }
}

/**
 * 性能测试
 */
export async function testPerformance() {
  console.info('开始性能测试...');
  
  const secret = 'JBSWY3DPEHPK3PXP';
  const iterations = 100;
  
  const startTime = Date.now();
  
  for (let i = 0; i < iterations; i++) {
    await TOTP.generate(secret);
  }
  
  const endTime = Date.now();
  const totalTime = endTime - startTime;
  const avgTime = totalTime / iterations;
  
  console.info(`总计: ${iterations} 次生成`);
  console.info(`总时间: ${totalTime}ms`);
  console.info(`平均时间: ${avgTime.toFixed(2)}ms`);
}

/**
 * 运行所有测试
 */
export async function runAllTests() {
  console.info('========================================');
  console.info('开始运行所有 TOTP 测试');
  console.info('========================================\n');
  
  // 测试 Base32
  testBase32();
  console.info('\n');
  
  // 测试 TOTP 生成
  await testTOTPGeneration();
  console.info('\n');
  
  // 测试时间窗口
  await testTimeWindow();
  console.info('\n');
  
  // 性能测试
  await testPerformance();
  
  console.info('\n========================================');
  console.info('所有测试完成');
  console.info('========================================');
}
