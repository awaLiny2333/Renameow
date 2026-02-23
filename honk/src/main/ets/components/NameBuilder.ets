import { meowHonk } from '../hosts/meowHonk';
import { meowBlockType, meowCaseMode, meowDataMode, meowNameBlock } from '../hosts/meowNameBlock';
import { AppStorageV2 } from '@kit.ArkUI';
import { defaultInnerRadius, defaultMenuItemRadius, defaultRoundedRadius } from '../catstypicalframework/utils/ui';
import { resource2String } from '../catstypicalframework/utils/resource';

@ComponentV2
struct NameBuilder {
  @Local myMeowHonk: meowHonk = AppStorageV2.connect<meowHonk>(meowHonk, 'meowHonk', () => new meowHonk())!;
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
        Repeat<meowNameBlock>(this.myMeowHonk.blocks)
          .each((obj: RepeatItem<meowNameBlock>) => {
            ListItem() {
              NameBlock({ obj: obj })
            }
          })
          .onMove((from: number, to: number) => {
            let tmp = this.myMeowHonk.blocks.splice(from, 1);
            this.myMeowHonk.blocks.splice(to, 0, tmp[0]);
            this.myMeowHonk.refresh();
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
      .scrollBar(BarState.Off)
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
      menuButton({
        text: `󰁱  ${resource2String($r('app.string.block_text'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.TEXT));
          this.myMeowHonk.refresh();
        }
      })
      menuButton({
        text: `󰅃  ${resource2String($r('app.string.block_index'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.INDEX));
          this.myMeowHonk.refresh();
        }
      })
      menuButton({
        text: `󰈈  ${resource2String($r('app.string.block_ext'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.EXT));
          this.myMeowHonk.refresh();
        }
      })
      menuButton({
        text: `󰁷  ${resource2String($r('app.string.block_bare_name'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.BARE_NAME));
          this.myMeowHonk.refresh();
        }
      })
      menuButton({
        text: `󰃟  ${resource2String($r('app.string.block_size'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.SIZE));
          this.myMeowHonk.refresh();
        }
      })
      menuButton({
        text: `󰏺  ${resource2String($r('app.string.block_regex'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.REGEX));
          this.myMeowHonk.refresh();
        }
      })
    }
    .alignItems(HorizontalAlign.Start)
  }
}

const defaultCompactInputPadding: Padding = {
  left: 5,
  right: 5,
  top: 2,
  bottom: 2
};

@ComponentV2
struct NameBlock {
  @Local myMeowHonk: meowHonk = AppStorageV2.connect<meowHonk>(meowHonk, 'meowHonk', () => new meowHonk())!;
  @Param @Require obj: RepeatItem<meowNameBlock>;
  // UI
  @Local isMenu: boolean = false;
  // Runtime
  context: Context = this.getUIContext().getHostContext()!;

  build() {
    Row({ space: 5 }) {
      if (this.obj.item.type == meowBlockType.TEXT) {
        Text(`󰁱`)
        meowTextInput({
          text: this.obj.item.textContent,
          placeholder: $r('app.string.block_text_placeholder'), onClickAction: (e) => {
            this.obj.item.textContent = e;
            this.myMeowHonk.refresh();
          }
        })

      } else if (this.obj.item.type == meowBlockType.INDEX) {
        Text(`󰅃 ${resource2String($r('app.string.block_index'), this.context)} (${this.obj.item.indexStartFromZero ? 0 : 1}+)`)
      } else if (this.obj.item.type == meowBlockType.EXT) {
        Text(`󰈈 ${meowHonk.addCase(resource2String($r('app.string.block_ext'), this.context), this.obj.item.caseMode)}`)
      } else if (this.obj.item.type == meowBlockType.BARE_NAME) {
        Text(`󰁷 ${meowHonk.addCase(resource2String($r('app.string.block_bare_name'), this.context), this.obj.item.caseMode)}`)
      } else if (this.obj.item.type == meowBlockType.SIZE) {
        Text(`󰃟 ${resource2String($r('app.string.block_size'), this.context)} (${this.obj.item.dataMode == meowDataMode.BYTES_1000 ? 'B' : 'iB'})`)
        meowTextInput({
          placeholder: $r('app.string.decimal_places'), onClickAction: (e) => {
            let n = e ? Number(e) : 2;
            if (n < 0) {
              n = 0;
            }
            this.obj.item.dataDecimalPlaces = n;
            this.myMeowHonk.refresh();
          }
        })
        meowTextInput({
          placeholder: $r('app.string.connector_placeholder'), onClickAction: (e) => {
            this.obj.item.connector = e;
            this.myMeowHonk.refresh();
          }
        })
      } else if (this.obj.item.type == meowBlockType.REGEX) {
        Text(`󰏺 ${resource2String($r('app.string.block_regex'), this.context)}`)
        Text(`${resource2String($r('app.string.block_regex_match'), this.context)}`)
        Text('/')
        meowTextInput({
          placeholder: $r('app.string.block_regex_placeholder'), onClickAction: (e) => {
            this.obj.item.textContent = e;
            this.myMeowHonk.refresh();
          }
        })
        Text('/')
        meowTextInput({
          text: this.obj.item.regexSign,
          placeholder: $r('app.string.block_regex_sign_placeholder'), onClickAction: (e) => {
            this.obj.item.regexSign = e;
            this.myMeowHonk.refresh();
          }
        })
        if (this.obj.item.regexIsReplaceMode) {
          Text(`＋ ${resource2String($r('app.string.block_regex_replace'), this.context)}`)
          meowTextInput({
            text: this.obj.item.regexReplacePattern,
            placeholder: $r('app.string.block_regex_replace_placeholder'), onClickAction: (e) => {
              this.obj.item.regexReplacePattern = e;
              this.myMeowHonk.refresh();
            }
          })
        }
      }
    }
    .margin({ top: 10, bottom: 10 })
    .padding({ left: 7, right: 7 })
    .height(40)
    .borderRadius(defaultInnerRadius)
    .hoverEffect(HoverEffect.Highlight)
    .borderWidth(1)
    .borderColor($r('sys.color.comp_background_tertiary'))
    .backgroundColor(this.obj.item.type == meowBlockType.TEXT ? $r('app.color.blur_background') : $r('app.color.meow_sub'))
    .shadow(ShadowStyle.OUTER_DEFAULT_XS)
    .onClick(() => {
      this.isMenu = false;
      setTimeout(() => {
        this.isMenu = true;
      }, 10);
    })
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
        menuButton({
          text: `󰂸  ${resource2String($r('app.string.block_index_change_to_start_with_zero'), this.context)}`, onClickAction: () => {
            this.obj.item.indexStartFromZero = true;
            this.myMeowHonk.refresh();
          }
        })
        menuButton({
          text: `󰂸  ${resource2String($r('app.string.block_index_change_to_start_with_one'), this.context)}`, onClickAction: () => {
            this.obj.item.indexStartFromZero = false;
            this.myMeowHonk.refresh();
          }
        })
      }

