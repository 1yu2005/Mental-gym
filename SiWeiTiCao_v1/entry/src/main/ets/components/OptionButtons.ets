import { getModuleTheme, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { ModuleType } from '../model/ModuleType';
import { QuestionOption } from '../model/Question';

@Component
export struct OptionButtons {
  @Prop moduleType: ModuleType = ModuleType.NUMBER;
  @Prop questionId: string = '';
  @Prop options: QuestionOption[] = [];
  @Prop disabled: boolean = false;
  onSelect: (optionKey: string) => void = () => {};

  private getTheme(): ModuleThemePalette {
    return getModuleTheme(this.moduleType);
  }

  private getOptionKeyColor(): string {
    return this.disabled ? '#9AA7C2' : this.getTheme().accentColor;
  }

  private getOptionBackgroundColor(): string {
    if (this.moduleType === ModuleType.NUMBER) {
      return '#D9FFFFFF';
    }
    const base: string = this.getTheme().optionBackgroundColor;
    if (this.moduleType !== ModuleType.POEM
      && this.moduleType !== ModuleType.LOGIC && this.moduleType !== ModuleType.RIDDLE) {
      return base;
    }
    const alpha: number = Math.round(0.67 * 255);
    const alphaHex: string = (alpha < 16 ? `0${alpha.toString(16)}` : alpha.toString(16)).toUpperCase();
    return `#${alphaHex}${base.substring(base.length - 6)}`;
  }

  build() {
    Column({ space: 14 }) {
      ForEach(this.options, (item: QuestionOption) => {
        Button() {
          Row({ space: 12 }) {
            Text(item.key)
              .fontSize(FontSizeTokens.FUNCTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.MONO_FONT)
              .fontColor(this.getOptionKeyColor())
              .width(28)
              .lineHeight(LineHeightTokens.FUNCTION_TITLE)

            Text(item.content)
              .fontSize(this.moduleType === ModuleType.POEM ? FontSizeTokens.BODY_LARGE : FontSizeTokens.FUNCTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(this.moduleType === ModuleType.POEM ? FontTokens.POETIC_FONT : FontTokens.ROUNDED_FONT)
              .fontColor('#4A4A4A')
              .layoutWeight(1)
              .textAlign(TextAlign.Start)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .lineHeight(this.moduleType === ModuleType.POEM ? LineHeightTokens.BODY_LARGE : LineHeightTokens.FUNCTION_TITLE)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)
        }
        .type(ButtonType.Normal)
        .width('100%')
        .padding({ left: 18, right: 18, top: 16, bottom: 16 })
        .enabled(!this.disabled)
        .backgroundColor(this.getOptionBackgroundColor())
        .borderRadius(24)
        .border({
          width: 1.2,
          color: this.getTheme().optionBorderColor,
          radius: 15
        })
        .shadow({
          radius: 8,
          color: this.getTheme().optionShadowColor,
          offsetX: 0,
          offsetY: 4
        })
        .onClick(() => {
          this.onSelect(item.key);
        })
      }, (item: QuestionOption) => `${this.questionId}-${item.key}-${item.content}`)
    }
    .width('100%')
  }
}
