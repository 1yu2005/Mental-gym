import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';

const DIALOG_TITLE_COLOR: string = '#2B2B2B';
const DIALOG_TEXT_COLOR: string = '#2F2F2F';
const DIALOG_CARD_BG: string = '#FFFDF9';
const DIALOG_GHOST_TEXT_COLOR: string = '#2B2B2B';
const DIALOG_PRIMARY_BG: string = '#73A0F0';

class GuideItem {
  name: string = '';
  desc: string = '';

  constructor(name: string = '', desc: string = '') {
    this.name = name;
    this.desc = desc;
  }
}

const CORE_GUIDE_ITEMS: GuideItem[] = [
  new GuideItem('数字侦探', '像名侦探一样，从数字与数列中揪出隐藏规律。'),
  new GuideItem('诗画对韵', '一句诗词配一处意境，品味古典之美。'),
  new GuideItem('逻辑谜题', '抽丝剥茧、层层推理，找出唯一真相。'),
  new GuideItem('脑筋急转弯', '换个角度看世界，答案常在意料之外。')
];

const EXTRA_GUIDE_ITEMS: GuideItem[] = [
  new GuideItem('色彩反应', '60 秒限时反应挑战，玩法详情见色彩反应玩法介绍页。'),
  new GuideItem('速算挑战', '60 秒心算竞速，玩法详情见速算挑战玩法介绍页。'),
  new GuideItem('视觉记忆', '空间记忆大考验，玩法详情见视觉记忆玩法介绍页。'),
  new GuideItem('指令反着来', '反着来的逆向思维游戏，玩法详情见指令反着来玩法介绍页。'),
  new GuideItem('奇思妙想铺', '脑洞问答阅读角，随点随看，轻松一刻。')
];

@CustomDialog
struct BeginnerGuideDialog {
  controller: CustomDialogController;
  onStartTraining: () => void = () => {};
  onDismissPermanently: () => void = () => {};
  @State dialogVisibility: Visibility = Visibility.Visible;

  @Builder
  GuideItemBuilder(item: GuideItem) {
    Column({ space: 2 }) {
      Text(item.name)
        .fontSize(FontSizeTokens.BODY_LARGE)
        .fontWeight(FontWeightTokens.BOLD)
        .fontFamily(FontTokens.ROUNDED_FONT)
        .fontColor(DIALOG_TITLE_COLOR)
        .lineHeight(LineHeightTokens.BODY_LARGE)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Text(item.desc)
        .fontSize(FontSizeTokens.BODY_SMALL)
        .fontFamily(FontTokens.ROUNDED_FONT)
        .fontColor(DIALOG_TEXT_COLOR)
        .lineHeight(LineHeightTokens.BODY_SMALL)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ top: 6, bottom: 6, left: 10, right: 10 })
    .borderRadius(12)
    .backgroundColor('#80FFFFFF')
  }

  build() {
    Stack() {
      Image($rawfile('background_picture/xinshouzhinan.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Column() {
        Scroll() {
          Column({ space: 14 }) {
            Text('欢迎来到脑力健身房')
              .fontSize(FontSizeTokens.MODULE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TITLE_COLOR)
              .lineHeight(LineHeightTokens.MODULE_TITLE)
              .textAlign(TextAlign.Center)
              .width('100%')

            Text('每天几分钟，让大脑动起来')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TEXT_COLOR)
              .lineHeight(LineHeightTokens.BODY)
              .textAlign(TextAlign.Center)
              .width('100%')

            Text('无需联网，随开随练，碎片时间也能轻松健脑')
              .fontSize(FontSizeTokens.BODY_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TEXT_COLOR)
              .lineHeight(LineHeightTokens.BODY_SMALL)
              .textAlign(TextAlign.Center)
              .width('100%')

            Divider()
              .color('#F0EDE6')
              .width('40%')
              .margin({ top: 4, bottom: 4 })

            Column({ space: 10 }) {
              ForEach(CORE_GUIDE_ITEMS, (item: GuideItem) => {
                this.GuideItemBuilder(item)
              }, (item: GuideItem, index: number) => `core-${index}`)

              Divider()
                .color('#F0EDE6')
                .width('30%')
                .margin({ top: 2, bottom: 2 })

              ForEach(EXTRA_GUIDE_ITEMS, (item: GuideItem) => {
                this.GuideItemBuilder(item)
              }, (item: GuideItem, index: number) => `extra-${index}`)
            }
            .width('100%')

            Text('答对即通关，答错继续思考。每道题都有详细解析，让你知其然更知其所以然。')
              .fontSize(FontSizeTokens.BODY_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TEXT_COLOR)
              .lineHeight(LineHeightTokens.BODY_SMALL)
              .width('100%')

            Text('遇到喜欢的题目可以收藏；「指南」页每日金句陪你思考；「进度」页记录你的成长。')
              .fontSize(FontSizeTokens.BODY_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TEXT_COLOR)
              .lineHeight(LineHeightTokens.BODY_SMALL)
              .width('100%')

            Text('大脑和肌肉一样，越练越强。')
              .fontSize(FontSizeTokens.BODY_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(DIALOG_TEXT_COLOR)
              .lineHeight(LineHeightTokens.BODY_SMALL)
              .fontStyle(FontStyle.Italic)
              .textAlign(TextAlign.Center)
              .width('100%')
          }
          .padding(24)
        }
        .scrollBar(BarState.Auto)
        .constraintSize({ maxHeight: '70%' })

        Row() {
          Text('不再显示')
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(DIALOG_GHOST_TEXT_COLOR)
            .height(44)
            .textAlign(TextAlign.Center)
            .backgroundColor('#FFFFFF')
            .border({ width: 1.2, color: '#1F1F1F', radius: 22 })
            .padding({ left: 24, right: 24 })
            .onClick(() => {
              this.dialogVisibility = Visibility.Hidden;
              setTimeout(() => {
                this.onDismissPermanently();
                this.controller.close();
              }, 300);
            })

          Button('开始训练')
            .type(ButtonType.Normal)
            .backgroundColor(DIALOG_PRIMARY_BG)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontSize(FontSizeTokens.BODY)
            .height(44)
            .borderRadius(22)
            .border({ width: 1.2, color: '#1F1F1F', radius: 22 })
            .shadow({ radius: 8, color: '#335585EE', offsetY: 3 })
            .padding({ left: 24, right: 24 })
            .onClick(() => {
              this.dialogVisibility = Visibility.Hidden;
              setTimeout(() => {
                this.onStartTraining();
                this.controller.close();
              }, 300);
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .padding({ left: 24, right: 24, top: 12, bottom: 20 })
      }
      .width('100%')
    }
    .width('88%')
    .constraintSize({ maxHeight: '80%' })
    .clip(true)
    .borderRadius(20)
    .border({ width: 1.2, color: '#1F1F1F', radius: 20 })
    .shadow({ radius: 16, color: '#1A000000', offsetY: 4 })
    .backgroundColor(DIALOG_CARD_BG)
    .visibility(this.dialogVisibility)
    .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
  }
}

export { BeginnerGuideDialog }
