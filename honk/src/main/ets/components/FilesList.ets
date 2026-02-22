import { AppStorageV2, LengthMetrics } from '@kit.ArkUI';
import { meowMisc } from '../catstypicalframework/hosts/meowMisc';
import { defaultRoundedRadius } from '../catstypicalframework/utils/ui';
import { meowFile, meowFileStatus } from '../hosts/meowFile';

@ComponentV2
struct FilesList {
  @Local myMeowMisc: meowMisc = AppStorageV2.connect<meowMisc>(meowMisc, 'meowMisc', () => new meowMisc())!;
  // Runtime
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    List({ space: 8 }) {
      Repeat<meowFile>(this.myMeowMisc.files)
        .each((obj: RepeatItem<meowFile>) => {
          ListItem() {
            FileItem({ fItem: obj.item })
          }
          .swipeAction({
            end: {
              builder: () => {
                this.fileDeleteBuilder(obj.index)
              },
            }
          })
        })
        .onMove((from: number, to: number) => {
          let tmp = this.myMeowMisc.files.splice(from, 1);
          this.myMeowMisc.files.splice(to, 0, tmp[0]);
          this.myMeowMisc.refresh();
        })
    }
    .borderRadius(defaultRoundedRadius)
    .listDirection(Axis.Vertical)
    .edgeEffect(EdgeEffect.Spring)
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  fileDeleteBuilder(idx: number) {
    Text('  󰀁  ')
      .padding(8)
      .height('100%')
      .onClick(() => {
        this.myMeowMisc.files.splice(idx, 1);
        this.myMeowMisc.refresh();
      })
      .backgroundColor($r('app.color.meow_sub_sub'))
      .margin({ left: 8 })
      .hoverEffect(HoverEffect.Highlight)
      .padding(10)
      .borderRadius(defaultRoundedRadius)
      .borderWidth(1)
      .borderColor($r('sys.color.comp_background_tertiary'))
  }
}

@ComponentV2
struct FileItem {
  @Param @Require fItem: meowFile;

  build() {
    Flex({ wrap: FlexWrap.Wrap, space: { cross: LengthMetrics.vp(5), main: LengthMetrics.vp(8) } }) {
      // Status
      if (this.fItem.operationStatus == meowFileStatus.READY) {
        Text($r('app.string.status_ready'))
          .fontColor($r('app.color.meow_brand'))
          .fontWeight(FontWeight.Bolder)
      } else if (this.fItem.operationStatus == meowFileStatus.SUCCESS) {
        Text($r('app.string.status_succeed'))
          .fontColor($r('sys.color.ohos_id_color_connected'))
          .fontWeight(FontWeight.Bolder)
      } else if (this.fItem.operationStatus == meowFileStatus.UNAUTHORIZED) {
        Text($r('app.string.status_unauthorized'))
          .fontColor($r('sys.color.warning'))
          .fontWeight(FontWeight.Bolder)
      } else if (this.fItem.operationStatus == meowFileStatus.ERROR) {
        Text($r('app.string.status_failed'))
          .fontColor($r('sys.color.warning'))
          .fontWeight(FontWeight.Bolder)
      }

      // File info
      Text(this.fItem.originalFullName)
        .opacity(0.9)
      Text('󰈱  ' + this.fItem.resultName)
        .fontWeight(FontWeight.Bold)
      Text('󰃅 ' + this.fItem.folderPath)
        .opacity(0.5)
    }
    .hoverEffect(HoverEffect.Highlight)
    .padding(10)
    .borderRadius(defaultRoundedRadius)
    .width('100%')
    .borderWidth(1)
    .borderColor($r('sys.color.comp_background_tertiary'))
    .backgroundColor($r('app.color.blur_background'))

    // .shadow(ShadowStyle.OUTER_DEFAULT_SM)
  }
}

export default FilesList;