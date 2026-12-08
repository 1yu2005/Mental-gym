import { Context } from '@kit.AbilityKit';
import { getModuleMetaByType } from '../constants/AppConstants';
import { Question } from '../model/Question';
import { LevelQuestionItem } from '../model/LevelQuestionItem';
import { ModuleMeta, ModuleType } from '../model/ModuleType';
import { Level, getLevelLabel } from '../model/enums/Level';
import { ProgressRepository } from '../repository/ProgressRepository';
import { QuestionRepository } from '../repository/QuestionRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { QuestionRepositoryImpl } from '../repository/impl/QuestionRepositoryImpl';
import { buildLevelQuestionItems } from '../utils/LevelQuestionItemUtil';

export class LevelPageRouteParams {
  moduleType: ModuleType = ModuleType.NUMBER;
  level: Level = Level.LEVEL_1;
}

export class LevelPageModel {
  moduleType: ModuleType = ModuleType.NUMBER;
  level: Level = Level.LEVEL_1;
  moduleTitle: string = '';
  subtitle: string = '';
  accentColor: string = '';
  levelLabel: string = '';
  totalQuestions: number = 0;
  completedCount: number = 0;
  items: LevelQuestionItem[] = [];
  unavailable: boolean = false;

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    level: Level = Level.LEVEL_1,
    moduleTitle: string = '',
    subtitle: string = '',
    accentColor: string = '',
    levelLabel: string = '',
    totalQuestions: number = 0,
    completedCount: number = 0,
    items: LevelQuestionItem[] = [],
    unavailable: boolean = false
  ) {
    this.moduleType = moduleType;
    this.level = level;
    this.moduleTitle = moduleTitle;
    this.subtitle = subtitle;
    this.accentColor = accentColor;
    this.levelLabel = levelLabel;
    this.totalQuestions = totalQuestions;
    this.completedCount = completedCount;
    this.items = items;
    this.unavailable = unavailable;
  }
}

export class LevelPageViewModel {
  private readonly questionRepository: QuestionRepository = new QuestionRepositoryImpl();
  private readonly progressRepository: ProgressRepository = new ProgressRepositoryImpl();

  async load(context: Context, params: LevelPageRouteParams): Promise<LevelPageModel> {
    const meta: ModuleMeta = getModuleMetaByType(params.moduleType);
    const questions: Question[] = await this.questionRepository.getQuestions(context, params.moduleType, params.level);
    const completedIds: string[] = await this.progressRepository.getCompletedQuestionIds(context, params.moduleType, params.level);
    const items: LevelQuestionItem[] = buildLevelQuestionItems(questions, completedIds);
    const unavailable: boolean = questions.length === 0;

    return new LevelPageModel(
      params.moduleType,
      params.level,
      meta.title,
      meta.subtitle,
      meta.accentColor,
      getLevelLabel(params.level),
      questions.length,
      completedIds.length,
      items,
      unavailable
    );
  }
}
