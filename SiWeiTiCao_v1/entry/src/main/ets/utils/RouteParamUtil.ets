import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';

export function parseModuleType(moduleType: string): ModuleType {
  switch (moduleType) {
    case ModuleType.POEM:
      return ModuleType.POEM;
    case ModuleType.LOGIC:
      return ModuleType.LOGIC;
    case ModuleType.RIDDLE:
      return ModuleType.RIDDLE;
    default:
      return ModuleType.NUMBER;
  }
}

export function parseLevel(level: number): Level {
  switch (level) {
    case Level.LEVEL_2:
      return Level.LEVEL_2;
    case Level.LEVEL_3:
      return Level.LEVEL_3;
    case Level.LEVEL_4:
      return Level.LEVEL_4;
    default:
      return Level.LEVEL_1;
  }
}
