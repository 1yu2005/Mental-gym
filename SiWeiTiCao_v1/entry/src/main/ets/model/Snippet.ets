export class SnippetExtendedReading {
  summary: string = '';
  keyInsight: string = '';
  reflectionQuestion: string = '';

  constructor(
    summary: string = '',
    keyInsight: string = '',
    reflectionQuestion: string = ''
  ) {
    this.summary = summary;
    this.keyInsight = keyInsight;
    this.reflectionQuestion = reflectionQuestion;
  }
}

export class Snippet {
  id: string = '';
  category: string = '';
  content: string = '';
  source: string = '';
  thoughtPrompt: string = '';
  extendedReading: SnippetExtendedReading = new SnippetExtendedReading();

  constructor(
    id: string = '',
    category: string = '',
    content: string = '',
    source: string = '',
    thoughtPrompt: string = '',
    extendedReading: SnippetExtendedReading = new SnippetExtendedReading()
  ) {
    this.id = id;
    this.category = category;
    this.content = content;
    this.source = source;
    this.thoughtPrompt = thoughtPrompt;
    this.extendedReading = extendedReading;
  }
}
