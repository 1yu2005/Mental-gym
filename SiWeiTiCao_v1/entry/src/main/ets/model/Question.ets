import { ModuleType } from './ModuleType';
import { Level } from './enums/Level';

export class QuestionOption {
  key: string = '';
  content: string = '';

  constructor(key: string = '', content: string = '') {
    this.key = key;
    this.content = content;
  }
}

export class QuestionExplanation {
  content: string = '';

  constructor(content: string = '') {
    this.content = content;
  }
}

export class Question {
  id: string = '';
  moduleType: ModuleType = ModuleType.NUMBER;
  level: Level = Level.LEVEL_1;
  promptTitle: string = '题目';
  prompt: string = '';
  detailLines: string[] = [];
  options: QuestionOption[] = [];
  answerKey: string = '';
  explanation: QuestionExplanation = new QuestionExplanation();

  constructor(
    id: string = '',
    moduleType: ModuleType = ModuleType.NUMBER,
    level: Level = Level.LEVEL_1,
    promptTitle: string = '题目',
    prompt: string = '',
    detailLines: string[] = [],
    options: QuestionOption[] = [],
    answerKey: string = '',
    explanation: QuestionExplanation = new QuestionExplanation()
  ) {
    this.id = id;
    this.moduleType = moduleType;
    this.level = level;
    this.promptTitle = promptTitle;
    this.prompt = prompt;
    this.detailLines = detailLines;
    this.options = options;
    this.answerKey = answerKey;
    this.explanation = explanation;
  }
}
