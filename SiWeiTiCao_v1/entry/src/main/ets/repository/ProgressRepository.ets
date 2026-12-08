import { Context } from '@kit.AbilityKit';
import { AppStats, ModuleProgress } from '../model/UserProgress';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';
import { RecentActivityRecord } from '../model/RecentActivityRecord';
import { ReactionStats } from '../model/ColorReactionTypes';
import { VisualMemoryStats } from '../model/VisualMemoryTypes';
import { ReverseInstructionStats } from '../model/ReverseInstructionTypes';
import { ReverseInstructionSnapshot } from '../model/ReverseInstructionTypes';
import { QuickArithmeticStats } from '../model/QuickArithmeticTypes';

export class TodayStats {
  totalCount: number = 0;
  correctCount: number = 0;

  constructor(totalCount: number = 0, correctCount: number = 0) {
    this.totalCount = totalCount;
    this.correctCount = correctCount;
  }
}

export interface ProgressRepository {
  getModuleProgress(context: Context, moduleType: ModuleType): Promise<ModuleProgress>;
  getAllModuleProgress(context: Context): Promise<ModuleProgress[]>;
  getCompletedQuestionIds(context: Context, moduleType: ModuleType, level: Level): Promise<string[]>;
  markQuestionCompleted(context: Context, moduleType: ModuleType, level: Level, questionId: string): Promise<void>;
  saveCompletedQuestionIds(context: Context, moduleType: ModuleType, completedIds: string[]): Promise<void>;
  getAppStats(context: Context): Promise<AppStats>;
  getTrainingSeconds(context: Context): Promise<number>;
  addTrainingSeconds(context: Context, seconds: number): Promise<void>;
  getTodayTrainingSeconds(context: Context): Promise<number>;
  resetAllProgress(context: Context): Promise<void>;
  saveActivityRecord(context: Context, record: RecentActivityRecord): Promise<void>;
  getActivityRecords(context: Context): Promise<RecentActivityRecord[]>;
  getUnlockedAchievementIds(context: Context): Promise<string[]>;
  checkAndUpdateAchievements(context: Context): Promise<void>;
  getTodayStats(context: Context): Promise<TodayStats>;
  getFavorites(context: Context): Promise<string[]>;
  addFavorite(context: Context, questionId: string): Promise<void>;
  removeFavorite(context: Context, questionId: string): Promise<void>;
  isFavorite(context: Context, questionId: string): Promise<boolean>;
  saveFavorites(context: Context, favoriteIds: string[]): Promise<void>;
  getReadSnippetIds(context: Context): Promise<string[]>;
  markSnippetRead(context: Context, snippetId: string): Promise<void>;
  isGuideDismissed(context: Context): Promise<boolean>;
  setGuideDismissed(context: Context, dismissed: boolean): Promise<void>;
  saveReactionStats(context: Context, stats: ReactionStats): Promise<void>;
  getReactionStats(context: Context): Promise<ReactionStats>;
  saveVisualMemoryStats(context: Context, stats: VisualMemoryStats): Promise<void>;
  getVisualMemoryStats(context: Context): Promise<VisualMemoryStats>;
  saveReverseInstructionStats(context: Context, stats: ReverseInstructionStats): Promise<void>;
  getReverseInstructionStats(context: Context): Promise<ReverseInstructionStats>;
  saveReverseInstructionSnapshot(context: Context, snapshot: ReverseInstructionSnapshot | null): Promise<void>;
  getReverseInstructionSnapshot(context: Context): Promise<ReverseInstructionSnapshot | null>;
  saveQuickArithmeticStats(context: Context, stats: QuickArithmeticStats): Promise<void>;
  getQuickArithmeticStats(context: Context): Promise<QuickArithmeticStats>;
}
