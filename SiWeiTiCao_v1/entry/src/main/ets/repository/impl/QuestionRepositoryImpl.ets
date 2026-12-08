import { Context } from '@kit.AbilityKit';
import { QuestionRepository } from '../QuestionRepository';
import { Question, QuestionExplanation, QuestionOption } from '../../model/Question';
import { ModuleType } from '../../model/ModuleType';
import { Level } from '../../model/enums/Level';
import { readRawFileAsString } from '../../utils/RawFileUtil';

class RawQuestionFile {
  module: string = '';
  level: number = 1;
  levelName: string = '';
  totalQuestions: number = 0;
  questions: object[] = [];
}

class RawNumberQuestion {
  id: string = '';
  displaySequence: string = '';
  options: number[] = [];
  correctIndex: number = 0;
  explanation: string = '';
}

class RawPoemQuestion {
  id: string = '';
  scenario: string = '';
  options: string[] = [];
  correctIndex: number = 0;
  title: string = '';
  author: string = '';
  dynasty: string = '';
  fullPoem: string = '';
  appreciation: string = '';
}

class RawLogicQuestion {
  id: string = '';
  scenario: string = '';
  options: string[] = [];
  correctIndex: number = 0;
  explanation: string = '';
  objects: string[] = [];
  attributes: string[] = [];
  conditions: string[] = [];
}

class RawRiddleQuestion {
  id: string = '';
  question: string = '';
  options: string[] = [];
  correctIndex: number = 0;
  explanation: string = '';
}

export class QuestionRepositoryImpl implements QuestionRepository {
  async getQuestions(context: Context, moduleType: ModuleType, level: Level): Promise<Question[]> {
    const filePath: string = `questions/${moduleType}/level${level}.json`;
    const content: string = readRawFileAsString(context, filePath, 'QuestionRepository');

    if (content.length === 0) {
      console.warn(`[QuestionRepository] 题库文件内容为空: ${filePath}`);
      return [];
    }

    let rawFile: RawQuestionFile;
    try {
      rawFile = JSON.parse(content) as RawQuestionFile;
    } catch (error) {
      console.warn(`[QuestionRepository] 题库 JSON 解析失败: ${filePath}，${(error as Error).message ?? '未知错误'}`);
      return [];
    }

    if (!rawFile || !Array.isArray(rawFile.questions)) {
      console.warn(`[QuestionRepository] 题库结构异常，questions 非数组: ${filePath}`);
      return [];
    }

    return this.mapQuestions(moduleType, level, rawFile);
  }

  private validateRawQuestion(id: string, optionsLen: number, correctIndex: number, explanation: string): boolean {
    if (!id || typeof id !== 'string') {
      console.warn(`[QuestionRepository] 题目校验失败: questionId 不存在或非字符串 (id=${id})`);
      return false;
    }
    if (optionsLen < 2) {
      console.warn(`[QuestionRepository] 题目校验失败: options 长度不足2 (id=${id})`);
      return false;
    }
    if (typeof correctIndex !== 'number' || correctIndex < 0 || correctIndex >= optionsLen) {
      console.warn(`[QuestionRepository] 题目校验失败: correctIndex 越界 (id=${id}, correctIndex=${correctIndex})`);
      return false;
    }
    if (typeof explanation !== 'string') {
      console.warn(`[QuestionRepository] 题目校验失败: explanation 非字符串 (id=${id})`);
      return false;
    }
    return true;
  }

  private mapQuestions(moduleType: ModuleType, level: Level, rawFile: RawQuestionFile): Question[] {
    const result: Question[] = [];

    switch (moduleType) {
      case ModuleType.NUMBER:
        for (const raw of rawFile.questions) {
          const item: RawNumberQuestion = raw as RawNumberQuestion;
          if (!this.validateRawQuestion(item.id, item.options.length, item.correctIndex, item.explanation)) {
            continue;
          }
          result.push(this.mapNumberQuestion(item, level));
        }
        break;
      case ModuleType.POEM:
        for (const raw of rawFile.questions) {
          const item: RawPoemQuestion = raw as RawPoemQuestion;
          if (!this.validateRawQuestion(item.id, item.options.length, item.correctIndex, item.appreciation ?? '')) {
            continue;
          }
          result.push(this.mapPoemQuestion(item, level));
        }
        break;
      case ModuleType.LOGIC:
        for (const raw of rawFile.questions) {
          const item: RawLogicQuestion = raw as RawLogicQuestion;
          if (!this.validateRawQuestion(item.id, item.options.length, item.correctIndex, item.explanation)) {
            continue;
          }
          result.push(this.mapLogicQuestion(item, level));
        }
        break;
      case ModuleType.RIDDLE:
        for (const raw of rawFile.questions) {
          const item: RawRiddleQuestion = raw as RawRiddleQuestion;
          if (!this.validateRawQuestion(item.id, item.options.length, item.correctIndex, item.explanation)) {
            continue;
          }
          result.push(this.mapRiddleQuestion(item, level));
        }
        break;
      default:
        break;
    }

    return result;
  }

  private mapNumberQuestion(item: RawNumberQuestion, level: Level): Question {
    const options: QuestionOption[] = item.options.map((option: number, index: number) => {
      return new QuestionOption(this.buildOptionKey(index), `${option}`);
    });

    return new Question(
      item.id,
      ModuleType.NUMBER,
      level,
      '数字侦探',
      item.displaySequence,
      [],
      options,
      this.buildOptionKey(item.correctIndex),
      new QuestionExplanation(item.explanation)
    );
  }

  private mapPoemQuestion(item: RawPoemQuestion, level: Level): Question {
    const options: QuestionOption[] = item.options.map((option: string, index: number) => {
      return new QuestionOption(this.buildOptionKey(index), option);
    });

    const explanationContent: string =
      `《${item.title}》· ${item.author}（${item.dynasty}）\n${item.fullPoem}\n\n${item.appreciation}`;

    return new Question(
      item.id,
      ModuleType.POEM,
      level,
      '诗画对韵',
      item.scenario,
      [],
      options,
      this.buildOptionKey(item.correctIndex),
      new QuestionExplanation(explanationContent)
    );
  }

  private mapLogicQuestion(item: RawLogicQuestion, level: Level): Question {
    const options: QuestionOption[] = item.options.map((option: string, index: number) => {
      return new QuestionOption(this.buildOptionKey(index), option);
    });

    const detailLines: string[] = [
      `对象：${item.objects.join('、')}`,
      `属性：${item.attributes.join('、')}`,
      `条件：${item.conditions.join('；')}`
    ];

    return new Question(
      item.id,
      ModuleType.LOGIC,
      level,
      '逻辑谜题',
      item.scenario,
      detailLines,
      options,
      this.buildOptionKey(item.correctIndex),
      new QuestionExplanation(item.explanation)
    );
  }

  private mapRiddleQuestion(item: RawRiddleQuestion, level: Level): Question {
    const options: QuestionOption[] = item.options.map((option: string, index: number) => {
      return new QuestionOption(this.buildOptionKey(index), option);
    });

    return new Question(
      item.id,
      ModuleType.RIDDLE,
      level,
      '脑筋急转弯',
      item.question,
      [],
      options,
      this.buildOptionKey(item.correctIndex),
      new QuestionExplanation(item.explanation)
    );
  }

  private buildOptionKey(index: number): string {
    const optionKeys: string[] = ['A', 'B', 'C', 'D'];
    return optionKeys[index] ?? '';
  }
}
