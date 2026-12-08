import { VisualMemoryRound, VisualMemoryLevel, VisualMemoryDifficulty, VISUAL_MEMORY_DIFFICULTIES, getGridSizesByLevel } from '../model/VisualMemoryTypes';

export class VisualMemoryViewModel {
  generateRound(level: VisualMemoryLevel, roundIndex: number): VisualMemoryRound {
    const gridSizes: number[] = getGridSizesByLevel(level);
    const gridSize: number = this.pickRandom(gridSizes);
    const matched: VisualMemoryDifficulty[] = VISUAL_MEMORY_DIFFICULTIES.filter(
      (d: VisualMemoryDifficulty) => d.gridSize === gridSize
    );
    const base: VisualMemoryDifficulty = matched.length > 0 ? matched[0] : VISUAL_MEMORY_DIFFICULTIES[0];
    const totalCells: number = base.gridSize * base.gridSize;
    const targetCount: number = this.randomInt(
      base.minTargets,
      Math.min(base.maxTargets, totalCells - 1)
    );
    const targetCells: number[] = [];
    while (targetCells.length < targetCount) {
      const cell: number = Math.floor(Math.random() * totalCells);
      if (!targetCells.includes(cell)) {
        targetCells.push(cell);
      }
    }
    return new VisualMemoryRound(base.gridSize, targetCells, base.showDurationMs, base.gridGap, roundIndex);
  }

  isTarget(round: VisualMemoryRound, cellIndex: number): boolean {
    return round.targetCells.includes(cellIndex);
  }

  getDifficultyLabel(level: VisualMemoryLevel): string {
    if (level === VisualMemoryLevel.EASY) {
      return '简单 4×4';
    } else if (level === VisualMemoryLevel.HARD) {
      return '困难 7×7·8×8';
    } else {
      return '普通 5×5·6×6';
    }
  }

  parseDifficulty(value: string): VisualMemoryLevel {
    if (value === 'easy') {
      return VisualMemoryLevel.EASY;
    } else if (value === 'hard') {
      return VisualMemoryLevel.HARD;
    } else {
      return VisualMemoryLevel.NORMAL;
    }
  }

  createIndexArray(count: number): number[] {
    const result: number[] = [];
    for (let i = 0; i < count; i++) {
      result.push(i);
    }
    return result;
  }

  private pickRandom<T>(arr: T[]): T {
    return arr[Math.floor(Math.random() * arr.length)];
  }

  private randomInt(min: number, max: number): number {
    return min + Math.floor(Math.random() * (max - min + 1));
  }
}
