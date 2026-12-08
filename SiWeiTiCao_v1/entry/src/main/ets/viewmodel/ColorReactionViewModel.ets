import {
  ReactionMode,
  ColorReactionColor,
  ColorReactionQuestion,
  COLOR_PALETTE
} from '../model/ColorReactionTypes';

export class ColorReactionViewModel {
  generateQuestion(): ColorReactionQuestion {
    const wordColor: ColorReactionColor = this.pickRandom(COLOR_PALETTE);
    const displayPool: ColorReactionColor[] = COLOR_PALETTE.filter(
      (c: ColorReactionColor) => c.name !== wordColor.name
    );
    const displayColor: ColorReactionColor = this.pickRandom(displayPool);

    const modes: ReactionMode[] = [
      ReactionMode.TEXT_COLOR,
      ReactionMode.WORD_MEANING,
      ReactionMode.BACKGROUND_COLOR
    ];
    const mode: ReactionMode = modes[Math.floor(Math.random() * modes.length)];

    let bgColor: ColorReactionColor = new ColorReactionColor();
    if (mode === ReactionMode.BACKGROUND_COLOR) {
      const bgPool: ColorReactionColor[] = COLOR_PALETTE.filter(
        (c: ColorReactionColor) => c.name !== displayColor.name && c.name !== wordColor.name
      );
      bgColor = this.pickRandom(bgPool);
    }

    let correctAnswer: string = '';
    switch (mode) {
      case ReactionMode.TEXT_COLOR:
        correctAnswer = displayColor.name;
        break;
      case ReactionMode.WORD_MEANING:
        correctAnswer = wordColor.name;
        break;
      case ReactionMode.BACKGROUND_COLOR:
        correctAnswer = bgColor.name;
        break;
      default:
        break;
    }

    const others: ColorReactionColor[] = COLOR_PALETTE.filter(
      (c: ColorReactionColor) => c.name !== correctAnswer
    );
    const shuffledOthers: ColorReactionColor[] = this.shuffle(others);
    const options: string[] = this.shuffle([correctAnswer, shuffledOthers[0].name, shuffledOthers[1].name]);

    return new ColorReactionQuestion(
      wordColor.name,
      displayColor.value,
      correctAnswer,
      options,
      mode,
      bgColor.value
    );
  }

  checkAnswer(question: ColorReactionQuestion, selectedName: string): boolean {
    return selectedName === question.correctAnswer;
  }

  getModeText(mode: ReactionMode): string {
    switch (mode) {
      case ReactionMode.TEXT_COLOR:
        return '请选择：文字颜色';
      case ReactionMode.WORD_MEANING:
        return '请选择：文字含义';
      case ReactionMode.BACKGROUND_COLOR:
        return '请选择：背景颜色';
      default:
        return '请选择：文字颜色';
    }
  }

  getColorValueByName(name: string): string {
    for (const c of COLOR_PALETTE) {
      if (c.name === name) {
        return c.value;
      }
    }
    return '#999999';
  }

  private pickRandom<T>(arr: T[]): T {
    return arr[Math.floor(Math.random() * arr.length)];
  }

  private shuffle<T>(arr: T[]): T[] {
    const result: T[] = arr.slice();
    for (let i = result.length - 1; i > 0; i--) {
      const j: number = Math.floor(Math.random() * (i + 1));
      const temp: T = result[i];
      result[i] = result[j];
      result[j] = temp;
    }
    return result;
  }
}
