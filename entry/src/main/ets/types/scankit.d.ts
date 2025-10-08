/**
 * HarmonyOS ScanKit/ScanCore 类型定义
 * 
 * 注意：这些是基于 HarmonyOS API 的推测类型定义
 * 实际 API 可能有所不同，请根据实际情况调整
 */

declare module '@ohos.scanBarcode' {
    /**
     * 扫描选项
     */
    export interface ScanOptions {
        /**
         * 扫描类型列表
         */
        scanTypes?: number[];

        /**
         * 是否启用多码模式
         */
        enableMultiMode?: boolean;

        /**
         * 是否启用相册选择
         */
        enableAlbum?: boolean;

        /**
         * 其他配置项
         */
        [key: string]: any;
    }

    /**
     * 扫描结果
     */
    export interface ScanResult {
        /**
         * 原始值
         */
        originalValue: string;

        /**
         * 扫描类型
         */
        scanType?: number;

        /**
         * 其他属性
         */
        [key: string]: any;
    }

    /**
     * 从图像缓冲区解码二维码
     * @param buffer 图像数据缓冲区
     * @param options 扫描选项
     * @returns 扫描结果数组
     */
    export function decode(buffer: ArrayBuffer, options?: ScanOptions): Promise<ScanResult[]>;

    /**
     * 从 PixelMap 解码二维码
     * @param pixelMap 像素图
     * @param options 扫描选项
     * @returns 扫描结果数组
     */
    export function decodeFromPixelMap(pixelMap: any, options?: ScanOptions): Promise<ScanResult[]>;

    /**
     * 启动扫码界面
     * @param options 扫描选项
     * @returns 扫描结果
     */
    export function startScan(options?: ScanOptions): Promise<ScanResult>;
}

declare module '@ohos.scanCore' {
    /**
     * 扫描类型枚举
     */
    export enum ScanType {
        /**
         * 所有类型
         */
        ALL = 0,

        /**
         * 一维码
         */
        ONE_D_CODE = 1,

        /**
         * 二维码 (QR Code)
         */
        QR_CODE = 2,

        /**
         * Aztec 码
         */
        AZTEC_CODE = 3,

        /**
         * DataMatrix 码
         */
        DATAMATRIX_CODE = 4,

        /**
         * PDF417 码
         */
        PDF417_CODE = 5,

        /**
         * Code 128
         */
        CODE_128 = 6,

        /**
         * Code 39
         */
        CODE_39 = 7,

        /**
         * EAN-13
         */
        EAN_13 = 8,

        /**
         * EAN-8
         */
        EAN_8 = 9,

        /**
         * UPC-A
         */
        UPC_A = 10,

        /**
         * UPC-E
         */
        UPC_E = 11,

        /**
         * Codabar
         */
        CODABAR = 12,

        /**
         * ITF
         */
        ITF = 13
    }

    /**
     * 扫描结果
     */
    export interface ScanResult {
        /**
         * 文本内容
         */
        text?: string;

        /**
         * 原始值
         */
        originalValue?: string;

        /**
         * 扫描类型
         */
        scanType?: ScanType;

        /**
         * 其他属性
         */
        [key: string]: any;
    }

    /**
     * 扫描图像
     * @param image 图像数据
     * @param options 扫描选项
     * @returns 扫描结果数组
     */
    export function scanImage(image: ArrayBuffer, options?: any): Promise<ScanResult[]>;

    /**
     * 扫描 PixelMap
     * @param pixelMap 像素图
     * @param options 扫描选项
     * @returns 扫描结果数组
     */
    export function scanPixelMap(pixelMap: any, options?: any): Promise<ScanResult[]>;
}
