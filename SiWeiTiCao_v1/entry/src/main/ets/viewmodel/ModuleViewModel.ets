import { Context } from '@kit.AbilityKit';
import { getModuleMetaByType } from '../constants/AppConstants';
import { Question } from '../model/Question';
import { ModuleMeta, ModuleType } from '../model/ModuleType';
import { Level, getLevelLabel } from '../model/enums/Level';
import { ProgressRepository } from '../repository/ProgressRepository';
import { QuestionRepository } from '../repository/QuestionRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { QuestionRepositoryImpl } from '../repository/impl/QuestionRepositoryImpl';

export class ModuleRouteParams {
  moduleType: ModuleType = ModuleType.NUMBER;
}

export class LevelSectionModel {
  level: Level = Level.LEVEL_1;
  title: string = '';
  totalQuestions: number = 0;
  completedCount: number = 0;

  constructor(
    level: Level = Level.LEVEL_1,
    title: string = '',
    totalQuestions: number = 0,
    completedCount: number = 0
  ) {
    this.level = level;
    this.title = title;
    this.totalQuestions = totalQuestions;
    this.completedCount = completedCount;
  }
}

export class ModulePageModel {
  moduleType: ModuleType = ModuleType.NUMBER;
  title: string = '';
  subtitle: string = '';
  accentColor: string = '';
  totalCompleted: number = 0;
  totalQuestions: number = 0;
  sections: LevelSectionModel[] = [];

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    title: string = '',
    subtitle: string = '',
    accentColor: string = '',
    totalCompleted: number = 0,
    totalQuestions: number = 0,
    sections: LevelSectionModel[] = []
  ) {
    this.moduleType = moduleType;
    this.title = title;
    this.subtitle = subtitle;
    this.accentColor = accentColor;
    this.totalCompleted = totalCompleted;
    this.totalQuestions = totalQuestions;
    this.sections = sections;
  }
}

export class ModuleViewModel {
  private readonly questionRepository: QuestionRepository = new QuestionRepositoryImpl();
  private readonly progressRepository: ProgressRepository = new ProgressRepositoryImpl();

  async load(context: Context, moduleType: ModuleType): Promise<ModulePageModel> {
    const meta: ModuleMeta = getModuleMetaByType(moduleType);
    const sections: LevelSectionModel[] = [];
    let totalCompleted: number = 0;

    for (const level of [Level.LEVEL_1, Level.LEVEL_2, Level.LEVEL_3, Level.LEVEL_4]) {
      const questions: Question[] = await this.questionRepository.getQuestions(context, moduleType, level);
      const completedIds: string[] = await this.progressRepository.getCompletedQuestionIds(context, moduleType, level);
      const completedCount: number = completedIds.length;
      totalCompleted += completedCount;

      sections.push(new LevelSectionModel(
        level,
        getLevelLabel(level),
        questions.length,
        completedCount
      ));
    }

    return new ModulePageModel(
      moduleType,
      meta.title,
      meta.subtitle,
      meta.accentColor,
      totalCompleted,
      meta.totalQuestions,
      sections
    );
  }
}
