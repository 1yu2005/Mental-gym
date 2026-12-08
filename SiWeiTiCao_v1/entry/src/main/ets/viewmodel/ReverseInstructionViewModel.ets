import { ReverseQuestion, ReverseQuestionType, ReverseBlock, ReverseInstructionLevel,
  ReverseInstructionDifficulty, getDifficultyByLevel, REVERSE_BLOCK_COLORS, REVERSE_BLOCK_LABELS } from '../model/ReverseInstructionTypes';

export class ReverseInstructionViewModel {
  readonly CORRECT_POINT: number = 15;
  readonly WRONG_POINT: number = -10;
  readonly MAX_STREAK: number = 3;

  /** 生成一题：按难度决定类型比例/干扰，文本与正确目标语义对应 */
  generateQuestion(level: ReverseInstructionLevel, index: number): ReverseQuestion {
    const diff: ReverseInstructionDifficulty = getDifficultyByLevel(level);
    const q: ReverseQuestion = new ReverseQuestion();
    q.index = index;

    const isPosition: boolean = Math.random() < diff.positionRatio;
    if (isPosition) {
      q.type = ReverseQuestionType.POSITION;
      const pos: string = this.pick(['top-left', 'top-right', 'bottom-left', 'bottom-right']);
      q.targetPosition = pos;
      q.text = '点击' + this.positionText(pos) + '方块';
    } else {
      const colorIdx: number = Math.floor(Math.random() * 4);
      const negative: boolean = Math.random() < 0.5;
      q.targetColor = colorIdx;
      q.type = negative ? ReverseQuestionType.COLOR_NEGATIVE : ReverseQuestionType.COLOR_POSITIVE;
      q.text = (negative ? '不要点击' : '点击') + REVERSE_BLOCK_LABELS[colorIdx];
    }

    // 颜色干扰：按概率把指令文字染色
    if (Math.random() < diff.interferenceRatio) {
      q.displayColor = this.pickInterferenceColor(diff.hardBias, q);
    }
    return q;
  }

  /** 反向判定：点击方块是否命中（返回 true=答对） */
  judge(q: ReverseQuestion, blocks: ReverseBlock[], clickedIndex: number): boolean {
    const block: ReverseBlock = blocks[clickedIndex];
    if (q.type === ReverseQuestionType.POSITION) {
      return block.position === this.oppositePosition(q.targetPosition);
    }
    if (q.type === ReverseQuestionType.COLOR_NEGATIVE) {
      return block.colorIndex === q.targetColor; // 不要点X → 反向=点X
    }
    return block.colorIndex !== q.targetColor; // 点击X → 反向=点非X
  }

  /** 方位取反 */
  oppositePosition(p: string): string {
    if (p === 'top-left') { return 'bottom-right'; }
    if (p === 'top-right') { return 'bottom-left'; }
    if (p === 'bottom-left') { return 'top-right'; }
    return 'top-left'; // bottom-right
  }

  /** 干扰色：普通档随机取马卡龙色/灰；困难档偏向与目标色一致（更强的 Stroop） */
  private pickInterferenceColor(hardBias: boolean, q: ReverseQuestion): string {
    const gray: string = '#9E9E9E';
    const colors: string[] = REVERSE_BLOCK_COLORS.concat(gray);
    if (hardBias && (q.type === ReverseQuestionType.COLOR_POSITIVE || q.type === ReverseQuestionType.COLOR_NEGATIVE)
      && Math.random() < 0.6) {
      return REVERSE_BLOCK_COLORS[q.targetColor]; // 与语义目标同色，制造最强干扰
    }
    return this.pick(colors);
  }

  private positionText(p: string): string {
    const map: string[] = ['左上', '右上', '左下', '右下'];
    const keys: string[] = ['top-left', 'top-right', 'bottom-left', 'bottom-right'];
    const i: number = keys.indexOf(p);
    return i >= 0 ? map[i] : '';
  }

  private pick<T>(arr: T[]): T {
    return arr[Math.floor(Math.random() * arr.length)];
  }
}
