export class VisualMemoryDifficulty {
  gridSize: number = 4;
  minTargets: number = 4;
  maxTargets: number = 5;
  showDurationMs: number = 3500;
  gridGap: number = 6;

  constructor(gridSize: number = 4, minTargets: number = 4, maxTargets: number = 5, showDurationMs: number = 3500, gridGap: number = 6) {
    this.gridSize = gridSize;
    this.minTargets = minTargets;
    this.maxTargets = maxTargets;
    this.showDurationMs = showDurationMs;
    this.gridGap = gridGap;
  }
}

export enum VisualMemoryLevel {
  EASY = 'easy',
  NORMAL = 'normal',
  HARD = 'hard'
}

export function getGridSizesByLevel(level: VisualMemoryLevel): number[] {
  if (level === VisualMemoryLevel.EASY) {
    return [4];
  } else if (level === VisualMemoryLevel.HARD) {
    return [7, 8];
  } else {
    return [5, 6];
  }
}

export const VISUAL_MEMORY_DIFFICULTIES: VisualMemoryDifficulty[] = [
  new VisualMemoryDifficulty(4, 4, 5, 3500, 6),
  new VisualMemoryDifficulty(5, 5, 7, 3200, 6),
  new VisualMemoryDifficulty(6, 6, 9, 3000, 5),
  new VisualMemoryDifficulty(7, 7, 10, 2600, 4),
  new VisualMemoryDifficulty(8, 8, 12, 4500, 4)
];

export class VisualMemoryRound {
  gridSize: number = 4;
  targetCells: number[] = [];
  showDurationMs: number = 3500;
  gridGap: number = 6;
  roundIndex: number = 1;

  constructor(gridSize: number = 4, targetCells: number[] = [], showDurationMs: number = 3500, gridGap: number = 6, roundIndex: number = 1) {
    this.gridSize = gridSize;
    this.targetCells = targetCells;
    this.showDurationMs = showDurationMs;
    this.gridGap = gridGap;
    this.roundIndex = roundIndex;
  }
}

export class VisualMemoryRecord {
  id: number = 0;
  date: string = '';
  score: number = 0;
  rounds: number = 0;

  constructor(id: number = 0, date: string = '', score: number = 0, rounds: number = 0) {
    this.id = id;
    this.date = date;
    this.score = score;
    this.rounds = rounds;
  }
}

export class VisualMemoryStats {
  highScore: number = 0;
  bestRound: number = 0;
  totalPlays: number = 0;
  recentRecords: VisualMemoryRecord[] = [];

  constructor(highScore: number = 0, bestRound: number = 0, totalPlays: number = 0, recentRecords: VisualMemoryRecord[] = []) {
    this.highScore = highScore;
    this.bestRound = bestRound;
    this.totalPlays = totalPlays;
    this.recentRecords = recentRecords;
  }
}
