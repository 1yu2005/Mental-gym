import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { AppConstants, MODULE_META_LIST } from '../../constants/AppConstants';
import { ModuleType } from '../../model/ModuleType';
import { AppStats, ModuleProgress } from '../../model/UserProgress';
import { Level } from '../../model/enums/Level';
import { RecentActivityRecord } from '../../model/RecentActivityRecord';
import { ACHIEVEMENT_LIST } from '../../model/Achievement';
import { ProgressRepository, TodayStats } from '../ProgressRepository';
import { ReactionStats, ReactionRecord } from '../../model/ColorReactionTypes';
import { VisualMemoryStats, VisualMemoryRecord } from '../../model/VisualMemoryTypes';
import { ReverseInstructionStats, ReverseInstructionSnapshot, ReverseInstructionRecord,
  ReverseRecordStatus, ReverseInstructionLevel } from '../../model/ReverseInstructionTypes';
import { QuickArithmeticStats, ArithmeticRecord } from '../../model/QuickArithmeticTypes';
import { WhimsyRepository } from '../WhimsyRepository';

export class ProgressRepositoryImpl implements ProgressRepository {
  private static readonly PREFERENCE_NAME: string = 'siwei_ticao_progress';
  private static readonly TRAINING_SECONDS_KEY: string = 'training_total_seconds';
  private static readonly ACTIVITY_RECORDS_KEY: string = 'recent_activity_records';
  private static readonly UNLOCKED_ACHIEVEMENTS_KEY: string = 'unlocked_achievements';
  private static readonly TODAY_DATE_KEY: string = 'today_date';
  private static readonly TODAY_TOTAL_COUNT_KEY: string = 'today_total_count';
  private static readonly TODAY_CORRECT_COUNT_KEY: string = 'today_correct_count';
  private static readonly FAVORITES_KEY: string = 'favorites';
  private static readonly READ_SNIPPET_IDS_KEY: string = 'read_snippet_ids';
  private static readonly GUIDE_DISMISSED_KEY: string = 'guide_dismissed';
  private static readonly REACTION_STATS_KEY: string = 'reaction_stats';
  private static readonly VISUAL_MEMORY_STATS_KEY: string = 'visual_memory_stats';
  private static readonly REVERSE_STATS_KEY: string = 'reverse_instruction_stats';
  private static readonly REVERSE_SNAPSHOT_KEY: string = 'reverse_instruction_snapshot';
  private static readonly QUICK_ARITHMETIC_STATS_KEY: string = 'quick_arithmetic_stats';
  private static readonly TODAY_TRAINING_SECONDS_KEY: string = 'training_today_seconds';
  private static readonly TODAY_TRAINING_DATE_KEY: string = 'training_today_date';

  async getModuleProgress(context: Context, moduleType: ModuleType): Promise<ModuleProgress> {
    const completedIds: string[] = await this.getModuleCompletedQuestionIds(context, moduleType);
    const completedCount: number = completedIds.length;

    return new ModuleProgress(
      moduleType,
      completedCount
    );
  }

  async getAllModuleProgress(context: Context): Promise<ModuleProgress[]> {
    const tasks: Promise<ModuleProgress>[] = MODULE_META_LIST.map((item) => {
      return this.getModuleProgress(context, item.type);
    });

    return Promise.all(tasks);
  }

  async getCompletedQuestionIds(context: Context, moduleType: ModuleType, level: Level): Promise<string[]> {
    const moduleCompletedIds: string[] = await this.getModuleCompletedQuestionIds(context, moduleType);
    const levelPrefix: string = this.getLevelIdPrefix(moduleType, level);
    return moduleCompletedIds.filter((item: string) => item.startsWith(levelPrefix));
  }

  async markQuestionCompleted(context: Context, moduleType: ModuleType, level: Level, questionId: string): Promise<void> {
    const moduleCompletedIds: string[] = await this.getCompletedQuestionIds(context, moduleType, level);
    if (moduleCompletedIds.includes(questionId)) {
      return;
    }

    const allCompletedIds: string[] = await this.getModuleCompletedQuestionIds(context, moduleType);
    allCompletedIds.push(questionId);
    await this.saveModuleCompletedQuestionIds(context, moduleType, allCompletedIds);
  }

