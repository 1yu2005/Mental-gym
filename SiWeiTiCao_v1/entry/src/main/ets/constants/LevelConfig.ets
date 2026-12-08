import { Level } from '../model/enums/Level';

export function getQuestionCountByLevel(level: Level): number {
  switch (level) {
    case Level.LEVEL_1:
      return 20;
    case Level.LEVEL_2:
      return 25;
    case Level.LEVEL_3:
      return 30;
    case Level.LEVEL_4:
      return 35;
    default:
      return 0;
  }
}
