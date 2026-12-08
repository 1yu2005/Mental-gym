import { getModuleTheme } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { ModuleType } from '../model/ModuleType';
import { Question } from '../model/Question';

@Component
export struct QuestionArea {
  @Prop moduleType: ModuleType = ModuleType.NUMBER;
  @Prop question: Question = new Question();
  @Prop poemMode: boolean = false;

  private getTheme() {
    return getModuleTheme(this.moduleType);
  }

  private getCardBackgroundColor(): string {
    if (this.moduleType === ModuleType.NUMBER) {
      return '#CCFFFFFF';
    }
    if (this.moduleType === ModuleType.POEM
      || this.moduleType === ModuleType.LOGIC || this.moduleType === ModuleType.RIDDLE) {
      return '#00000000';
    }
    return this.getTheme().cardBackgroundColor;
  }

  private getContentAlignment(): Alignment {
    if (this.moduleType === ModuleType.POEM) {
      return Alignment.Center;
    }
    return Alignment.Start;
  }

  build() {
    Stack({ alignContent: this.getContentAlignment() }) {
      Column({ space: 14 }) {
        Text(this.question.promptTitle)
          .fontSize(FontSizeTokens.BODY)
          .fontWeight(FontWeightTokens.MEDIUM)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor(this.getTheme().accentColor)
          .backgroundColor(this.getTheme().softAccentBackgroundColor)
          .borderRadius(14)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .border({
            width: 1.2,
            color: this.getTheme().softAccentBorderColor
          })
          .alignSelf(ItemAlign.Start)
          .lineHeight(LineHeightTokens.BODY)

        Text(this.question.prompt)
          .fontSize(FontSizeTokens.PAGE_TITLE)
          .fontWeight(FontWeightTokens.BOLD)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor('#000000')
          .textAlign(TextAlign.Start)
          .alignSelf(ItemAlign.Start)
          .lineHeight(LineHeightTokens.PAGE_TITLE)

        if (this.question.detailLines.length > 0) {
          Column({ space: 8 }) {
            ForEach(this.question.detailLines, (line: string) => {
              Text(line)
                .fontSize(FontSizeTokens.BODY_SMALL)
                .fontFamily(FontTokens.MONO_FONT)
                .fontColor('#4A4A4A')
                .textAlign(TextAlign.Start)
                .alignSelf(ItemAlign.Start)
                .lineHeight(LineHeightTokens.BODY_SMALL)
            }, (line: string) => line)
          }
          .alignSelf(ItemAlign.Start)
        }
      }
      .constraintSize({ maxWidth: '100%' })
      .padding({ left: 20, right: 20, top: 18, bottom: 18 })
    }
    .constraintSize({ maxWidth: '100%' })
    .width('100%')
    .alignSelf(ItemAlign.Center)
    .backgroundColor(this.getCardBackgroundColor())
    .borderRadius(24)
    .clip(true)
    .border({
      width: 1.2,
      color: this.getTheme().cardBorderColor
    })
    .shadow({
      radius: 10,
      color: this.getTheme().cardShadowColor,
      offsetX: 0,
      offsetY: 4
    })
  }
}
