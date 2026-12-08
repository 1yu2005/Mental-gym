export enum ReactionMode {
  TEXT_COLOR = 'text_color',
  WORD_MEANING = 'word_meaning',
  BACKGROUND_COLOR = 'background_color'
}

export class ColorReactionColor {
  name: string = '';
  value: string = '';

  constructor(name: string = '', value: string = '') {
    this.name = name;
    this.value = value;
  }
}

export class ColorReactionQuestion {
  word: string = '';
  displayColor: string = '';
  correctAnswer: string = '';
  options: string[] = [];
  mode: ReactionMode = ReactionMode.TEXT_COLOR;
  backgroundColor: string = '';

  constructor(
    word: string = '',
    displayColor: string = '',
    correctAnswer: string = '',
    options: string[] = [],
    mode: ReactionMode = ReactionMode.TEXT_COLOR,
    backgroundColor: string = ''
  ) {
    this.word = word;
    this.displayColor = displayColor;
    this.correctAnswer = correctAnswer;
    this.options = options;
    this.mode = mode;
    this.backgroundColor = backgroundColor;
  }
}

export class ReactionRecord {
  id: number = 0;
  date: string = '';
  score: number = 0;
  wrong: number = 0;

  constructor(id: number = 0, date: string = '', score: number = 0, wrong: number = 0) {
    this.id = id;
    this.date = date;
    this.score = score;
    this.wrong = wrong;
  }
}

export class ReactionStats {
  highScore: number = 0;
  totalPlays: number = 0;
  recentRecords: ReactionRecord[] = [];

  constructor(highScore: number = 0, totalPlays: number = 0, recentRecords: ReactionRecord[] = []) {
    this.highScore = highScore;
    this.totalPlays = totalPlays;
    this.recentRecords = recentRecords;
  }
}

export const COLOR_PALETTE: ColorReactionColor[] = [
  new ColorReactionColor('红', '#F2789F'),
  new ColorReactionColor('蓝', '#6E9BF5'),
  new ColorReactionColor('绿', '#8BCB7A'),
  new ColorReactionColor('黄', '#F2C14E'),
  new ColorReactionColor('橙', '#F5A25D'),
  new ColorReactionColor('紫', '#B39DDB')
];
