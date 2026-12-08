import { ArithmeticDifficulty, ArithmeticQuestion } from '../model/QuickArithmeticTypes';

export class QuickArithmeticViewModel {
  generateQuestion(level: ArithmeticDifficulty): ArithmeticQuestion {
    if (level === ArithmeticDifficulty.EASY) {
      return this.generateEasyQuestion();
    } else if (level === ArithmeticDifficulty.HARD) {
      return this.generateHardQuestion();
    } else {
      return this.generateNormalQuestion();
    }
  }

  private generateEasyQuestion(): ArithmeticQuestion {
    if (Math.random() < 0.5) {
      const a: number = this.randomInt(1, 19);
      const b: number = this.randomInt(1, 20 - a);
      return new ArithmeticQuestion(`${a} + ${b}`, a + b, ArithmeticDifficulty.EASY);
    }
    const a: number = this.randomInt(1, 20);
    const b: number = this.randomInt(1, 20);
    const maxV: number = Math.max(a, b);
    const minV: number = Math.min(a, b);
    return new ArithmeticQuestion(`${maxV} - ${minV}`, maxV - minV, ArithmeticDifficulty.EASY);
  }

  private generateNormalQuestion(): ArithmeticQuestion {
    const op: number = this.randomInt(0, 3);
    if (op === 2) {
      const divisor: number = this.randomInt(2, 12);
      const quotient: number = this.randomInt(2, 12);
      const dividend: number = divisor * quotient;
      return new ArithmeticQuestion(`${dividend} ÷ ${divisor}`, quotient, ArithmeticDifficulty.NORMAL);
    }
    if (op === 3) {
      const a: number = this.randomInt(2, 12);
      const b: number = this.randomInt(2, 12);
      return new ArithmeticQuestion(`${a} × ${b}`, a * b, ArithmeticDifficulty.NORMAL);
    }
    const a: number = this.randomInt(11, 99);
    const b: number = this.randomInt(1, 99);
    if (op === 1) {
      const maxV: number = Math.max(a, b);
      const minV: number = Math.min(a, b);
      return new ArithmeticQuestion(`${maxV} - ${minV}`, maxV - minV, ArithmeticDifficulty.NORMAL);
    }
    return new ArithmeticQuestion(`${a} + ${b}`, a + b, ArithmeticDifficulty.NORMAL);
  }

  private generateHardQuestion(): ArithmeticQuestion {
    if (Math.random() < 0.5) {
      const first: number = this.randomInt(1, 20);
      const second: number = this.randomInt(2, 9);
      const third: number = this.randomInt(1, 20);
      if (Math.random() < 0.5) {
        return new ArithmeticQuestion(`${first} + ${second} × ${third}`,
          first + second * third, ArithmeticDifficulty.HARD);
      }
      return new ArithmeticQuestion(`(${first} + ${second}) × ${third}`,
        (first + second) * third, ArithmeticDifficulty.HARD);
    }
    const a: number = this.randomInt(11, 999);
    const b: number = this.randomInt(11, 999);
    if (Math.random() < 0.5) {
      return new ArithmeticQuestion(`${a} + ${b}`, a + b, ArithmeticDifficulty.HARD);
    }
    const maxV: number = Math.max(a, b);
    const minV: number = Math.min(a, b);
    return new ArithmeticQuestion(`${maxV} - ${minV}`, maxV - minV, ArithmeticDifficulty.HARD);
  }

  checkAnswer(question: ArithmeticQuestion, inputText: string): boolean {
    const trimmed: string = inputText.trim();
    if (trimmed.length === 0) {
      return false;
    }
    const parsed: number = Number(trimmed);
    if (Number.isNaN(parsed)) {
      return false;
    }
    return parsed === question.answer;
  }

  getModeText(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '基础加减';
    } else if (level === ArithmeticDifficulty.HARD) {
      return '混合运算';
    } else {
      return '四则运算';
    }
  }

  getDifficultyLabel(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '简单 · 基础加减';
    } else if (level === ArithmeticDifficulty.HARD) {
      return '困难 · 混合运算';
    } else {
      return '普通 · 四则运算';
    }
  }

  getKeyPadMaxLength(level: ArithmeticDifficulty): number {
    if (level === ArithmeticDifficulty.EASY) {
      return 3;
    } else if (level === ArithmeticDifficulty.HARD) {
      return 5;
    } else {
      return 4;
    }
  }

  parseDifficulty(value: string): ArithmeticDifficulty {
    if (value === 'easy') {
      return ArithmeticDifficulty.EASY;
    } else if (value === 'hard') {
      return ArithmeticDifficulty.HARD;
    } else {
      return ArithmeticDifficulty.NORMAL;
    }
  }

  isDigitKey(key: string): boolean {
    return key === '0' || key === '1' || key === '2' || key === '3' || key === '4' ||
      key === '5' || key === '6' || key === '7' || key === '8' || key === '9';
  }

  private randomInt(min: number, max: number): number {
    return min + Math.floor(Math.random() * (max - min + 1));
  }
}
