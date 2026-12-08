import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { WhimsyItem } from '../model/WhimsyItem';
import { readRawFileAsString } from '../utils/RawFileUtil';

class RawWhimsyItem {
  id: number = 0;
  question: string = '';
  answer: string = '';
}

export class WhimsyRepository {
  private static readonly DATA_PATH: string = 'questions/riddle/question_answer.json';
  private static readonly PREF_NAME: string = 'siwei_ticao_whimsy';
  private static readonly READ_STATUS_KEY: string = 'whimsy_read_status';

  private cachedItems: WhimsyItem[] | null = null;

  async getWhimsyItems(context: Context): Promise<WhimsyItem[]> {
    if (this.cachedItems !== null && this.cachedItems.length > 0) {
      return this.cachedItems;
    }

    const content: string = readRawFileAsString(context, WhimsyRepository.DATA_PATH, 'WhimsyRepository');
    if (content.length === 0) {
      console.warn('[WhimsyRepository] question_answer.json 内容为空');
      return [];
    }

    let rawArray: object[];
    try {
      rawArray = JSON.parse(content) as object[];
    } catch (error) {
      console.warn(`[WhimsyRepository] question_answer.json 解析失败: ${(error as Error).message ?? '未知错误'}`);
      return [];
    }

    if (!Array.isArray(rawArray)) {
      console.warn('[WhimsyRepository] 数据根节点非数组');
      return [];
    }

    const validItems: WhimsyItem[] = [];
    for (const raw of rawArray) {
      const item: RawWhimsyItem = raw as RawWhimsyItem;
      if (!this.validateItem(item)) {
        continue;
      }

      const whimsyItem: WhimsyItem = new WhimsyItem();
      whimsyItem.id = item.id;
      whimsyItem.question = item.question;
      whimsyItem.answer = item.answer;
      validItems.push(whimsyItem);
    }

    this.cachedItems = validItems;
    return validItems;
  }

  async getReadIds(context: Context): Promise<number[]> {
    try {
      const pref: preferences.Preferences = await this.getPreferences(context);
      const rawValue: string = await pref.get(WhimsyRepository.READ_STATUS_KEY, '[]') as string;
      const parsed: number[] = JSON.parse(rawValue) as number[];
      if (!Array.isArray(parsed)) {
        console.warn('[WhimsyRepository] whimsy_read_status 值非数组格式，已重置为空数组');
        return [];
      }
      return parsed;
    } catch (error) {
      console.warn(`[WhimsyRepository] 读取已读状态失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async markRead(context: Context, id: number): Promise<void> {
    try {
      const readIds: number[] = await this.getReadIds(context);
      if (!readIds.includes(id)) {
        readIds.push(id);
        const pref: preferences.Preferences = await this.getPreferences(context);
        await pref.put(WhimsyRepository.READ_STATUS_KEY, JSON.stringify(readIds));
        await this.safeFlush(pref);
      }
    } catch (error) {
      console.error(`[WhimsyRepository] 标记已读失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async clearReadStatus(context: Context): Promise<void> {
    try {
      const pref: preferences.Preferences = await this.getPreferences(context);
      await pref.delete(WhimsyRepository.READ_STATUS_KEY);
      await this.safeFlush(pref);
      this.cachedItems = null;
    } catch (error) {
      console.warn(`[WhimsyRepository] 清空已读状态失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getGroupReadCount(context: Context, groupId: number): Promise<number> {
    const readIds: number[] = await this.getReadIds(context);
    const startId: number = (groupId - 1) * 50 + 1;
    const endId: number = groupId * 50;
    let count: number = 0;
    for (const id of readIds) {
      if (id >= startId && id <= endId) {
        count++;
      }
    }
    return count;
  }

  private async getPreferences(context: Context): Promise<preferences.Preferences> {
    try {
      return await preferences.getPreferences(context, WhimsyRepository.PREF_NAME);
    } catch (error) {
      console.warn(`[WhimsyRepository] 获取 Preferences 实例失败: ${(error as Error).message ?? '未知错误'}`);
      throw new Error(`初始化本地存储失败：${(error as Error).message ?? '未知错误'}`);
    }
  }

  private async safeFlush(pref: preferences.Preferences): Promise<void> {
    try {
      await pref.flush();
    } catch (error) {
      console.error(`[WhimsyRepository] flush 失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private validateItem(item: RawWhimsyItem): boolean {
    if (typeof item.id !== 'number' || item.id <= 0) {
      return false;
    }
    if (!item.question || typeof item.question !== 'string') {
      return false;
    }
    if (!item.answer || typeof item.answer !== 'string') {
      return false;
    }
    return true;
  }
}
