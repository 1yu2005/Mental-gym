import { Context } from '@kit.AbilityKit';
import { Snippet, SnippetExtendedReading } from '../model/Snippet';
import { readRawFileAsString } from '../utils/RawFileUtil';

class RawSnippet {
  id: string = '';
  category: string = '';
  content: string = '';
  source: string = '';
  thoughtPrompt: string = '';
  extendedReading: object | undefined = undefined;
}

class RawExtendedReading {
  summary: string = '';
  keyInsight: string = '';
  reflectionQuestion: string = '';
}

export class SnippetRepository {
  private static readonly SNIPPETS_PATH: string = 'snippets/snippets.json';
  private cachedSnippets: Snippet[] | null = null;

  async getSnippets(context: Context): Promise<Snippet[]> {
    if (this.cachedSnippets !== null && this.cachedSnippets.length > 0) {
      return this.cachedSnippets;
    }

    const content: string = readRawFileAsString(context, SnippetRepository.SNIPPETS_PATH, 'SnippetRepository');
    if (content.length === 0) {
      console.warn('[SnippetRepository] snippets.json 内容为空');
      return [];
    }

    let rawObject: object;
    try {
      rawObject = JSON.parse(content) as object;
    } catch (error) {
      console.warn(`[SnippetRepository] snippets.json 解析失败: ${(error as Error).message ?? '未知错误'}`);
      return [];
    }

    const rawSnippets: object[] = (rawObject as Record<string, object>)['snippets'] as object[];
    if (!Array.isArray(rawSnippets)) {
      console.warn('[SnippetRepository] snippets 根节点非数组');
      return [];
    }

    const validSnippets: Snippet[] = [];
    for (const raw of rawSnippets) {
      const item: RawSnippet = raw as RawSnippet;
      if (!this.validateSnippet(item)) {
        continue;
      }

      let extendedReading: SnippetExtendedReading = new SnippetExtendedReading();
      if (item.extendedReading && typeof item.extendedReading === 'object') {
        const er: RawExtendedReading = item.extendedReading as RawExtendedReading;
        if (typeof er.summary === 'string' && typeof er.keyInsight === 'string') {
          extendedReading = new SnippetExtendedReading(
            er.summary,
            er.keyInsight,
            typeof er.reflectionQuestion === 'string' ? er.reflectionQuestion : ''
          );
        } else {
          continue;
        }
      } else {
        continue;
      }

      validSnippets.push(new Snippet(
        item.id,
        item.category,
        item.content,
        item.source,
        item.thoughtPrompt,
        extendedReading
      ));
    }

    this.cachedSnippets = validSnippets;
    return validSnippets;
  }

  private validateSnippet(item: RawSnippet): boolean {
    if (!item.id || typeof item.id !== 'string') {
      return false;
    }
    if (!item.category || typeof item.category !== 'string') {
      return false;
    }
    if (!item.content || typeof item.content !== 'string') {
      return false;
    }
    if (!item.source || typeof item.source !== 'string') {
      return false;
    }
    if (!item.thoughtPrompt || typeof item.thoughtPrompt !== 'string') {
      return false;
    }
    return true;
  }
}
