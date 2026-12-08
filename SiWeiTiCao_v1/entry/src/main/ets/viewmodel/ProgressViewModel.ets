import { Context } from '@kit.AbilityKit';
import { AppConstants, MODULE_META_LIST } from '../constants/AppConstants';
import { getQuestionCountByLevel } from '../constants/LevelConfig';
import { ModuleMeta, ModuleType } from '../model/ModuleType';
import { AppStats, ModuleProgress } from '../model/UserProgress';
import { Level, getLevelLabel } from '../model/enums/Level';
import { ProgressRepository } from '../repository/ProgressRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

export class ProgressLevelMatrixItemModel {
  level: Level = Level.LEVEL_1;
  levelLabel: string = '';
  completedCount: number = 0;
  totalQuestions: number = 0;

  constructor(
    level: Level = Level.LEVEL_1,
    levelLabel: string = '',
    completedCount: number = 0,
    totalQuestions: number = 0
  ) {
    this.level = level;
    this.levelLabel = levelLabel;
    this.completedCount = completedCount;
    this.totalQuestions = totalQuestions;
  }
}

export class ProgressModuleCardModel {
  moduleType: ModuleType = ModuleType.NUMBER;
  title: string = '';
  subtitle: string = '';
  accentColor: string = '';
  completedCount: number = 0;
  totalQuestions: number = 0;
  levelItems: ProgressLevelMatrixItemModel[] = [];

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    title: string = '',
    subtitle: string = '',
    accentColor: string = '',
    completedCount: number = 0,
    totalQuestions: number = 0,
    levelItems: ProgressLevelMatrixItemModel[] = []
  ) {
    this.moduleType = moduleType;
    this.title = title;
    this.subtitle = subtitle;
    this.accentColor = accentColor;
    this.completedCount = completedCount;
    this.totalQuestions = totalQuestions;
    this.levelItems = levelItems;
  }
}

export class ProgressPageModel {
  totalCompleted: number = 0;
  totalQuestions: number = AppConstants.TOTAL_QUESTIONS;
  totalTrainingSeconds: number = 0;
  todayTrainingSeconds: number = 0;
  modules: ProgressModuleCardModel[] = [];

  constructor(
    totalCompleted: number = 0,
    totalQuestions: number = AppConstants.TOTAL_QUESTIONS,
    totalTrainingSeconds: number = 0,
    todayTrainingSeconds: number = 0,
    modules: ProgressModuleCardModel[] = []
  ) {
    this.totalCompleted = totalCompleted;
    this.totalQuestions = totalQuestions;
    this.totalTrainingSeconds = totalTrainingSeconds;
    this.todayTrainingSeconds = todayTrainingSeconds;
    this.modules = modules;
  }
}

export class ProgressViewModel {
  private readonly progressRepository: ProgressRepository = new ProgressRepositoryImpl();
  private readonly levels: Level[] = [Level.LEVEL_1, Level.LEVEL_2, Level.LEVEL_3, Level.LEVEL_4];

  async load(context: Context): Promise<ProgressPageModel> {
    const stats: AppStats = await this.progressRepository.getAppStats(context);
    const totalTrainingSeconds: number = await this.progressRepository.getTrainingSeconds(context);
    const todayTrainingSeconds: number = await this.progressRepository.getTodayTrainingSeconds(context);
    const progressList: ModuleProgress[] = await this.progressRepository.getAllModuleProgress(context);

    const modules: ProgressModuleCardModel[] = await Promise.all(
      MODULE_META_LIST.map((moduleMeta: ModuleMeta) => this.buildModuleCard(context, moduleMeta, progressList))
    );

    return new ProgressPageModel(
      stats.totalCompleted,
      stats.totalQuestions,
      totalTrainingSeconds,
      todayTrainingSeconds,
      modules
    );
  }

  private async buildModuleCard(
    context: Context,
    moduleMeta: ModuleMeta,
    progressList: ModuleProgress[]
  ): Promise<ProgressModuleCardModel> {
    const progress: ModuleProgress | undefined = progressList.find((item: ModuleProgress) => item.moduleType === moduleMeta.type);
    const levelItems: ProgressLevelMatrixItemModel[] = await Promise.all(
      this.levels.map(async (level: Level) => {
        const completedIds: string[] = await this.progressRepository.getCompletedQuestionIds(context, moduleMeta.type, level);
        return new ProgressLevelMatrixItemModel(
          level,
          getLevelLabel(level),
          completedIds.length,
          getQuestionCountByLevel(level)
        );
      })
    );

    return new ProgressModuleCardModel(
      moduleMeta.type,
      moduleMeta.title,
      moduleMeta.subtitle,
      moduleMeta.accentColor,
      progress?.completedCount ?? 0,
      moduleMeta.totalQuestions,
      levelItems
    );
  }
}
