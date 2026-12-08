import { ModuleMeta, ModuleType } from '../model/ModuleType';
import { getQuestionCountByLevel } from './LevelConfig';
import { Level } from '../model/enums/Level';

export class ModuleThemePalette {
  accentColor: string = '';
  pageBackgroundColor: string = '';
  cardBackgroundColor: string = '';
  cardBorderColor: string = '';
  cardShadowColor: string = '';
  softAccentBackgroundColor: string = '';
  softAccentBorderColor: string = '';
  progressTrackColor: string = '';
  optionBackgroundColor: string = '';
  optionBorderColor: string = '';
  optionShadowColor: string = '';
  unlockedBackgroundColor: string = '';
  completedBackgroundColor: string = '';
  cardLightShadowColor: string = '';

  constructor(
    accentColor: string = '',
    pageBackgroundColor: string = '',
    cardBackgroundColor: string = '',
    cardBorderColor: string = '',
    cardShadowColor: string = '',
    softAccentBackgroundColor: string = '',
    softAccentBorderColor: string = '',
    progressTrackColor: string = '',
    optionBackgroundColor: string = '',
    optionBorderColor: string = '',
    optionShadowColor: string = '',
    unlockedBackgroundColor: string = '',
    completedBackgroundColor: string = '',
    cardLightShadowColor: string = ''
  ) {
    this.accentColor = accentColor;
    this.pageBackgroundColor = pageBackgroundColor;
    this.cardBackgroundColor = cardBackgroundColor;
    this.cardBorderColor = cardBorderColor;
    this.cardShadowColor = cardShadowColor;
    this.softAccentBackgroundColor = softAccentBackgroundColor;
    this.softAccentBorderColor = softAccentBorderColor;
    this.progressTrackColor = progressTrackColor;
    this.optionBackgroundColor = optionBackgroundColor;
    this.optionBorderColor = optionBorderColor;
    this.optionShadowColor = optionShadowColor;
    this.unlockedBackgroundColor = unlockedBackgroundColor;
    this.completedBackgroundColor = completedBackgroundColor;
    this.cardLightShadowColor = cardLightShadowColor;
  }
}

export class HomeThemePalette {
  pageBackgroundColor: string = '';
  heroBackgroundColor: string = '';
  heroShadowColor: string = '';
  statsBorderColor: string = '';

  constructor(
    pageBackgroundColor: string = '',
    heroBackgroundColor: string = '',
    heroShadowColor: string = '',
    statsBorderColor: string = ''
  ) {
    this.pageBackgroundColor = pageBackgroundColor;
    this.heroBackgroundColor = heroBackgroundColor;
    this.heroShadowColor = heroShadowColor;
    this.statsBorderColor = statsBorderColor;
  }
}

export class AppConstants {
  static readonly APP_NAME: string = '脑力健身房';
  static readonly APP_SUBTITLE: string = '每日5分钟，给大脑做套体操';
  static readonly TOTAL_QUESTIONS_PER_MODULE: number =
    getQuestionCountByLevel(Level.LEVEL_1) +
    getQuestionCountByLevel(Level.LEVEL_2) +
    getQuestionCountByLevel(Level.LEVEL_3) +
    getQuestionCountByLevel(Level.LEVEL_4);
  static readonly TOTAL_QUESTIONS: number = AppConstants.TOTAL_QUESTIONS_PER_MODULE * 4;
  static readonly APP_VERSION: string = '1.0.0';
}

export const MODULE_META_LIST: ModuleMeta[] = [
  new ModuleMeta(
    ModuleType.NUMBER,
    '数字侦探',
    '数理逻辑',
    AppConstants.TOTAL_QUESTIONS_PER_MODULE,
    '#3FAF96',
    'ic_number'
  ),
  new ModuleMeta(
    ModuleType.POEM,
    '诗画对韵',
    '诗词意境',
    AppConstants.TOTAL_QUESTIONS_PER_MODULE,
    '#7162E8',
    'ic_poem'
  ),
  new ModuleMeta(
    ModuleType.LOGIC,
    '逻辑谜题',
    '文字推理',
    AppConstants.TOTAL_QUESTIONS_PER_MODULE,
    '#ED9438',
    'ic_logic'
  ),
  new ModuleMeta(
    ModuleType.RIDDLE,
    '脑筋急转弯',
    '创意逻辑',
    AppConstants.TOTAL_QUESTIONS_PER_MODULE,
    '#EC6D80',
    'ic_riddle'
  )
];

export function getModuleMetaByType(moduleType: ModuleType): ModuleMeta {
  const targetMeta: ModuleMeta | undefined = MODULE_META_LIST.find((item: ModuleMeta) => item.type === moduleType);
  return targetMeta ?? MODULE_META_LIST[0];
}

