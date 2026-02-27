import lazy { defaultAnima, defaultMenuItemRadius, defaultRoundedRadius, meowAvoid, meowFreeWindowModeStatus, meowLayoutModeStatus } from '../catstypicalframework/utils/ui';
import { AppStorageV2 } from '@kit.ArkUI';
import lazy { meowHonk, submitRenameStatus } from '../hosts/meowHonk';
import lazy NameBuilder from '../components/NameBuilder';
import lazy FilesList from '../components/FilesList';
import lazy { resource2String } from '../catstypicalframework/utils/resource';
import lazy { fileDocumentPick2Path, uri_2_path } from '../catstypicalframework/utils/storage';
import { getPrivacyPolicyLink } from '../catstypicalframework/utils/privacy';
import { common } from '@kit.AbilityKit';
import openLink from '../catstypicalframework/utils/jumps';
import { meow, meowLevel } from '../catstypicalframework/utils/catsLogger';
import { uniformDataStruct, uniformTypeDescriptor } from '@kit.ArkData';
import menuButton from '../components/MenuButton';
import menuTitle from '../components/MenuTitle';

@Entry
@ComponentV2
struct Index {
  @Local myMeowLayout: meowLayoutModeStatus = AppStorageV2.connect<meowLayoutModeStatus>(meowLayoutModeStatus)!;
  @Local myMeowFreeWindowModeStatus: meowFreeWindowModeStatus = AppStorageV2.connect<meowFreeWindowModeStatus>(meowFreeWindowModeStatus)!;
  @Local myMeowAvoid: meowAvoid = AppStorageV2.connect<meowAvoid>(meowAvoid)!;
  @Local myMeowHonk: meowHonk = AppStorageV2.connect<meowHonk>(meowHonk, 'meowHonk', () => new meowHonk())!;
  // UI
  @Local render: boolean = false;
  @Local picking: boolean | undefined = undefined;
  @Local progress: string = '';
  @Local isDuplicatedNamesMenu: boolean = false;
  @Local highlightItemIdx: number = -1;
  scroller: Scroller = new Scroller();
  // Runtime
  @Local renaming: boolean = false;
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    Stack() {
      if (this.render) {
        FilesList({ scroller: this.scroller, highlightItemIdx: this.highlightItemIdx })
          .linearGradientBlur(this.picking === undefined ? 0 : 30, {
            fractionStops: [
              [1, 0],
              [1, this.myMeowAvoid.top / this.myMeowLayout.height],
              [0, (this.myMeowAvoid.top + 130) / this.myMeowLayout.height],
            ],
            direction: GradientDirection.Bottom
          }) // This is SB. To avoid black flash. TODO: find a way to solve this.

        Column({ space: 10 }) {
          Scroll() {
            Row({ space: 8 }) {
              Button(`󰀵 ${resource2String($r('app.string.add_file'), this.context)}`)
                .enabled(!this.picking && !this.renaming)
                .backgroundColor($r('app.color.meow_brand'))
                .onClick(() => {
                  this.picking = true;
                  fileDocumentPick2Path([], 500).then((r) => {
                    if (r.succeed) {
                      this.myMeowHonk.addFiles(r.sourcePaths!);
                    }
                    this.picking = false;
                  })
                })

              Button(`󰀖 ${resource2String($r('app.string.clear_all_files'), this.context)}`)
                .backgroundColor($r('app.color.meow_brand'))
                .onClick(() => {
                  this.myMeowHonk.files = [];
                  this.myMeowHonk.pureFiles = [];
                })

              Button(`󰀓 ${resource2String($r('app.string.rename'), this.context)} (${this.myMeowHonk.files.length}${this.progress})`)
                .enabled(!this.renaming)
                .backgroundColor($r('app.color.meow_brand'))
                .onClick(() => {
                  this.renaming = true;
                  this.highlightItemIdx = -1;
                  this.myMeowHonk.submitRename((progress) => {
                    this.progress = ', ' + (progress * 100).toFixed(2) + '%';
                  })
                    .then((result) => {
                      this.renaming = false;
                      if (result.status == submitRenameStatus.SUCCEED) {
                        // OK
                        this.toast(`${resource2String($r('app.string.executed'), this.context)}`);
                      } else if (result.status == submitRenameStatus.DUPLICATED_NAME) {
                        this.toast($r('app.string.fail_duplicated'));
                      } else if (result.status == submitRenameStatus.WAITING_FOR_NAMES) {
                        this.toast($r('app.string.fail_waiting_for_names'));
                      }
                      // Refresh blur
                      this.picking = undefined;
                      this.picking = false;
                    })
                })

              if (this.myMeowHonk.duplicatedNames.length > 0) {
                Button(`󰄉 ${resource2String($r('app.string.duplicated_names'), this.context)}`)
                  .brightness(this.isDuplicatedNamesMenu ? 1.1 : 1)
                  .border({ width: this.isDuplicatedNamesMenu ? 2 : 0, color: $r('app.color.button_border') })
                  .animation(defaultAnima)
                  .backgroundColor($r('app.color.meow_brand'))
                  .onClick(() => {
                    this.isDuplicatedNamesMenu = false;
                    setTimeout(() => {
                      this.isDuplicatedNamesMenu = true;
                    }, 10)
                  })
                  .bindContextMenu(this.isDuplicatedNamesMenu, this.duplicatedNamesMenu(), {
                    aboutToDisappear: () => {
                      this.isDuplicatedNamesMenu = false;
                    }
                  })
              }

              Button(`󰓞 ${resource2String($r('app.string.privacy_policy'), this.context)}`)
                .backgroundColor($r('app.color.meow_brand'))
                .onClick(() => {
                  const link = getPrivacyPolicyLink('1892844447863945536'); // This may change if privacy policy in AGC changes
                  if (link) {
                    openLink(link, this.context as common.UIAbilityContext);
                  }
                })
              // Button(`󰖿 ${resource2String($r('app.string.user_agreement'), this.context)}`)
              //   .backgroundColor($r('app.color.meow_brand'))
              //   .onClick(() => {
              //     const link = getUserAgreementLink(''); // This may change if user agreement in AGC changes
              //     if (link) {
              //       openLink(link, this.context as common.UIAbilityContext);
              //     }
              //   })
            }
          }
          .padding(10)
          .scrollBar(BarState.Off)
          .align(Alignment.TopStart)
          .edgeEffect(EdgeEffect.Spring)
          .scrollable(ScrollDirection.Horizontal)
          .borderRadius(defaultRoundedRadius)
          .width('100%')
          .backgroundEffect({ radius: 30, color: $r('app.color.blur_background') })
          .borderWidth(1)
          .borderColor($r('sys.color.icon_fourth'))
          .backgroundColor($r('app.color.blur_background'))
          .shadow(ShadowStyle.OUTER_DEFAULT_SM)

          NameBuilder()
        } // Contents
        .margin(this.myMeowAvoid)
      }

      if (this.myMeowFreeWindowModeStatus.on || this.myMeowLayout.wideMode) {
        Text($r('app.string.HonkAbility_label'))
          .padding(10) // Title
      }

    } // Base
    .alignContent(Alignment.Top)
    .useEffect(this.myMeowFreeWindowModeStatus.on, EffectType.WINDOW_EFFECT)
    .height('100%')
    .width('100%')
    .onAppear(() => {
      setTimeout(() => {
        this.render = true;
      }, 10)
    })
    .onAreaChange((o, n) => {
      if (o.width != n.width) {
        this.myMeowLayout.width = n.width as number;
        this.myMeowLayout.wideMode = this.myMeowLayout.width > 900;
      }
      if (o.height != n.height) {
        this.myMeowLayout.height = n.height as number;
      }
    })
    .allowDrop([uniformTypeDescriptor.UniformDataType.FILE_URI])
    .onDrop((e) => {
      this.processDrop(e);
    })
  }

  toast(msg: ResourceStr) {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: msg,
        duration: 2000
      });
    } catch (e) {
      console.log(`[MeowDictBundle] showToast failed: ${e}`);
    }
  }

  processDrop(e: DragEvent) {
    try {
      const data = e.getData().getRecords();
      let paths: string[] = [];
      for (let idx = 0; idx < data.length; idx++) {
        const fileUriUds = data[idx].getEntry(uniformTypeDescriptor.UniformDataType.FILE_URI) as uniformDataStruct.FileUri;
        // meow(`uri=[${uri}]`, 'processDrop][Index', meowLevel.INFO);
        paths.push(uri_2_path(fileUriUds.oriUri));
      }
      meow(`Record paths array built!`, 'processDrop][Index', meowLevel.WARN);
      this.myMeowHonk.addFiles(paths);
      this.progress = '';
      meow(`Files added!`, 'processDrop][Index', meowLevel.WARN);
    } catch (e) {
      meow(`const data = e.getData(); Failed: ${e}`, 'processDrop][Index', meowLevel.ERROR);
    }
    // Refresh blur
    this.picking = undefined;
    this.picking = false;
  }

  @Builder
  duplicatedNamesMenu() {
    List({ space: 5 }) {
      Repeat<number[]>(this.myMeowHonk.duplicatedNames)
        .each((item: RepeatItem<number[]>) => {
          ListItemGroup({ header: this.itemHead(this.myMeowHonk.files[item.item[0]].resultName) }) {
            Repeat<number>(item.item)
              .each((item: RepeatItem<number>) => {
                ListItem() {
                  menuButton({
                    text: `${this.myMeowHonk.files[item.item].originalFullName}`, onClickAction: () => {
                      this.scroller.scrollToIndex(item.item - 3);
                      this.highlightItemIdx = item.item;
                    }
                  })
                }
              })
              .virtualScroll()
          }
        })
        .virtualScroll()
    }
    .sticky(StickyStyle.Header)
    .width(this.myMeowLayout.width * 0.5)
    .height(this.myMeowLayout.height * 0.8)
  }

  @Builder
  itemHead(text: ResourceStr) {
    menuTitle({ title: text })
      .width('100%')
      .borderRadius(defaultMenuItemRadius)
      .borderWidth(1)
      .borderColor($r('sys.color.icon_fourth'))
      // .shadow(ShadowStyle.OUTER_DEFAULT_SM)
      .backgroundEffect({ radius: 30, color: $r('app.color.blur_background') })
      .margin({ bottom: 5 })
  }
}
