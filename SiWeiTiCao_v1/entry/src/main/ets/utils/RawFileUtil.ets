import { Context } from '@kit.AbilityKit';
import { buffer } from '@kit.ArkTS';

export function readRawFileAsString(context: Context, filePath: string, tag: string = 'RawFileUtil'): string {
  try {
    const rawData: Uint8Array = context.resourceManager.getRawFileContentSync(filePath);
    return buffer.from(rawData.buffer).toString().replace(/^\uFEFF/, '');
  } catch (error) {
    console.warn(`[${tag}] 读取文件失败: ${filePath}，${(error as Error).message ?? '未知错误'}`);
    return '';
  }
}
