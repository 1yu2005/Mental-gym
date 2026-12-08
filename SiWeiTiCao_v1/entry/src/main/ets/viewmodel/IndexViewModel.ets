import { Context } from '@kit.AbilityKit';
import { MODULE_META_LIST } from '../constants/AppConstants';
import { ModuleMeta, ModuleType } from '../model/ModuleType';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

export class HomeModuleCardModel {
  type: ModuleType = ModuleType.NUMBER;
  title: string = '';
  subtitle: string = '';
  totalQuestions: number = 0;
  completedCount: number = 0;

  constructor(
    type: ModuleType = ModuleType.NUMBER,
    title: string = '',
    subtitle: string = '',
    totalQuestions: number = 0,
    completedCount: number = 0
  ) {
    this.type = type;
    this.title = title;
    this.subtitle = subtitle;
    this.totalQuestions = totalQuestions;
    this.completedCount = completedCount;
  }
}

export class IndexViewModel {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  getModuleCards(): HomeModuleCardModel[] {
    return MODULE_META_LIST.map((moduleMeta: ModuleMeta) => {
      return new HomeModuleCardModel(
        moduleMeta.type,
        moduleMeta.title,
        moduleMeta.subtitle,
        moduleMeta.totalQuestions
      );
    });
  }

  async loadModuleProgress(context: Context, cards: HomeModuleCardModel[]): Promise<HomeModuleCardModel[]> {
    const updatedCards: HomeModuleCardModel[] = [];
    for (const card of cards) {
      const progress = await this.progressRepository.getModuleProgress(context, card.type);
      updatedCards.push(new HomeModuleCardModel(
        card.type,
        card.title,
        card.subtitle,
        card.totalQuestions,
        progress.completedCount
      ));
    }
    return updatedCards;
  }
}
