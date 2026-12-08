export enum ArithmeticDifficulty {
  EASY = 'easy',
  NORMAL = 'normal',
  HARD = 'hard'
}

export class ArithmeticDifficultyInfo {
  value: string = 'normal';      // 路由 params 值（'easy' | 'normal' | 'hard'）
  title: string = '普通';
  modeText: string = '四则运算'; // HUD 模式文本
  desc: string = '';             // 难度描述（如 '20 以内加减法'）
  keypadMaxLength: number = 4;   // 答案最大输入长度

  constructor(value: string = 'normal', title: string = '普通', modeText: string = '四则运算',
              desc: string = '', keypadMaxLength: number = 4) {
    this.value = value;
    this.title = title;
    this.modeText = modeText;
    this.desc = desc;
    this.keypadMaxLength = keypadMaxLength;
  }
}

export const ARITHMETIC_DIFFICULTIES: ArithmeticDifficultyInfo[] = [
  new ArithmeticDifficultyInfo('easy', '简单', '基础加减', '20 以内加减法', 3),
  new ArithmeticDifficultyInfo('normal', '普通', '四则运算', '加减乘除 · 整除', 4),
  new ArithmeticDifficultyInfo('hard', '困难', '混合运算', '更大数字 · 两步混合', 5)
];

export class ArithmeticQuestion {
  expression: string = '';
  answer: number = 0;
  difficulty: ArithmeticDifficulty = ArithmeticDifficulty.NORMAL;

  constructor(expression: string = '', answer: number = 0,
              difficulty: ArithmeticDifficulty = ArithmeticDifficulty.NORMAL) {
    this.expression = expression;
    this.answer = answer;
    this.difficulty = difficulty;
  }
}

export class ArithmeticRecord {
  id: number = 0;
  date: string = '';
  correct: number = 0;
  wrong: number = 0;

  constructor(id: number = 0, date: string = '', correct: number = 0, wrong: number = 0) {
    this.id = id;
    this.date = date;
    this.correct = correct;
    this.wrong = wrong;
  }
}

export class QuickArithmeticStats {
  highScore: number = 0;
  totalPlays: number = 0;
  recentRecords: ArithmeticRecord[] = [];

  constructor(highScore: number = 0, totalPlays: number = 0, recentRecords: ArithmeticRecord[] = []) {
    this.highScore = highScore;
    this.totalPlays = totalPlays;
    this.recentRecords = recentRecords;
  }
}
