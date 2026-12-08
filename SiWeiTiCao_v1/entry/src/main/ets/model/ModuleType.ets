export enum ModuleType {
  NUMBER = 'number',
  POEM = 'poem',
  LOGIC = 'logic',
  RIDDLE = 'riddle',
  WHIMSY = 'whimsy'
}

export class ModuleMeta {
  type: ModuleType = ModuleType.NUMBER;
  title: string = '';
  subtitle: string = '';
  totalQuestions: number = 0;
  accentColor: string = '';
  icon: string = '';

  constructor(
    type: ModuleType = ModuleType.NUMBER,
    title: string = '',
    subtitle: string = '',
    totalQuestions: number = 0,
    accentColor: string = '',
    icon: string = ''
  ) {
    this.type = type;
    this.title = title;
    this.subtitle = subtitle;
    this.totalQuestions = totalQuestions;
    this.accentColor = accentColor;
    this.icon = icon;
  }
}
