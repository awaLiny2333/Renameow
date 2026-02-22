import { meowMisc } from '../catstypicalframework/hosts/meowMisc';
import { bareNameCase, meowBlockType, meowNameBlock } from '../hosts/meowNameBlock';
import { AppStorageV2 } from '@kit.ArkUI';
import { defaultInnerRadius, defaultMenuItemRadius, defaultRoundedRadius } from '../catstypicalframework/utils/ui';
import { resource2String } from '../catstypicalframework/utils/resource';

@ComponentV2
struct NameBuilder {
  @Local myMeowMisc: meowMisc = AppStorageV2.connect<meowMisc>(meowMisc, 'meowMisc', () => new meowMisc())!;
  // UI
  @Local isMenu: boolean = false;
  // Runtime
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    Row() {
      List({ space: 8 }) {
        // Place holder
        ListItem()
          .width(2)

        // Blocks
        Repeat<meowNameBlock>(this.myMeowMisc.blocks)
          .each((obj: RepeatItem<meowNameBlock>) => {
            ListItem() {
              NameBlock({ obj: obj })
            }
          })
          .onMove((from: number, to: number) => {
            let tmp = this.myMeowMisc.blocks.splice(from, 1);
            this.myMeowMisc.blocks.splice(to, 0, tmp[0]);
            this.myMeowMisc.refresh();
          })
        // TODO: this is ugly with paddings left and right.

        // Add
        ListItem() {
          Button('󰀵')
            .margin({ top: 10, bottom: 10, right: 10 })
            .padding(10)
            .backgroundColor(Color.Transparent)
            .height(40)
            .onClick(() => {
              this.isMenu = true;
            })
            .bindContextMenu(this.isMenu, this.addMenuBuilder(), {
              aboutToDisappear: () => {
                this.isMenu = false;
              },
            })
        }
      }
      .listDirection(Axis.Horizontal)
      .edgeEffect(EdgeEffect.Spring)
      .width('100%')
      .height(60)

    }
    .borderRadius(defaultRoundedRadius)
    .width('100%')
    .borderWidth(1)
    .borderColor($r('sys.color.comp_background_tertiary'))
    .backgroundColor($r('app.color.blur_background'))
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
  }

  @Builder
  addMenuBuilder() {
    Column() {
      Text(`󰁱  ${resource2String($r('app.string.block_text'), this.context)}`)
        .onClick(() => {
          this.myMeowMisc.blocks.push(new meowNameBlock(meowBlockType.TEXT));
          this.myMeowMisc.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)

      Text(`󰅃  ${resource2String($r('app.string.block_index'), this.context)}`)
        .onClick(() => {
          this.myMeowMisc.blocks.push(new meowNameBlock(meowBlockType.INDEX));
          this.myMeowMisc.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)

      Text(`󰈈  ${resource2String($r('app.string.block_ext'), this.context)}`)
        .onClick(() => {
          this.myMeowMisc.blocks.push(new meowNameBlock(meowBlockType.EXT));
          this.myMeowMisc.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)

      Text(`󰁷  ${resource2String($r('app.string.block_bare_name'), this.context)}`)
        .onClick(() => {
          this.myMeowMisc.blocks.push(new meowNameBlock(meowBlockType.BARE_NAME));
          this.myMeowMisc.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)
    }
    .alignItems(HorizontalAlign.Start)
  }
}

@ComponentV2
struct NameBlock {
  @Local myMeowMisc: meowMisc = AppStorageV2.connect<meowMisc>(meowMisc, 'meowMisc', () => new meowMisc())!;
  @Param @Require obj: RepeatItem<meowNameBlock>;
  // UI
  @Local isMenu: boolean = false;
  // Runtime
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    Row({ space: 5 }) {
      if (this.obj.item.type == meowBlockType.TEXT) {
        Text(`󰁱`)
        TextInput({ text: this.obj.item.textContent, placeholder: $r('app.string.block_text') })
          .onChange((e) => {
            this.obj.item.textContent = e;
            this.myMeowMisc.refresh();
          })
          .backgroundColor(Color.Transparent)
          .width('auto')
          .padding(0)
          .borderRadius(0)
      } else if (this.obj.item.type == meowBlockType.INDEX) {
        Text(`󰅃 ${resource2String($r('app.string.block_index'), this.context)} (${this.obj.item.indexStartFromZero ? 0 : 1}+)`)
      } else if (this.obj.item.type == meowBlockType.EXT) {
        Text(`󰈈 ${resource2String($r('app.string.block_ext'), this.context)}`)
      } else if (this.obj.item.type == meowBlockType.BARE_NAME) {
        if (this.obj.item.bareNameCaseMode == bareNameCase.ORIGINAL) {
          Text(`󰁷 ${resource2String($r('app.string.block_bare_name'), this.context)}`)
        } else if (this.obj.item.bareNameCaseMode == bareNameCase.UPPER) {
          Text(`󰁷 ${resource2String($r('app.string.block_bare_name'), this.context).toUpperCase()}`)
        } else if (this.obj.item.bareNameCaseMode == bareNameCase.LOWER) {
          Text(`󰁷 ${resource2String($r('app.string.block_bare_name'), this.context).toLowerCase()}`)
        }
      }
    }
    .margin({ top: 10, bottom: 10 })
    .padding({ left: 10, right: 10 })
    .height(40)
    .borderRadius(defaultInnerRadius)
    .hoverEffect(HoverEffect.Highlight)
    .borderWidth(1)
    .borderColor($r('sys.color.comp_background_tertiary'))
    .backgroundColor(this.obj.item.type == meowBlockType.TEXT ? $r('app.color.blur_background') : $r('app.color.meow_sub'))
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
    .gesture(
      LongPressGesture({ repeat: true })
        .onAction(() => {
          this.isMenu = false;
          setTimeout(() => {
            this.isMenu = true;
          }, 10);
        })
    )
    .onMouse((e) => {
      if ((e.button == MouseButton.Right) && (e.action == MouseAction.Press)) {
        this.isMenu = false;
        setTimeout(() => {
          this.isMenu = true;
        }, 10);
      }
    })
    .bindContextMenu(this.isMenu, this.contextMenuBuilder(), {
      aboutToDisappear: () => {
        this.isMenu = false;
      },
      hapticFeedbackMode: HapticFeedbackMode.ENABLED
    })

  }

  @Builder
  contextMenuBuilder() {
    Column() {
      if (this.obj.item.type == meowBlockType.INDEX) {
        Text(` 󰂸 ${resource2String($r('app.string.block_index_change_to_start_with_zero'), this.context)}`)
          .onClick(() => {
            this.obj.item.indexStartFromZero = true;
            this.myMeowMisc.refresh();
          })
          .padding(8)
          .hoverEffect(HoverEffect.Highlight)
          .borderRadius(defaultMenuItemRadius)
        Text(` 󰂸 ${resource2String($r('app.string.block_index_change_to_start_with_one'), this.context)}`)
          .onClick(() => {
            this.obj.item.indexStartFromZero = false;
            this.myMeowMisc.refresh();
          })
          .padding(8)
          .hoverEffect(HoverEffect.Highlight)
          .borderRadius(defaultMenuItemRadius)
      }

      if (this.obj.item.type == meowBlockType.BARE_NAME) {
        Text(` 󰁽 ${resource2String($r('app.string.block_bare_name_case_original'), this.context)}`)
          .onClick(() => {
            this.obj.item.bareNameCaseMode = bareNameCase.ORIGINAL;
            this.myMeowMisc.refresh();
          })
          .padding(8)
          .hoverEffect(HoverEffect.Highlight)
          .borderRadius(defaultMenuItemRadius)
        Text(` 󰃘 ${resource2String($r('app.string.block_bare_name_case_upper'), this.context)}`)
          .onClick(() => {
            this.obj.item.bareNameCaseMode = bareNameCase.UPPER;
            this.myMeowMisc.refresh();
          })
          .padding(8)
          .hoverEffect(HoverEffect.Highlight)
          .borderRadius(defaultMenuItemRadius)
        Text(` 󰃛 ${resource2String($r('app.string.block_bare_name_case_lower'), this.context)}`)
          .onClick(() => {
            this.obj.item.bareNameCaseMode = bareNameCase.LOWER;
            this.myMeowMisc.refresh();
          })
          .padding(8)
          .hoverEffect(HoverEffect.Highlight)
          .borderRadius(defaultMenuItemRadius)
      }

      Text(` 󰀁 ${resource2String($r('app.string.block_delete'), this.context)}`)
        .onClick(() => {
          this.myMeowMisc.blocks.splice(this.obj.index, 1);
          this.myMeowMisc.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)
    }
    .alignItems(HorizontalAlign.Start)
  }
}

export default NameBuilder;