export function getModuleIconResource(moduleType: ModuleType): Resource {
  switch (moduleType) {
    case ModuleType.POEM:
      return $r('app.media.ic_poem');
    case ModuleType.LOGIC:
      return $r('app.media.ic_logic');
    case ModuleType.RIDDLE:
      return $r('app.media.ic_riddle');
    case ModuleType.WHIMSY:
      return $r('app.media.ic_whimsy');
    case ModuleType.NUMBER:
    default:
      return $r('app.media.ic_number');
  }
}

export function getModuleImageResource(moduleType: ModuleType): Resource {
  switch (moduleType) {
    case ModuleType.POEM:
      return $r('app.media.module_poem');
    case ModuleType.LOGIC:
      return $r('app.media.module_logic');
    case ModuleType.RIDDLE:
      return $r('app.media.module_riddle');
    case ModuleType.WHIMSY:
      return $r('app.media.module_whimsy');
    case ModuleType.NUMBER:
    default:
      return $r('app.media.module_number');
  }
}

export function getModuleBadgeText(moduleType: ModuleType): string {
  switch (moduleType) {
    case ModuleType.NUMBER:
      return '逻辑训练';
    case ModuleType.POEM:
      return '语言训练';
    case ModuleType.LOGIC:
      return '逻辑训练';
    case ModuleType.RIDDLE:
      return '思维训练';
    case ModuleType.WHIMSY:
      return '创意训练';
  }
}

export function getModuleAccentColorName(moduleType: ModuleType): string {
  switch (moduleType) {
    case ModuleType.POEM:
      return '蓝紫色';
    case ModuleType.LOGIC:
      return '暖橙色';
    case ModuleType.RIDDLE:
      return '珊瑚粉色';
    case ModuleType.WHIMSY:
      return '橙黄色';
    case ModuleType.NUMBER:
    default:
      return '薄荷绿色';
  }
}

export function getModuleTheme(moduleType: ModuleType): ModuleThemePalette {
  switch (moduleType) {
    case ModuleType.POEM:
      // 诗画对韵 · 蓝紫马卡龙
      return new ModuleThemePalette(
        '#7162E8',
        '#F3F1FF',
        '#F6F1FF',
        '#2B2B2B',
        '#1A6B62D8',
        '#F0EDFF',
        '#2B2B2B',
        '#E6E2F9',
        '#FCFBFF',
        '#2B2B2B',
        '#146B62D8',
        '#F4F1FF',
        '#E6F6ED',
        '#EDE9FD'
      );
    case ModuleType.LOGIC:
      // 逻辑谜题 · 暖橙马卡龙
      return new ModuleThemePalette(
        '#ED9438',
        '#FFF6EC',
        '#FFF9EF',
        '#2B2B2B',
        '#1A9B6B30',
        '#FFF0DC',
        '#2B2B2B',
        '#F6E6D4',
        '#FFFCF7',
        '#2B2B2B',
        '#149B6B30',
        '#FFF3E2',
        '#E6F6ED',
        '#FEEFD9'
      );
    case ModuleType.RIDDLE:
      // 脑筋急转弯 · 珊瑚粉马卡龙
      return new ModuleThemePalette(
        '#EC6D80',
        '#FFF3F5',
        '#FFF7F8',
        '#2B2B2B',
        '#1A8C5668',
        '#FFE9ED',
        '#2B2B2B',
        '#F8E3E7',
        '#FFFCFC',
        '#2B2B2B',
        '#148C5668',
        '#FFEDF0',
        '#E6F6ED',
        '#FDE6EA'
      );
    case ModuleType.WHIMSY:
      // 奇思妙想铺 · 橙黄马卡龙
      return new ModuleThemePalette(
        '#EE9638',
        '#FFF8E7',
        '#FFFAEE',
        '#2B2B2B',
        '#1A9B6B24',
        '#FFF3D9',
        '#2B2B2B',
        '#F2E4C4',
        '#FFFCF2',
        '#2B2B2B',
        '#149B6B24',
        '#FFF5DD',
        '#E6F6ED',
        '#FFF0D0'
      );
    case ModuleType.NUMBER:
    default:
      // 数字侦探 · 薄荷绿马卡龙
      return new ModuleThemePalette(
        '#3FAF96',
        '#F0FAF6',
        '#F4FAF7',
        '#2B2B2B',
        '#1A4A9B7A',
        '#E6F6F0',
        '#2B2B2B',
        '#DDEBE5',
        '#FBFEFD',
        '#2B2B2B',
        '#144A9B7A',
        '#EAF8F2',
        '#E6F6ED',
        '#E5F5EF'
      );
  }
}

export function getHomeTheme(): HomeThemePalette {
  return new HomeThemePalette(
    '#F9F7F2',
    '#FFFDF8',
    '#1A000000',
    '#1F1F1F'
  );
}
