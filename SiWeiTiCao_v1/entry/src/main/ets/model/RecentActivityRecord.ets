import { ModuleType } from './ModuleType';

export class RecentActivityRecord {
  moduleType: ModuleType = ModuleType.NUMBER;
  level: number = 1;
  questionId: string = '';
  isCorrect: boolean = false;
  timestamp: number = 0;

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    level: number = 1,
    questionId: string = '',
    isCorrect: boolean = false,
    timestamp: number = 0
  ) {
    this.moduleType = moduleType;
    this.level = level;
    this.questionId = questionId;
    this.isCorrect = isCorrect;
    this.timestamp = timestamp;
  }

  static MAX_RECORDS: number = 50;
}
