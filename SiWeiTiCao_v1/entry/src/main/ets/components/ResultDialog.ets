import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';

@Component
export struct ResultDialog {
  @Prop visible: boolean = false;
  @Prop isCorrect: boolean = false;
  @Prop title: string = '';
  @Prop content: string = '';
  @Prop accentColor: string = '#6F8FEA';
  @Prop primaryButtonText: string = '确定';
  @Prop secondaryButtonText: string = '';
  onPrimaryAction: () => void = () => {};
  onClose: () => void = () => {};

  build() {
    if (this.visible) {
      Column() {
        Column({ space: 18 }) {
          Text(this.title)
            .fontSize(FontSizeTokens.MODULE_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(this.isCorrect ? this.accentColor : '#D14343')
            .width('100%')
            .textAlign(TextAlign.Start)
            .lineHeight(LineHeightTokens.MODULE_TITLE)

          Text(this.content)
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_PRIMARY)
            .width('100%')
            .textAlign(TextAlign.Start)
            .lineHeight(LineHeightTokens.BODY)

          Row({ space: 12 }) {
            if (!this.isCorrect || this.secondaryButtonText.length > 0) {
              Button(this.secondaryButtonText.length > 0 ? this.secondaryButtonText : '继续作答')
                .type(ButtonType.Normal)
                .layoutWeight(1)
                .backgroundColor(!this.isCorrect ? '#FFF4F0' : '#FFFFFF')
                .fontColor(!this.isCorrect ? '#D14343' : '#333333')
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .borderRadius(24)
                .border({
                  width: 1.2,
                  color: !this.isCorrect ? '#F3D8D5' : '#1F1F1F'
                })
                .onClick(() => {
                  this.onClose();
                })
            }

            Button(this.primaryButtonText)
              .type(ButtonType.Capsule)
              .layoutWeight(1)
              .backgroundColor(this.isCorrect ? this.accentColor : '#6F7B8F')
              .fontColor('#5B3A00')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .borderRadius(24)
              .border({
                width: 1.2,
                color: '#1F1F1F'
              })
              .onClick(() => {
                this.onPrimaryAction();
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(22)
        .backgroundColor('#FFFBF6')
        .borderRadius(24)
        .border({
          width: 1.2,
          color: '#1F1F1F'
        })
        .shadow({
          radius: 14,
          color: '#1C7285A6',
          offsetX: 0,
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
      .padding(20)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#8C000000')
    }
  }
}