      if (meowNameBlock.textTypes.includes(this.obj.item.type)) {
        menuButton({
          text: `󰁽  ${resource2String($r('app.string.block_bare_name_case_original'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.ORIGINAL;
            this.myMeowHonk.refresh();
          }
        })
        menuButton({
          text: `󰃘  ${resource2String($r('app.string.block_bare_name_case_upper'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.UPPER;
            this.myMeowHonk.refresh();
          }
        })
        menuButton({
          text: `󰃛  ${resource2String($r('app.string.block_bare_name_case_lower'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.LOWER;
            this.myMeowHonk.refresh();
          }
        })
      }

      if (this.obj.item.type == meowBlockType.SIZE) {
        menuButton({
          text: `󰃟  ${resource2String($r('app.string.block_size_byte'), this.context)}`, onClickAction: () => {
            this.obj.item.dataMode = meowDataMode.BYTES_1000;
            this.myMeowHonk.refresh();
          }
        })
        menuButton({
          text: `󰃟  ${resource2String($r('app.string.block_size_byte_1024'), this.context)}`, onClickAction: () => {
            this.obj.item.dataMode = meowDataMode.BYTES_1024;
            this.myMeowHonk.refresh();
          }
        })
      }

      if (this.obj.item.type == meowBlockType.REGEX) {
        menuButton({
          text: `󰛌  ${resource2String($r('app.string.block_regex_match'), this.context)}`, onClickAction: () => {
            this.obj.item.regexIsReplaceMode = false;
            this.myMeowHonk.refresh();
          }
        })
        menuButton({
          text: `󰅌  ${resource2String($r('app.string.block_regex_replace'), this.context)}`, onClickAction: () => {
            this.obj.item.regexIsReplaceMode = true;
            this.myMeowHonk.refresh();
          }
        })
      }

      Text(`󰀁  ${resource2String($r('app.string.block_delete'), this.context)}`)
        .fontColor($r('sys.color.warning'))
        .onClick(() => {
          this.myMeowHonk.blocks.splice(this.obj.index, 1);
          this.myMeowHonk.refresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)
    }
    .alignItems(HorizontalAlign.Start)
  }
}

export default NameBuilder;

@ComponentV2
struct menuButton {
  @Param @Require onClickAction: () => void;
  @Param @Require text: string;

  build() {
    Text(this.text)
      .onClick(() => {
        if (this.onClickAction) {
          this.onClickAction();
        }
      })
      .padding(8)
      .hoverEffect(HoverEffect.Highlight)
      .borderRadius(defaultMenuItemRadius)
  }
}

@ComponentV2
struct meowTextInput {
  @Param @Require onClickAction: (e: string) => void;
  @Param @Require placeholder: ResourceStr;
  @Param text: string = '';

  build() {
    TextInput({ text: this.text, placeholder: this.placeholder })
      .onChange((e) => {
        if (this.onClickAction) {
          this.onClickAction(e);
        }
      })
      .caretColor($r('app.color.meow_brand'))
      .selectedBackgroundColor($r('sys.color.font'))
      .textAlign(TextAlign.Center)
      .constraintSize({ minWidth: 20 })
      .borderRadius(5)
      .padding(defaultCompactInputPadding)
      .width('auto')
  }
}