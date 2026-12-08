import { Context } from '@kit.AbilityKit';
import { getModuleMetaByType } from '../constants/AppConstants';
import { Question } from '../model/Question';
import { ModuleType } from '../model/ModuleType';
import { Level, getLevelLabel } from '../model/enums/Level';
import { ProgressRepository } from '../repository/ProgressRepository';
import { QuestionRepository } from '../repository/QuestionRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { QuestionRepositoryImpl } from '../repository/impl/QuestionRepositoryImpl';

export class QuizRouteParams {
  moduleType: ModuleType = ModuleType.NUMBER;
  level: Level = Level.LEVEL_1;
  questionId: string = '';
  fromFavorite: boolean = false;
}

export class QuizAnswerResult {
  isCorrect: boolean = false;
  title: string = '';
  content: string = '';

  constructor(isCorrect: boolean = false, title: string = '', content: string = '') {
    this.isCorrect = isCorrect;
    this.title = title;
    this.content = content;
  }
}

export class QuizViewModel {
  private readonly repository: QuestionRepository = new QuestionRepositoryImpl();
  private readonly progressRepository: ProgressRepository = new ProgressRepositoryImpl();
  private context: Context | undefined = undefined;
  private moduleType: ModuleType = ModuleType.NUMBER;
  private level: Level = Level.LEVEL_1;
  private questions: Question[] = [];
  private currentIndex: number = 0;
  private completedQuestionIds: string[] = [];

  async initialize(context: Context, params: QuizRouteParams): Promise<void> {
    this.context = context;
    this.moduleType = params.moduleType;
    this.level = params.level;
    this.questions = await this.repository.getQuestions(context, this.moduleType, this.level);
    this.completedQuestionIds = await this.progressRepository.getCompletedQuestionIds(context, this.moduleType, this.level);
    this.currentIndex = this.resolveStartIndex(params.questionId);
  }

  getModuleTitle(): string {
    return getModuleMetaByType(this.moduleType).title;
  }

  getLevelLabel(): string {
    return getLevelLabel(this.level);
  }

  getCurrentQuestion(): Question {
    return this.questions[this.currentIndex] ?? new Question();
  }

  getCurrentIndex(): number {
    return this.currentIndex + 1;
  }

  getTotalQuestions(): number {
    return this.questions.length;
  }

  isUnavailable(): boolean {
    return this.questions.length === 0;
  }

  isLastQuestion(): boolean {
    return this.currentIndex >= this.questions.length - 1;
  }

  async submitAnswer(optionKey: string): Promise<QuizAnswerResult> {
    const currentQuestion: Question = this.getCurrentQuestion();
    const isCorrect: boolean = currentQuestion.answerKey === optionKey;

    if (isCorrect) {
      if (this.context) {
        await this.progressRepository.markQuestionCompleted(this.context, this.moduleType, this.level, currentQuestion.id);
      }
      if (!this.completedQuestionIds.includes(currentQuestion.id)) {
        this.completedQuestionIds.push(currentQuestion.id);
      }
      return new QuizAnswerResult(true, '回答正确！', currentQuestion.explanation.content);
    }

    return new QuizAnswerResult(false, '再想想哦', '换个角度试试，答对后就能进入下一关。');
  }

  moveToNextQuestion(): boolean {
    const nextIndex: number = this.findNextSequentialIndex();
    if (nextIndex < 0) {
      return false;
    }

    this.currentIndex = nextIndex;
    return true;
  }

  private resolveStartIndex(questionId: string): number {
    if (questionId.length > 0) {
      const targetIndex: number = this.questions.findIndex((item: Question) => item.id === questionId);
      if (targetIndex >= 0) {
        return targetIndex;
      }
    }

    const nextIndex: number = this.findNextIncompleteIndex();
    return nextIndex >= 0 ? nextIndex : 0;
  }

  private findNextSequentialIndex(): number {
    const nextIndex: number = this.currentIndex + 1;
    if (nextIndex >= this.questions.length) {
      return -1;
    }

    return nextIndex;
  }

  private findNextIncompleteIndex(): number {
    for (let index = 0; index < this.questions.length; index++) {
      if (!this.completedQuestionIds.includes(this.questions[index].id)) {
        return index;
      }
    }

    return -1;
  }
}
