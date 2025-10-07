/**
 * Base32 编解码工具
 */
export class Base32 {
  private static readonly ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

  /**
   * Base32 解码
   * @param encoded Base32 编码的字符串
   * @returns 解码后的字节数组
   */
  static decode(encoded: string): Uint8Array {
    // 移除空格和转换为大写
    encoded = encoded.replace(/\s/g, '').toUpperCase();
    // 移除填充字符
    encoded = encoded.replace(/=+$/, '');

    const length = encoded.length;
    const bytes: number[] = [];
    let buffer = 0;
    let bitsLeft = 0;

    for (let i = 0; i < length; i++) {
      const char = encoded.charAt(i);
      const value = Base32.ALPHABET.indexOf(char);

      if (value === -1) {
        throw new Error(`Invalid Base32 character: ${char}`);
      }

      buffer = (buffer << 5) | value;
      bitsLeft += 5;

      if (bitsLeft >= 8) {
        bytes.push((buffer >> (bitsLeft - 8)) & 0xFF);
        bitsLeft -= 8;
      }
    }

    return new Uint8Array(bytes);
  }

  /**
   * Base32 编码
   * @param data 字节数组
   * @returns Base32 编码的字符串
   */
  static encode(data: Uint8Array): string {
    let encoded = '';
    let buffer = 0;
    let bitsLeft = 0;

    for (let i = 0; i < data.length; i++) {
      buffer = (buffer << 8) | data[i];
      bitsLeft += 8;

      while (bitsLeft >= 5) {
        const index = (buffer >> (bitsLeft - 5)) & 0x1F;
        encoded += Base32.ALPHABET.charAt(index);
        bitsLeft -= 5;
      }
    }

    if (bitsLeft > 0) {
      const index = (buffer << (5 - bitsLeft)) & 0x1F;
      encoded += Base32.ALPHABET.charAt(index);
    }

    // 添加填充
    while (encoded.length % 8 !== 0) {
      encoded += '=';
    }

    return encoded;
  }
}
