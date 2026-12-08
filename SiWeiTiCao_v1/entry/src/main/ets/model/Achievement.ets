export class Achievement {
  id: string = '';
  name: string = '';
  description: string = '';
  conditionDescription: string = '';
  iconLocked: string = '';
  iconUnlocked: string = '';

  constructor(
    id: string = '',
    name: string = '',
    description: string = '',
    conditionDescription: string = '',
    iconLocked: string = '',
    iconUnlocked: string = ''
  ) {
    this.id = id;
    this.name = name;
    this.description = description;
    this.conditionDescription = conditionDescription;
    this.iconLocked = iconLocked;
    this.iconUnlocked = iconUnlocked;
  }
}

export const ACHIEVEMENT_LIST: Achievement[] = [
  new Achievement('apprentice', '初出茅庐', '累计训练时长达到10分钟',
    '累计训练时长 ≥ 10分钟',
    'achievement_apprentice_locked', 'achievement_apprentice_unlocked'),
  new Achievement('hardened', '百炼成钢', '累计训练时长达到1小时',
    '累计训练时长 ≥ 1小时',
    'achievement_hardened_locked', 'achievement_hardened_unlocked'),
  new Achievement('detective', '数字侦探', '数字侦探模块全部通关',
    '数字侦探模块通关数 = 全部题数',
    'achievement_detective_locked', 'achievement_detective_unlocked'),
  new Achievement('poet', '诗词达人', '诗画对韵模块全部通关',
    '诗画对韵模块通关数 = 全部题数',
    'achievement_poet_locked', 'achievement_poet_unlocked'),
  new Achievement('logician', '逻辑大师', '逻辑谜题模块全部通关',
    '逻辑谜题模块通关数 = 全部题数',
    'achievement_logician_locked', 'achievement_logician_unlocked'),
  new Achievement('riddler', '脑洞大开', '脑筋急转弯模块全部通关',
    '脑筋急转弯模块通关数 = 全部题数',
    'achievement_riddler_locked', 'achievement_riddler_unlocked'),
  new Achievement('champion', '全能王者', '累计训练时长达到5小时',
    '累计训练时长 ≥ 5小时',
    'achievement_champion_locked', 'achievement_champion_unlocked'),
  new Achievement('persistent', '持之以恒', '累计训练时长达到10小时',
    '累计训练时长 ≥ 10小时',
    'achievement_persistent_locked', 'achievement_persistent_unlocked'),
];

export const TOTAL_ACHIEVEMENTS: number = ACHIEVEMENT_LIST.length;
