export enum Level {
  LEVEL_1 = 1,
  LEVEL_2 = 2,
  LEVEL_3 = 3,
  LEVEL_4 = 4
}

export function getLevelLabel(level: Level): string {
  return `Lv.${level}`;
}
