import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { LayoutTokens } from '../constants/LayoutTokens';

@Component
export struct ModuleGridCard {
  @Prop title: string = '';
  @Prop badge: string = '';
  @Prop badgeColor: string = '#2E7D4F';
  @Prop badgeBgColor: string = '#E4F5E8';
  imageRes: Resource = $r('app.media.module_number');
  onCardClick: () => void = () => {};

  build() {
    Column() {
      Stack() {
        Image(this.imageRes)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .borderRadius({ topLeft: LayoutTokens.GRID_CARD_RADIUS, topRight: LayoutTokens.GRID_CARD_RADIUS, bottomLeft: 0, bottomRight: 0 })
      }
      .width('100%')
      .height('55%')
      .clip(true)

      Row() {
        Column({ space: 4 }) {
          if (this.badge.length > 0) {
            Text(this.badge)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.MEDIUM)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(this.badgeColor)
              .backgroundColor(this.badgeBgColor)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .borderRadius(8)
              .maxLines(1)
          }

          Text(this.title)
            .fontSize(FontSizeTokens.FUNCTION_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.FUNCTION_TITLE)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
            .textAlign(TextAlign.Start)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Stack() {
          Image($r('app.media.ic_play'))
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .fillColor(this.badgeColor)
        }
        .width(34)
        .height(34)
        .borderRadius(17)
        .backgroundColor(this.badgeBgColor)
        .alignContent(Alignment.Center)
        .margin({ left: 8 })
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(VerticalAlign.Center)
      .padding({ left: 12, right: 12, top: 7, bottom: 8 })
    }
    .width('100%')
    .aspectRatio(1.06)
    .backgroundColor(SemanticColorTokens.WHITE)
    .borderRadius(LayoutTokens.GRID_CARD_RADIUS)
    .border({ width: 1.2, color: '#1F1F1F', radius: LayoutTokens.GRID_CARD_RADIUS })
    .shadow({ radius: 10, color: '#1A000000', offsetX: 0, offsetY: 4 })
    .clip(true)
    .onClick(() => this.onCardClick())
  }
}
