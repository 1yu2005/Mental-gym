import { Context } from '@kit.AbilityKit';
import { Question } from '../model/Question';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';

export interface QuestionRepository {
  getQuestions(context: Context, moduleType: ModuleType, level: Level): Promise<Question[]>;
}
