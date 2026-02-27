import { AppStorageV2, LengthMetrics } from '@kit.ArkUI';
import { meowHonk } from '../hosts/meowHonk';
import { defaultAnima, defaultRoundedRadius, meowAvoid, meowLayoutModeStatus } from '../catstypicalframework/utils/ui';
import { meowFile, meowFileStatus } from '../hosts/meowFile';
import { showInFiles } from '../catstypicalframework/utils/storage';
import { common } from '@kit.AbilityKit';

@ComponentV2
struct FilesList {
  @Local myMeowAvoid: meowAvoid = AppStorageV2.connect<meowAvoid>(meowAvoid)!;
  @Local myMeowLayout: meowLayoutModeStatus = AppStorageV2.connect<meowLayoutModeStatus>(meowLayoutModeStatus)!;
  @Local myMeowHonk: meowHonk = AppStorageV2.connect<meowHonk>(meowHonk, 'meowHonk', () => new meowHonk())!;
  @Param @Require scroller: Scroller;
  @Param @Require highlightItemIdx: number;
  // Runtime
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    List({ space: 8, scroller: this.scroller }) {
      ListItem().height(this.myMeowAvoid.top + 125 + 10)

      Repeat<meowFile>(this.myMeowHonk.files)
        .each((obj: RepeatItem<meowFile>) => {
          ListItem() {
            FileItem({ fItem: obj.item })
          }
          .borderRadius(defaultRoundedRadius + (this.highlightItemIdx == obj.index ? 3 : 0))
          .borderWidth(this.highlightItemIdx == obj.index ? 3 : 0)
          .animation(defaultAnima)
          .clip(true)
          .borderColor($r('app.color.button_border'))
          .swipeAction({
            end: {
              builder: () => {
                this.fileSwipeBuilder(obj.index)
              },
            }
          })
        })
        .virtualScroll()
        .key((obj: meowFile) => {
          return obj.path;
        })
        .onMove((from: number, to: number) => {
          let tmp = this.myMeowHonk.files.splice(from, 1);
          this.myMeowHonk.files.splice(to, 0, tmp[0]);
          let pureTmp = this.myMeowHonk.pureFiles.splice(from, 1);
          this.myMeowHonk.pureFiles.splice(to, 0, pureTmp[0]);
          this.myMeowHonk.requestRefresh();
        })

      ListItem().height(this.myMeowAvoid.bottom - 8)
    }
    .padding({ left: 10, right: 10 })
    // .padding(10)
    // .borderRadius(defaultRoundedRadius)
    .listDirection(Axis.Vertical)
    .edgeEffect(EdgeEffect.Spring)
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  fileSwipeBuilder(idx: number) {
    Row() {
      Text('　　󰀁　　')
        .height('100%')
        .onClick(() => {
          this.myMeowHonk.files.splice(idx, 1);
          this.myMeowHonk.pureFiles.splice(idx, 1);
          this.myMeowHonk.requestRefresh();
        })
        .hoverEffect(HoverEffect.Highlight)
      Text('　　󰃋　　')
        .height('100%')
        .onClick(() => {
          showInFiles(this.myMeowHonk.files[idx].path, this.context as common.UIAbilityContext)
          this.myMeowHonk.requestRefresh();
        })
        .hoverEffect(HoverEffect.Highlight)
    }
    .clip(true)
    .backgroundColor($r('app.color.meow_sub'))
    .margin({ left: 8 })
    .borderRadius(defaultRoundedRadius)
    .borderWidth(1)
    .borderColor($r('sys.color.icon_fourth'))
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
      } else if (this.fItem.operationStatus == meowFileStatus.PROCESSING) {
        Text($r('app.string.status_processing'))
          .fontColor($r('sys.color.alert'))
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
    .borderColor($r('sys.color.icon_fourth'))
    .backgroundColor($r('app.color.blur_background'))
  }
}

export default FilesList;