  async getAppStats(context: Context): Promise<AppStats> {
    const progressList: ModuleProgress[] = await this.getAllModuleProgress(context);
    const totalCompleted: number = progressList.reduce((sum: number, item: ModuleProgress) => sum + item.completedCount, 0);
    const totalSeconds: number = await this.getTrainingSeconds(context);

    return new AppStats(totalCompleted, AppConstants.TOTAL_QUESTIONS, Math.floor(totalSeconds / 60));
  }

  async addTrainingSeconds(context: Context, seconds: number): Promise<void> {
    if (seconds <= 0) {
      return;
    }

    try {
      const pref = await this.getPreferences(context);
      const currentRaw: number = await pref.get(ProgressRepositoryImpl.TRAINING_SECONDS_KEY, 0) as number;
      const currentSeconds: number = typeof currentRaw === 'number' && !isNaN(currentRaw) && currentRaw >= 0
        ? currentRaw : 0;
      await pref.put(ProgressRepositoryImpl.TRAINING_SECONDS_KEY, currentSeconds + seconds);

      const todayDate: string = this.getCurrentDateString();
      const storedTrainingDate: string = await pref.get(ProgressRepositoryImpl.TODAY_TRAINING_DATE_KEY, '') as string;
      if (storedTrainingDate === todayDate) {
        const todayRaw: number = await pref.get(ProgressRepositoryImpl.TODAY_TRAINING_SECONDS_KEY, 0) as number;
        const todaySeconds: number = typeof todayRaw === 'number' && !isNaN(todayRaw) && todayRaw >= 0
          ? todayRaw : 0;
        await pref.put(ProgressRepositoryImpl.TODAY_TRAINING_SECONDS_KEY, todaySeconds + seconds);
      } else {
        await pref.put(ProgressRepositoryImpl.TODAY_TRAINING_DATE_KEY, todayDate);
        await pref.put(ProgressRepositoryImpl.TODAY_TRAINING_SECONDS_KEY, seconds);
      }

      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存训练时长失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private async getModuleCompletedQuestionIds(context: Context, moduleType: ModuleType): Promise<string[]> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue = await pref.get(this.getModuleStorageKey(moduleType), '[]') as string;
      const parsed: string[] = JSON.parse(rawValue) as string[];
      if (!Array.isArray(parsed)) {
        console.warn(`[ProgressRepository] completed_ids_${moduleType} 值非数组格式，已重置为空数组`);
        return [];
      }
      return parsed;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 completed_ids_${moduleType} 失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async saveCompletedQuestionIds(context: Context, moduleType: ModuleType, completedIds: string[]): Promise<void> {
    await this.saveModuleCompletedQuestionIds(context, moduleType, completedIds);
  }

  private async saveModuleCompletedQuestionIds(context: Context, moduleType: ModuleType, completedIds: string[]): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(this.getModuleStorageKey(moduleType), JSON.stringify(completedIds));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存模块进度失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getTrainingSeconds(context: Context): Promise<number> {
    try {
      const pref = await this.getPreferences(context);
      const value = await pref.get(ProgressRepositoryImpl.TRAINING_SECONDS_KEY, 0) as number;
      if (typeof value !== 'number' || isNaN(value) || value < 0) {
        console.warn(`[ProgressRepository] training_total_seconds 值异常: ${value}，已返回0`);
        return 0;
      }
      return value;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 training_total_seconds 失败: ${(error as Error).message ?? '未知错误'}，已返回0`);
      return 0;
    }
  }

  async getTodayTrainingSeconds(context: Context): Promise<number> {
    try {
      const pref = await this.getPreferences(context);
      const todayDate: string = this.getCurrentDateString();
      const storedTrainingDate: string = await pref.get(ProgressRepositoryImpl.TODAY_TRAINING_DATE_KEY, '') as string;
      if (storedTrainingDate !== todayDate) {
        return 0;
      }
      const value: number = await pref.get(ProgressRepositoryImpl.TODAY_TRAINING_SECONDS_KEY, 0) as number;
      if (typeof value !== 'number' || isNaN(value) || value < 0) {
        return 0;
      }
      return value;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取今日训练时长失败: ${(error as Error).message ?? '未知错误'}，已返回0`);
      return 0;
    }
  }

  async resetAllProgress(context: Context): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.clear();
      await this.safeFlush(pref);
      await new WhimsyRepository().clearReadStatus(context);
    } catch (error) {
      console.error(`[ProgressRepository] 清空训练数据失败: ${(error as Error).message ?? '未知错误'}`);
      throw new Error(`清空训练数据失败：${(error as Error).message ?? '未知错误'}`);
    }
  }

  async saveActivityRecord(context: Context, record: RecentActivityRecord): Promise<void> {
    try {
      const records: RecentActivityRecord[] = await this.getActivityRecords(context);
      records.unshift(record);
      if (records.length > RecentActivityRecord.MAX_RECORDS) {
        records.splice(RecentActivityRecord.MAX_RECORDS);
      }
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.ACTIVITY_RECORDS_KEY, JSON.stringify(records));
      await this.safeFlush(pref);
    } catch (error) {
      console.warn(`[ProgressRepository] 保存训练记录失败: ${(error as Error).message ?? '未知错误'}`);
    }

    try {
      const pref = await this.getPreferences(context);
      const todayDate: string = this.getCurrentDateString();
      const storedDate: string = await pref.get(ProgressRepositoryImpl.TODAY_DATE_KEY, '') as string;
      let totalCount: number = 0;
      let correctCount: number = 0;
      if (storedDate === todayDate) {
        totalCount = await pref.get(ProgressRepositoryImpl.TODAY_TOTAL_COUNT_KEY, 0) as number;
        correctCount = await pref.get(ProgressRepositoryImpl.TODAY_CORRECT_COUNT_KEY, 0) as number;
      }
      totalCount++;
      if (record.isCorrect) {
        correctCount++;
      }
      await pref.put(ProgressRepositoryImpl.TODAY_DATE_KEY, todayDate);
      await pref.put(ProgressRepositoryImpl.TODAY_TOTAL_COUNT_KEY, totalCount);
      await pref.put(ProgressRepositoryImpl.TODAY_CORRECT_COUNT_KEY, correctCount);
      await this.safeFlush(pref);
    } catch (error) {
      console.warn(`[ProgressRepository] 更新今日统计失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getActivityRecords(context: Context): Promise<RecentActivityRecord[]> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.ACTIVITY_RECORDS_KEY, '[]') as string;
      const parsed: RecentActivityRecord[] = JSON.parse(rawValue) as RecentActivityRecord[];
      if (!Array.isArray(parsed)) {
        console.warn(`[ProgressRepository] ${ProgressRepositoryImpl.ACTIVITY_RECORDS_KEY} 值非数组格式，已重置为空数组`);
        return [];
      }
      const records: RecentActivityRecord[] = [];
      for (const item of parsed) {
        const r: RecentActivityRecord = new RecentActivityRecord();
        r.moduleType = item.moduleType ?? ModuleType.NUMBER;
        r.level = item.level ?? 1;
        r.questionId = item.questionId ?? '';
        r.isCorrect = !!item.isCorrect;
        r.timestamp = item.timestamp ?? 0;
        records.push(r);
      }
      records.sort((a: RecentActivityRecord, b: RecentActivityRecord) => b.timestamp - a.timestamp);
      return records;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.ACTIVITY_RECORDS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async getUnlockedAchievementIds(context: Context): Promise<string[]> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.UNLOCKED_ACHIEVEMENTS_KEY, '[]') as string;
      const parsed: string[] = JSON.parse(rawValue) as string[];
      if (!Array.isArray(parsed)) {
        console.warn(`[ProgressRepository] ${ProgressRepositoryImpl.UNLOCKED_ACHIEVEMENTS_KEY} 值非数组格式，已重置为空数组`);
        return [];
      }
      return parsed;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.UNLOCKED_ACHIEVEMENTS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async checkAndUpdateAchievements(context: Context): Promise<void> {
    try {
      const unlockedIds: string[] = await this.getUnlockedAchievementIds(context);

      const numberCompleted: number = (await this.getModuleCompletedQuestionIds(context, ModuleType.NUMBER)).length;
      const poemCompleted: number = (await this.getModuleCompletedQuestionIds(context, ModuleType.POEM)).length;
      const logicCompleted: number = (await this.getModuleCompletedQuestionIds(context, ModuleType.LOGIC)).length;
      const riddleCompleted: number = (await this.getModuleCompletedQuestionIds(context, ModuleType.RIDDLE)).length;
      const trainingSeconds: number = await this.getTrainingSeconds(context);
      const trainingMinutes: number = Math.floor(trainingSeconds / 60);

      const shouldUnlockMap: Record<string, boolean> = {};
      for (const achievement of ACHIEVEMENT_LIST) {
        let shouldUnlock: boolean = false;
        switch (achievement.id) {
          case 'apprentice':
            shouldUnlock = trainingMinutes >= 10;
            break;
          case 'hardened':
            shouldUnlock = trainingMinutes >= 60;
            break;
          case 'detective':
            shouldUnlock = numberCompleted >= AppConstants.TOTAL_QUESTIONS_PER_MODULE;
            break;
          case 'poet':
            shouldUnlock = poemCompleted >= AppConstants.TOTAL_QUESTIONS_PER_MODULE;
            break;
          case 'logician':
            shouldUnlock = logicCompleted >= AppConstants.TOTAL_QUESTIONS_PER_MODULE;
            break;
          case 'riddler':
            shouldUnlock = riddleCompleted >= AppConstants.TOTAL_QUESTIONS_PER_MODULE;
            break;
          case 'champion':
            shouldUnlock = trainingMinutes >= 300;
            break;
          case 'persistent':
            shouldUnlock = trainingMinutes >= 600;
            break;
          default:
            break;
        }
        shouldUnlockMap[achievement.id] = shouldUnlock;
      }

      const validatedIds: string[] = [];
      let changed: boolean = false;
      for (const id of unlockedIds) {
        if (shouldUnlockMap[id] === true) {
          validatedIds.push(id);
        } else {
          changed = true;
        }
      }
      for (const achievement of ACHIEVEMENT_LIST) {
        if (shouldUnlockMap[achievement.id] && !validatedIds.includes(achievement.id)) {
          validatedIds.push(achievement.id);
          changed = true;
        }
      }

      if (changed) {
        const pref = await this.getPreferences(context);
        await pref.put(ProgressRepositoryImpl.UNLOCKED_ACHIEVEMENTS_KEY, JSON.stringify(validatedIds));
        await this.safeFlush(pref);
      }
    } catch (error) {
      console.warn(`[ProgressRepository] 成就检查更新失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getTodayStats(context: Context): Promise<TodayStats> {
    try {
      const pref = await this.getPreferences(context);
      const todayDate: string = this.getCurrentDateString();
      const storedDate: string = await pref.get(ProgressRepositoryImpl.TODAY_DATE_KEY, '') as string;
      if (storedDate !== todayDate) {
        return new TodayStats(0, 0);
      }
      const totalCount: number = await pref.get(ProgressRepositoryImpl.TODAY_TOTAL_COUNT_KEY, 0) as number;
      const correctCount: number = await pref.get(ProgressRepositoryImpl.TODAY_CORRECT_COUNT_KEY, 0) as number;
      return new TodayStats(
        typeof totalCount === 'number' && totalCount > 0 ? totalCount : 0,
        typeof correctCount === 'number' && correctCount > 0 ? correctCount : 0
      );
    } catch (error) {
      console.warn(`[ProgressRepository] 读取今日统计失败: ${(error as Error).message ?? '未知错误'}`);
      return new TodayStats(0, 0);
    }
  }

  async getFavorites(context: Context): Promise<string[]> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.FAVORITES_KEY, '[]') as string;
      const parsed: string[] = JSON.parse(rawValue) as string[];
      if (!Array.isArray(parsed)) {
        console.warn(`[ProgressRepository] ${ProgressRepositoryImpl.FAVORITES_KEY} 值非数组格式，已重置为空数组`);
        return [];
      }
      return parsed;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.FAVORITES_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async addFavorite(context: Context, questionId: string): Promise<void> {
    try {
      const favorites: string[] = await this.getFavorites(context);
      if (!favorites.includes(questionId)) {
        favorites.push(questionId);
        const pref = await this.getPreferences(context);
        await pref.put(ProgressRepositoryImpl.FAVORITES_KEY, JSON.stringify(favorites));
        await this.safeFlush(pref);
      }
    } catch (error) {
      console.error(`[ProgressRepository] 添加收藏失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async removeFavorite(context: Context, questionId: string): Promise<void> {
    try {
      const favorites: string[] = await this.getFavorites(context);
      const index: number = favorites.indexOf(questionId);
      if (index >= 0) {
        favorites.splice(index, 1);
        const pref = await this.getPreferences(context);
        await pref.put(ProgressRepositoryImpl.FAVORITES_KEY, JSON.stringify(favorites));
        await this.safeFlush(pref);
      }
    } catch (error) {
      console.error(`[ProgressRepository] 取消收藏失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async isFavorite(context: Context, questionId: string): Promise<boolean> {
    const favorites: string[] = await this.getFavorites(context);
    return favorites.includes(questionId);
  }

  async saveFavorites(context: Context, favoriteIds: string[]): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.FAVORITES_KEY, JSON.stringify(favoriteIds));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存收藏列表失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getReadSnippetIds(context: Context): Promise<string[]> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.READ_SNIPPET_IDS_KEY, '[]') as string;
      const parsed: string[] = JSON.parse(rawValue) as string[];
      if (!Array.isArray(parsed)) {
        console.warn(`[ProgressRepository] ${ProgressRepositoryImpl.READ_SNIPPET_IDS_KEY} 值非数组格式，已重置为空数组`);
        return [];
      }
      return parsed;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.READ_SNIPPET_IDS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回空数组`);
      return [];
    }
  }

  async markSnippetRead(context: Context, snippetId: string): Promise<void> {
    try {
      const readIds: string[] = await this.getReadSnippetIds(context);
      if (!readIds.includes(snippetId)) {
        readIds.push(snippetId);
        const pref = await this.getPreferences(context);
        await pref.put(ProgressRepositoryImpl.READ_SNIPPET_IDS_KEY, JSON.stringify(readIds));
        await this.safeFlush(pref);
      }
    } catch (error) {
      console.error(`[ProgressRepository] 标记金句已读失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async isGuideDismissed(context: Context): Promise<boolean> {
    try {
      const pref = await this.getPreferences(context);
      const value = await pref.get(ProgressRepositoryImpl.GUIDE_DISMISSED_KEY, false) as boolean;
      return value === true;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.GUIDE_DISMISSED_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回false`);
      return false;
    }
  }

  async setGuideDismissed(context: Context, dismissed: boolean): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.GUIDE_DISMISSED_KEY, dismissed);
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存指南关闭状态失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async saveReactionStats(context: Context, stats: ReactionStats): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.REACTION_STATS_KEY, JSON.stringify(stats));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存色彩反应统计失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getReactionStats(context: Context): Promise<ReactionStats> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.REACTION_STATS_KEY, '') as string;
      if (!rawValue || rawValue.length === 0) {
        return new ReactionStats(0, 0, []);
      }
      const parsed: ReactionStats = JSON.parse(rawValue) as ReactionStats;
      const highScore: number = typeof parsed.highScore === 'number' && parsed.highScore > 0 ? parsed.highScore : 0;
      const totalPlays: number = typeof parsed.totalPlays === 'number' && parsed.totalPlays > 0 ? parsed.totalPlays : 0;
      let recentRecords: ReactionRecord[] = [];
      if (Array.isArray(parsed.recentRecords)) {
        for (const item of parsed.recentRecords) {
          const r: ReactionRecord | null = this.parseReactionRecord(item);
          if (r !== null) {
            recentRecords.push(r);
          }
        }
        if (recentRecords.length > 5) {
          recentRecords.length = 5;
        }
      }
      return new ReactionStats(highScore, totalPlays, recentRecords);
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.REACTION_STATS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回默认值`);
      return new ReactionStats(0, 0, []);
    }
  }

  async saveVisualMemoryStats(context: Context, stats: VisualMemoryStats): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.VISUAL_MEMORY_STATS_KEY, JSON.stringify(stats));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存视觉记忆统计失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getVisualMemoryStats(context: Context): Promise<VisualMemoryStats> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.VISUAL_MEMORY_STATS_KEY, '') as string;
      if (!rawValue || rawValue.length === 0) {
        return new VisualMemoryStats(0, 0, 0, []);
      }
      const parsed: VisualMemoryStats = JSON.parse(rawValue) as VisualMemoryStats;
      const highScore: number = typeof parsed.highScore === 'number' && parsed.highScore > 0 ? parsed.highScore : 0;
      const bestRound: number = typeof parsed.bestRound === 'number' && parsed.bestRound > 0 ? parsed.bestRound : 0;
      const totalPlays: number = typeof parsed.totalPlays === 'number' && parsed.totalPlays > 0 ? parsed.totalPlays : 0;
      let recentRecords: VisualMemoryRecord[] = [];
      if (Array.isArray(parsed.recentRecords)) {
        for (const item of parsed.recentRecords) {
          const r: VisualMemoryRecord | null = this.parseVisualMemoryRecord(item);
          if (r !== null) {
            recentRecords.push(r);
          }
        }
        if (recentRecords.length > 5) {
          recentRecords.length = 5;
        }
      }
      return new VisualMemoryStats(highScore, bestRound, totalPlays, recentRecords);
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.VISUAL_MEMORY_STATS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回默认值`);
      return new VisualMemoryStats(0, 0, 0, []);
    }
  }

  async saveReverseInstructionStats(context: Context, stats: ReverseInstructionStats): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.REVERSE_STATS_KEY, JSON.stringify(stats));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存指令反着来统计失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getReverseInstructionStats(context: Context): Promise<ReverseInstructionStats> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.REVERSE_STATS_KEY, '') as string;
      if (!rawValue || rawValue.length === 0) {
        return new ReverseInstructionStats();
      }
      const parsed: ReverseInstructionStats = JSON.parse(rawValue) as ReverseInstructionStats;
      const stats: ReverseInstructionStats = new ReverseInstructionStats();
      stats.totalPlays = typeof parsed.totalPlays === 'number' && parsed.totalPlays > 0 ? parsed.totalPlays : 0;
      stats.minErrors = typeof parsed.minErrors === 'number' && parsed.minErrors >= 0 ? parsed.minErrors : -1;
      stats.bestScore = typeof parsed.bestScore === 'number' && parsed.bestScore > 0 ? parsed.bestScore : 0;
      if (Array.isArray(parsed.records)) {
        const records: ReverseInstructionRecord[] = [];
        for (const item of parsed.records) {
          const r: ReverseInstructionRecord | null = this.parseReverseRecord(item);
          if (r !== null) {
            records.push(r);
          }
        }
        if (records.length > 10) {
          records.splice(10);
        }
        stats.records = records;
      }
      return stats;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.REVERSE_STATS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回默认值`);
      return new ReverseInstructionStats();
    }
  }

  async saveReverseInstructionSnapshot(context: Context, snapshot: ReverseInstructionSnapshot | null): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      if (snapshot === null) {
        await pref.delete(ProgressRepositoryImpl.REVERSE_SNAPSHOT_KEY);
      } else {
        await pref.put(ProgressRepositoryImpl.REVERSE_SNAPSHOT_KEY, JSON.stringify(snapshot));
      }
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存指令反着来快照失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getReverseInstructionSnapshot(context: Context): Promise<ReverseInstructionSnapshot | null> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.REVERSE_SNAPSHOT_KEY, '') as string;
      if (!rawValue || rawValue.length === 0) {
        return null;
      }
      const parsed: ReverseInstructionSnapshot = JSON.parse(rawValue) as ReverseInstructionSnapshot;
      const snap: ReverseInstructionSnapshot = new ReverseInstructionSnapshot();
      snap.recordId = typeof parsed.recordId === 'number' ? parsed.recordId : 0;
      snap.level = this.parseReverseLevel(parsed.level);
      snap.remainMs = typeof parsed.remainMs === 'number' && parsed.remainMs >= 0 ? parsed.remainMs : 0;
      snap.score = typeof parsed.score === 'number' && parsed.score >= 0 ? parsed.score : 0;
      snap.correct = typeof parsed.correct === 'number' && parsed.correct >= 0 ? parsed.correct : 0;
      snap.wrong = typeof parsed.wrong === 'number' && parsed.wrong >= 0 ? parsed.wrong : 0;
      snap.streak = typeof parsed.streak === 'number' && parsed.streak >= 0 ? parsed.streak : 0;
      snap.questionIndex = typeof parsed.questionIndex === 'number' && parsed.questionIndex > 0 ? parsed.questionIndex : 1;
      return snap;
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.REVERSE_SNAPSHOT_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回null`);
      return null;
    }
  }

  async saveQuickArithmeticStats(context: Context, stats: QuickArithmeticStats): Promise<void> {
    try {
      const pref = await this.getPreferences(context);
      await pref.put(ProgressRepositoryImpl.QUICK_ARITHMETIC_STATS_KEY, JSON.stringify(stats));
      await this.safeFlush(pref);
    } catch (error) {
      console.error(`[ProgressRepository] 保存速算挑战统计失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  async getQuickArithmeticStats(context: Context): Promise<QuickArithmeticStats> {
    try {
      const pref = await this.getPreferences(context);
      const rawValue: string = await pref.get(ProgressRepositoryImpl.QUICK_ARITHMETIC_STATS_KEY, '') as string;
      if (!rawValue || rawValue.length === 0) {
        return new QuickArithmeticStats(0, 0, []);
      }
      const parsed: QuickArithmeticStats = JSON.parse(rawValue) as QuickArithmeticStats;
      const highScore: number = typeof parsed.highScore === 'number' && parsed.highScore > 0 ? parsed.highScore : 0;
      const totalPlays: number = typeof parsed.totalPlays === 'number' && parsed.totalPlays > 0 ? parsed.totalPlays : 0;
      let recentRecords: ArithmeticRecord[] = [];
      if (Array.isArray(parsed.recentRecords)) {
        for (const item of parsed.recentRecords) {
          const r: ArithmeticRecord | null = this.parseArithmeticRecord(item);
          if (r !== null) {
            recentRecords.push(r);
          }
        }
        if (recentRecords.length > 5) {
          recentRecords.length = 5;
        }
      }
      return new QuickArithmeticStats(highScore, totalPlays, recentRecords);
    } catch (error) {
      console.warn(`[ProgressRepository] 读取 ${ProgressRepositoryImpl.QUICK_ARITHMETIC_STATS_KEY} 失败: ${(error as Error).message ?? '未知错误'}，已返回默认值`);
      return new QuickArithmeticStats(0, 0, []);
    }
  }

  private parseArithmeticRecord(item: Object): ArithmeticRecord | null {
    if (item === null || typeof item !== 'object') {
      return null;
    }
    const raw: Record<string, Object> = item as Record<string, Object>;
    if (typeof raw.id !== 'number') {
      return null;
    }
    const record: ArithmeticRecord = new ArithmeticRecord();
    record.id = raw.id as number;
    record.date = typeof raw.date === 'string' ? raw.date as string : '';
    record.correct = typeof raw.correct === 'number' && (raw.correct as number) >= 0 ? raw.correct as number : 0;
    record.wrong = typeof raw.wrong === 'number' && (raw.wrong as number) >= 0 ? raw.wrong as number : 0;
    return record;
  }

  private parseReactionRecord(item: Object): ReactionRecord | null {
    if (item === null || typeof item !== 'object') {
      return null;
    }
    const raw: Record<string, Object> = item as Record<string, Object>;
    if (typeof raw.id !== 'number') {
      return null;
    }
    const record: ReactionRecord = new ReactionRecord();
    record.id = raw.id as number;
    record.date = typeof raw.date === 'string' ? raw.date as string : '';
    record.score = typeof raw.score === 'number' && (raw.score as number) >= 0 ? raw.score as number : 0;
    record.wrong = typeof raw.wrong === 'number' && (raw.wrong as number) >= 0 ? raw.wrong as number : 0;
    return record;
  }

  private parseVisualMemoryRecord(item: Object): VisualMemoryRecord | null {
    if (item === null || typeof item !== 'object') {
      return null;
    }
    const raw: Record<string, Object> = item as Record<string, Object>;
    if (typeof raw.id !== 'number') {
      return null;
    }
    const record: VisualMemoryRecord = new VisualMemoryRecord();
    record.id = raw.id as number;
    record.date = typeof raw.date === 'string' ? raw.date as string : '';
    record.score = typeof raw.score === 'number' && (raw.score as number) >= 0 ? raw.score as number : 0;
    record.rounds = typeof raw.rounds === 'number' && (raw.rounds as number) >= 0 ? raw.rounds as number : 0;
    return record;
  }

  private parseReverseRecord(item: object): ReverseInstructionRecord | null {
    if (item === null || typeof item !== 'object') {
      return null;
    }
    const raw: Record<string, Object> = item as Record<string, Object>;
    if (typeof raw.id !== 'number') {
      return null;
    }
    const record: ReverseInstructionRecord = new ReverseInstructionRecord();
    record.id = raw.id as number;
    record.date = typeof raw.date === 'string' ? raw.date as string : '';
    record.difficulty = this.parseReverseLevel(raw.difficulty);
    record.errors = typeof raw.errors === 'number' ? raw.errors as number : 0;
    record.score = typeof raw.score === 'number' ? raw.score as number : 0;
    record.status = this.parseReverseStatus(raw.status);
    record.isBest = raw.isBest === true;
    return record;
  }

  private parseReverseLevel(value: Object): ReverseInstructionLevel {
    const s: string = value as string;
    if (s === ReverseInstructionLevel.EASY) {
      return ReverseInstructionLevel.EASY;
    }
    if (s === ReverseInstructionLevel.HARD) {
      return ReverseInstructionLevel.HARD;
    }
    return ReverseInstructionLevel.NORMAL;
  }

  private parseReverseStatus(value: Object): ReverseRecordStatus {
    const s: string = value as string;
    if (s === ReverseRecordStatus.MIDWAY) {
      return ReverseRecordStatus.MIDWAY;
    }
    if (s === ReverseRecordStatus.GIVEUP) {
      return ReverseRecordStatus.GIVEUP;
    }
    return ReverseRecordStatus.DONE;
  }

  private getCurrentDateString(): string {
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: number = now.getMonth() + 1;
    const day: number = now.getDate();
    return `${year}-${month < 10 ? `0${month}` : `${month}`}-${day < 10 ? `0${day}` : `${day}`}`;
  }

  private async getPreferences(context: Context): Promise<preferences.Preferences> {
    try {
      return preferences.getPreferences(context, ProgressRepositoryImpl.PREFERENCE_NAME);
    } catch (error) {
      console.warn(`[ProgressRepository] 获取 Preferences 实例失败: ${(error as Error).message ?? '未知错误'}`);
      throw new Error(`初始化本地进度存储失败：${(error as Error).message ?? '未知错误'}`);
    }
  }

  private async safeFlush(pref: preferences.Preferences): Promise<void> {
    try {
      await pref.flush();
    } catch (error) {
      console.error(`[ProgressRepository] flush 失败，数据可能未持久化: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private getModuleStorageKey(moduleType: ModuleType): string {
    return `completed_ids_${moduleType}`;
  }
  private getLevelIdPrefix(moduleType: ModuleType, level: Level): string {
    switch (moduleType) {
      case ModuleType.NUMBER:
        return `N-${level}-`;
      case ModuleType.POEM:
        return `P-${level}-`;
      case ModuleType.LOGIC:
        return `L-${level}-`;
      case ModuleType.RIDDLE:
        return `R-${level}-`;
      default:
        return '';
    }
  }
}
