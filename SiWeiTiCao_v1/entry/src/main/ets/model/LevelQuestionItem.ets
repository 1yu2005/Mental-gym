export class LevelQuestionItem {
  questionId: string = '';
  order: number = 1;
  completed: boolean = false;
  unlocked: boolean = false;

  constructor(
    questionId: string = '',
    order: number = 1,
    completed: boolean = false,
    unlocked: boolean = false
  ) {
    this.questionId = questionId;
    this.order = order;
    this.completed = completed;
    this.unlocked = unlocked;
  }
}
