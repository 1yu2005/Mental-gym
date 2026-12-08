import { Context } from '@kit.AbilityKit';
import { MODULE_META_LIST } from '../constants/AppConstants';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';
import { QuestionRepository } from '../repository/QuestionRepository';
import { ProgressRepository } from '../repository/ProgressRepository';
import { QuestionRepositoryImpl } from '../repository/impl/QuestionRepositoryImpl';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

export class ProgressValidator {
  private readonly questionRepository: QuestionRepository = new QuestionRepositoryImpl();
  private readonly progressRepository: ProgressRepository = new ProgressRepositoryImpl();

  async validateAndClean(context: Context): Promise<void> {
    try {
      const levels: Level[] = [Level.LEVEL_1, Level.LEVEL_2, Level.LEVEL_3, Level.LEVEL_4];

      const allValidIds: Set<string> = new Set<string>();
      for (const moduleMeta of MODULE_META_LIST) {
        const allModuleCompletedIds: string[] =
          await this.getAllModuleCompletedIds(context, moduleMeta.type);

        if (allModuleCompletedIds.length > 0) {
          const validIds: Set<string> = new Set<string>();
          for (const level of levels) {
            const questions = await this.questionRepository.getQuestions(context, moduleMeta.type, level);
            for (const q of questions) {
              validIds.add(q.id);
              allValidIds.add(q.id);
            }
          }

          const cleanedIds: string[] = allModuleCompletedIds.filter((id: string) => validIds.has(id));

          if (cleanedIds.length < allModuleCompletedIds.length) {
            const removed: number = allModuleCompletedIds.length - cleanedIds.length;
            console.warn(`[ProgressValidator] ${moduleMeta.title} 清洗移除 ${removed} 个无效题目ID`);
            await this.progressRepository.saveCompletedQuestionIds(context, moduleMeta.type, cleanedIds);
          }
        } else {
          for (const level of levels) {
            const questions = await this.questionRepository.getQuestions(context, moduleMeta.type, level);
            for (const q of questions) {
              allValidIds.add(q.id);
            }
          }
        }
      }

      await this.cleanFavorites(context, allValidIds);
    } catch (error) {
      console.warn(`[ProgressValidator] 进度一致性检查失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private async cleanFavorites(context: Context, allValidIds: Set<string>): Promise<void> {
    try {
      const favorites: string[] = await this.progressRepository.getFavorites(context);
      if (favorites.length === 0) {
        return;
      }
      const cleaned: string[] = favorites.filter((id: string) => allValidIds.has(id));
      if (cleaned.length < favorites.length) {
        const removed: number = favorites.length - cleaned.length;
        console.warn(`[ProgressValidator] 收藏列表清洗移除 ${removed} 个无效题目ID`);
        await this.progressRepository.saveFavorites(context, cleaned);
      }
    } catch (error) {
      console.warn(`[ProgressValidator] 收藏列表清洗失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private async getAllModuleCompletedIds(context: Context, moduleType: ModuleType): Promise<string[]> {
    const levels: Level[] = [Level.LEVEL_1, Level.LEVEL_2, Level.LEVEL_3, Level.LEVEL_4];
    const allIds: string[] = [];
    for (const level of levels) {
      const ids: string[] = await this.progressRepository.getCompletedQuestionIds(context, moduleType, level);
      for (const id of ids) {
        if (!allIds.includes(id)) {
          allIds.push(id);
        }
      }
    }
    return allIds;
  }
}
