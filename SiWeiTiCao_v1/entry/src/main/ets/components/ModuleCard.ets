import { getModuleTheme, getModuleIconResource, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { ModuleType } from '../model/ModuleType';

@Component
export struct ModuleCard {
  @Prop moduleType: ModuleType = ModuleType.NUMBER;
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop totalQuestions: number = 0;
  @Prop completedCount: number = 0;
  @Prop showTrainButton: boolean = true;
  onCardClick: () => void = () => {};

  private getTheme(): ModuleThemePalette {
    return getModuleTheme(this.moduleType);
  }

  build() {
    Row({ space: 12 }) {
      Stack() {
        Image(getModuleIconResource(this.moduleType))
          .width(26)
          .height(26)
          .fillColor(this.getTheme().accentColor)
          .objectFit(ImageFit.Contain)
      }
      .width(46)
      .height(46)
      .borderRadius(16)
      .backgroundColor(this.getTheme().softAccentBackgroundColor)
      .border({ width: 1.2, color: '#1F1F1F', radius: 16 })

      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(FontSizeTokens.MODULE_TITLE)
          .fontWeight(FontWeightTokens.MEDIUM)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor(SemanticColorTokens.TEXT_PRIMARY)
          .lineHeight(LineHeightTokens.MODULE_TITLE)
          .width('100%')
          .textAlign(TextAlign.Start)

        if (this.showTrainButton) {
          Text(`${this.subtitle} · ${this.totalQuestions}关`)
            .fontSize(FontSizeTokens.BODY_SMALL)
            .fontWeight(FontWeightTokens.REGULAR)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_SECONDARY)
            .lineHeight(LineHeightTokens.BODY_SMALL)
            .width('100%')
            .textAlign(TextAlign.Start)
        } else {
          Text(this.subtitle)
            .fontSize(FontSizeTokens.CAPTION)
            .fontWeight(FontWeightTokens.REGULAR)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_TERTIARY)
            .lineHeight(LineHeightTokens.CAPTION)
            .width('100%')
            .textAlign(TextAlign.Start)
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 6 }) {
        Text('›')
          .fontSize(FontSizeTokens.ARROW_SIZE)
          .fontWeight(FontWeightTokens.REGULAR)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor(SemanticColorTokens.TEXT_TERTIARY)
          .alignSelf(ItemAlign.End)
      }
    }
    .width('100%')
    .height(94)
    .alignItems(VerticalAlign.Center)
    .padding(16)
    .backgroundColor(this.getTheme().cardBackgroundColor)
    .borderRadius(LayoutTokens.CARD_RADIUS)
    .border({ width: 1.2, color: '#1F1F1F', radius: LayoutTokens.CARD_RADIUS })
    .shadow({
      radius: 10,
      color: this.getTheme().cardLightShadowColor,
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      this.onCardClick();
    })
  }
}
