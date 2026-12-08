export enum ReverseInstructionLevel {
  EASY = 'easy',
  NORMAL = 'normal',
  HARD = 'hard'
}

export class ReverseInstructionDifficulty {
  level: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL;
  totalSeconds: number = 90;      // 本局总时长（秒）
  responseMs: number = 3000;      // 单题响应时限
  interferenceRatio: number = 0.4; // 彩色干扰概率 0~1
  hardBias: boolean = false;      // 干扰是否偏向目标色一致
  positionRatio: number = 0.45;   // 方位指令占比

  constructor(level: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL, totalSeconds: number = 90,
    responseMs: number = 3000, interferenceRatio: number = 0.4, hardBias: boolean = false,
    positionRatio: number = 0.45) {
    this.level = level;
    this.totalSeconds = totalSeconds;
    this.responseMs = responseMs;
    this.interferenceRatio = interferenceRatio;
    this.hardBias = hardBias;
    this.positionRatio = positionRatio;
  }
}

export const REVERSE_DIFFICULTIES: ReverseInstructionDifficulty[] = [
  new ReverseInstructionDifficulty(ReverseInstructionLevel.EASY, 120, 4000, 0, false, 0.3),
  new ReverseInstructionDifficulty(ReverseInstructionLevel.NORMAL, 90, 3000, 0.4, false, 0.45),
  new ReverseInstructionDifficulty(ReverseInstructionLevel.HARD, 75, 2500, 0.7, true, 0.6)
];

export function getDifficultyByLevel(level: ReverseInstructionLevel): ReverseInstructionDifficulty {
  const matched: ReverseInstructionDifficulty[] = REVERSE_DIFFICULTIES.filter(
    (d: ReverseInstructionDifficulty) => d.level === level
  );
  return matched.length > 0 ? matched[0] : REVERSE_DIFFICULTIES[1];
}

// 指令类型
export enum ReverseQuestionType {
  COLOR_POSITIVE = 0,  // 点击X（正向，反向=点非X）
  COLOR_NEGATIVE = 1,  // 不要点击X（反向=点X）
  POSITION = 2         // 点击X方位方块（反向=相反方位）
}

export class ReverseQuestion {
  type: ReverseQuestionType = ReverseQuestionType.COLOR_POSITIVE;
  text: string = '';            // 展示文案，如「点击红色」「不要点击红色」「点击右上方块」
  targetColor: number = 0;      // 涉及颜色（COLOR 类），对应色板索引；方位类忽略
  targetPosition: string = '';  // 涉及方位（POSITION 类），如 'top-left'
  displayColor: string = '#1A1A1A'; // 指令文字颜色（干扰用，黑=无干扰）
  index: number = 1;            // 第几题（从 1 计）

  constructor(type: ReverseQuestionType = ReverseQuestionType.COLOR_POSITIVE, text: string = '',
    targetColor: number = 0, targetPosition: string = '', displayColor: string = '#1A1A1A',
    index: number = 1) {
    this.type = type;
    this.text = text;
    this.targetColor = targetColor;
    this.targetPosition = targetPosition;
    this.displayColor = displayColor;
    this.index = index;
  }
}

// 四色方块：颜色索引 0=红 1=蓝 2=绿 3=黄（马卡龙色板），位置固定
export class ReverseBlock {
  colorIndex: number = 0;
  label: string = '红';         // 色名标签
  position: string = 'top-left'; // top-left/top-right/bottom-left/bottom-right

  constructor(colorIndex: number = 0, label: string = '红', position: string = 'top-left') {
    this.colorIndex = colorIndex;
    this.label = label;
    this.position = position;
  }
}

// 色板（复用马卡龙 COLOR_PALETTE）：红#F2789F 蓝#6E9BF5 绿#8BCB7A 黄#F2C14E
export const REVERSE_BLOCK_COLORS: string[] = ['#F2789F', '#6E9BF5', '#8BCB7A', '#F2C14E'];
export const REVERSE_BLOCK_LABELS: string[] = ['红', '蓝', '绿', '黄'];

// 固定四块：左上红 右上蓝 左下绿 右下黄
export function buildBlocks(): ReverseBlock[] {
  const positions: string[] = ['top-left', 'top-right', 'bottom-left', 'bottom-right'];
  const blocks: ReverseBlock[] = [];
  for (let i = 0; i < 4; i++) {
    const b: ReverseBlock = new ReverseBlock();
    b.colorIndex = i;
    b.label = REVERSE_BLOCK_LABELS[i];
    b.position = positions[i];
    blocks.push(b);
  }
  return blocks;
}

export enum ReverseRecordStatus {
  DONE = 'done',        // 完成（时间到/连错满）
  MIDWAY = 'midway',    // 中途返回（保存并退出）
  GIVEUP = 'giveup'     // 放弃本局
}

export class ReverseInstructionRecord {
  id: number = 0;                    // 开局时间戳，唯一
  date: string = '';                 // '8月29日'
  difficulty: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL;
  errors: number = 0;
  score: number = 0;
  status: ReverseRecordStatus = ReverseRecordStatus.DONE;
  isBest: boolean = false;

  constructor(id: number = 0, date: string = '', difficulty: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL,
    errors: number = 0, score: number = 0, status: ReverseRecordStatus = ReverseRecordStatus.DONE,
    isBest: boolean = false) {
    this.id = id;
    this.date = date;
    this.difficulty = difficulty;
    this.errors = errors;
    this.score = score;
    this.status = status;
    this.isBest = isBest;
  }
}

export class ReverseInstructionStats {
  totalPlays: number = 0;         // 累计训练局数
  minErrors: number = -1;         // 最少错误（-1 表示暂无）
  bestScore: number = 0;          // 最高分
  records: ReverseInstructionRecord[] = []; // 最近记录（最多保留 10 条，展示最近 5 条）

  constructor(totalPlays: number = 0, minErrors: number = -1, bestScore: number = 0,
    records: ReverseInstructionRecord[] = []) {
    this.totalPlays = totalPlays;
    this.minErrors = minErrors;
    this.bestScore = bestScore;
    this.records = records;
  }
}

// 未完成对局快照（「继续游戏」恢复用）
export class ReverseInstructionSnapshot {
  recordId: number = 0;
  level: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL;
  remainMs: number = 90000;
  score: number = 0;
  correct: number = 0;
  wrong: number = 0;
  streak: number = 0;
  questionIndex: number = 1;

  constructor(recordId: number = 0, level: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL,
    remainMs: number = 90000, score: number = 0, correct: number = 0, wrong: number = 0,
    streak: number = 0, questionIndex: number = 1) {
    this.recordId = recordId;
    this.level = level;
    this.remainMs = remainMs;
    this.score = score;
    this.correct = correct;
    this.wrong = wrong;
    this.streak = streak;
    this.questionIndex = questionIndex;
  }
}
