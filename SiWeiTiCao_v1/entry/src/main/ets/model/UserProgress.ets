import { ModuleType } from './ModuleType';

export class ModuleProgress {
  moduleType: ModuleType = ModuleType.NUMBER;
  completedCount: number = 0;

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    completedCount: number = 0
  ) {
    this.moduleType = moduleType;
    this.completedCount = completedCount;
  }
}

export class AppStats {
  totalCompleted: number = 0;
  totalQuestions: number = 0;
  totalTrainingMinutes: number = 0;

  constructor(
    totalCompleted: number = 0,
    totalQuestions: number = 0,
    totalTrainingMinutes: number = 0
  ) {
    this.totalCompleted = totalCompleted;
    this.totalQuestions = totalQuestions;
    this.totalTrainingMinutes = totalTrainingMinutes;
  }
}
