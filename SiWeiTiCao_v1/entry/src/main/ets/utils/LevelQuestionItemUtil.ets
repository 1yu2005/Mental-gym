import { Question } from '../model/Question';
import { LevelQuestionItem } from '../model/LevelQuestionItem';

export function buildLevelQuestionItems(questions: Question[], completedIds: string[]): LevelQuestionItem[] {
  return questions.map((question: Question, index: number) => {
    const completed: boolean = completedIds.includes(question.id);
    const unlocked: boolean = isQuestionUnlocked(questions, completedIds, index);
    return new LevelQuestionItem(question.id, index + 1, completed, unlocked);
  });
}

function isQuestionUnlocked(questions: Question[], completedIds: string[], index: number): boolean {
  if (index <= 0) {
    return true;
  }

  if (completedIds.includes(questions[index].id)) {
    return true;
  }

  return completedIds.includes(questions[index - 1].id);
}
