import { meowHonk } from '../hosts/meowHonk';
import { meowBlockType, meowCaseMode, meowDataMode, meowNameBlock } from '../hosts/meowNameBlock';
import { AppStorageV2 } from '@kit.ArkUI';
import { defaultButtonPadding, defaultInnerRadius, defaultMenuItemRadius, defaultRoundedRadius } from '../catstypicalframework/utils/ui';
import { resource2String } from '../catstypicalframework/utils/resource';
import menuButton from './MenuButton';
import menuTitle from './MenuTitle';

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
            .clip(true)
            .margin({ top: 10, bottom: 10 })
            .borderRadius(defaultInnerRadius)
            .borderWidth(1)
            .borderColor($r('sys.color.icon_fourth'))
          })
          .onMove((from: number, to: number) => {
            let tmp = this.myMeowHonk.blocks.splice(from, 1);
            this.myMeowHonk.blocks.splice(to, 0, tmp[0]);
            this.myMeowHonk.requestRefresh();
          })
        // TODO: this is ugly with paddings left and right.

        // Add
        ListItem() {
          Button('󰀵')
            .margin({ top: 10, bottom: 10, right: 10 })
            .padding(10)
            .fontColor($r('sys.color.font'))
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
    .backgroundEffect({ radius: 30, color: $r('app.color.blur_background') })
    .borderRadius(defaultRoundedRadius)
    .width('100%')
    .borderWidth(1)
    .borderColor($r('sys.color.icon_fourth'))
    .backgroundColor($r('app.color.blur_background'))
    .shadow(ShadowStyle.OUTER_DEFAULT_SM)
  }

  @Builder
  addMenuBuilder() {
    Column() {
      menuTitle({ title: $r('app.string.block_basics') })
      menuButton({
        text: `󰄳  ${resource2String($r('app.string.block_text'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.TEXT));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰅃  ${resource2String($r('app.string.block_index'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.INDEX));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰁷  ${resource2String($r('app.string.block_bare_name'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.BARE_NAME));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰈈  ${resource2String($r('app.string.block_ext'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.EXT));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰃟  ${resource2String($r('app.string.block_size'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.SIZE));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰏺  ${resource2String($r('app.string.block_regex'), this.context)}`, onClickAction: () => {
          this.myMeowHonk.blocks.push(new meowNameBlock(meowBlockType.REGEX));
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰏝  ${resource2String($r('app.string.block_last_modification_time'), this.context)}`, onClickAction: () => {
          let b = new meowNameBlock(meowBlockType.MTIME);
          b.textContent = '$h:$m:$s';
          this.myMeowHonk.blocks.push(b);
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰏝  ${resource2String($r('app.string.block_creation_time'), this.context)}`, onClickAction: () => {
          let b = new meowNameBlock(meowBlockType.CTIME);
          b.textContent = '$h:$m:$s';
          this.myMeowHonk.blocks.push(b);
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰏚  ${resource2String($r('app.string.block_last_modification_date'), this.context)}`, onClickAction: () => {
          let b = new meowNameBlock(meowBlockType.MDATE);
          b.textContent = '$y-$m-$d';
          this.myMeowHonk.blocks.push(b);
          this.myMeowHonk.requestRefresh();
        }
      })
      menuButton({
        text: `󰏚  ${resource2String($r('app.string.block_creation_date'), this.context)}`, onClickAction: () => {
          let b = new meowNameBlock(meowBlockType.CDATE);
          b.textContent = '$y-$m-$d';
          this.myMeowHonk.blocks.push(b);
          this.myMeowHonk.requestRefresh();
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
        Text(`󰄳`)
        meowTextInput({
          text: this.obj.item.textContent,
          placeholder: $r('app.string.block_text_placeholder'), onChangeAction: (e) => {
            this.obj.item.textContent = e;
            this.myMeowHonk.requestRefresh();
          }
        })

      } else if (this.obj.item.type == meowBlockType.INDEX) {
        Text(`󰅃 ${resource2String($r('app.string.block_index'), this.context)}`)
        meowTextInput({
          text: this.obj.item.indexStart.toString(),
          inType: InputType.NUMBER_DECIMAL,
          placeholder: $r('app.string.block_index_start'),
          onChangeAction: (e) => {
            let n = e ? Number(e) : 0;
            this.obj.item.indexStart = n;
            this.myMeowHonk.requestRefresh();
          }
        })
        meowTextInput({
          text: this.obj.item.indexStepLength.toString(),
          inType: InputType.NUMBER_DECIMAL,
          placeholder: $r('app.string.block_index_step'),
          onChangeAction: (e) => {
            let n = e ? Number(e) : 0;
            this.obj.item.indexStepLength = n;
            this.myMeowHonk.requestRefresh();
          }
        })
      } else if (this.obj.item.type == meowBlockType.EXT) {
        Text(`󰈈 ${meowHonk.addCase(resource2String($r('app.string.block_ext'), this.context), this.obj.item.caseMode)}`)
      } else if (this.obj.item.type == meowBlockType.BARE_NAME) {
        Text(`󰁷 ${meowHonk.addCase(resource2String($r('app.string.block_bare_name'), this.context), this.obj.item.caseMode)}`)
      } else if (this.obj.item.type == meowBlockType.SIZE) {
        Text(`󰃟 ${resource2String($r('app.string.block_size'), this.context)} (${this.obj.item.dataMode == meowDataMode.BYTES_1000 ? 'B' : 'iB'})`)
        meowTextInput({
          text: this.obj.item.dataDecimalPlaces.toString(),
          inType: InputType.Number,
          placeholder: $r('app.string.decimal_places'),
          onChangeAction: (e) => {
            let n = e ? Number(e) : 2;
            if (n < 0) {
              n = 0;
            }
            this.obj.item.dataDecimalPlaces = n;
            this.myMeowHonk.requestRefresh();
          }
        })
        meowTextInput({
          text: this.obj.item.connector,
          placeholder: $r('app.string.connector_placeholder'), onChangeAction: (e) => {
            this.obj.item.connector = e;
            this.myMeowHonk.requestRefresh();
          }
        })
      } else if (this.obj.item.type == meowBlockType.REGEX) {
        Text(`󰏺 ${resource2String($r('app.string.block_regex'), this.context)}`)
        Text($r('app.string.block_regex_match'))
        Text('/')
        meowTextInput({
          text: this.obj.item.textContent,
          placeholder: $r('app.string.block_regex_placeholder'), onChangeAction: (e) => {
            this.obj.item.textContent = e;
            this.myMeowHonk.requestRefresh();
          }
        })
        Text('/')
        meowTextInput({
          text: this.obj.item.regexSign,
          placeholder: $r('app.string.block_regex_sign_placeholder'), onChangeAction: (e) => {
            this.obj.item.regexSign = e;
            this.myMeowHonk.requestRefresh();
          }
        })
        if (this.obj.item.regexIsReplaceMode) {
          Text(`${resource2String($r('app.string.block_regex_replace'), this.context)}`)
          meowTextInput({
            text: this.obj.item.regexReplacePattern,
            placeholder: $r('app.string.block_regex_replace_placeholder'), onChangeAction: (e) => {
              this.obj.item.regexReplacePattern = e;
              this.myMeowHonk.requestRefresh();
            }
          })
        }
      } else if (this.obj.item.type == meowBlockType.MTIME) {
        Text(`󰏝 ${resource2String($r('app.string.block_last_modification_time'), this.context)}`)
      } else if (this.obj.item.type == meowBlockType.CTIME) {
        Text(`󰏝 ${resource2String($r('app.string.block_creation_time'), this.context)}`)
      } else if (this.obj.item.type == meowBlockType.MDATE) {
        Text(`󰏚 ${resource2String($r('app.string.block_last_modification_date'), this.context)}`)
      } else if (this.obj.item.type == meowBlockType.CDATE) {
        Text(`󰏚 ${resource2String($r('app.string.block_creation_date'), this.context)}`)
      }

      if (this.obj.item.dateTimeCustomFormat) {
        meowTextInput({
          text: this.obj.item.textContent,
          placeholder: (meowNameBlock.dateTypes.includes(this.obj.item.type) ? $r('app.string.block_date_custom_builder_placeholder') : $r('app.string.block_time_custom_builder_placeholder')),
          onChangeAction: (e) => {
            this.obj.item.textContent = e;
            this.myMeowHonk.requestRefresh();
          }
        })
      }
    }
    .padding({ left: defaultButtonPadding, right: defaultButtonPadding })
    .height(40)
    .hoverEffect(HoverEffect.Highlight)
    .backgroundColor(this.obj.item.type == meowBlockType.TEXT ? $r('app.color.blur_background') : $r('app.color.meow_sub'))
    // .shadow(ShadowStyle.OUTER_DEFAULT_XS)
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
    })

  }

  @Builder
  contextMenuBuilder() {
    Column() {
      // menuTitle({ title: $r('app.string.block_menu_block_options') }) // Block Actions

      Text(`󰅑  ${resource2String($r('app.string.block_duplicate'), this.context)}`)
        .onClick(() => {
          // let clone = JSON.parse(JSON.stringify(this.obj.item).replace(/__ob_/g, '')) as meowNameBlock;
          let clone = meowNameBlock.duplicate(this.obj.item);
          this.myMeowHonk.blocks.splice(this.obj.index, 0, clone);
          this.myMeowHonk.requestRefresh();
        })
        .padding(8)
        .hoverEffect(HoverEffect.Highlight)
        .borderRadius(defaultMenuItemRadius)

      if (this.obj.item.type == meowBlockType.SIZE) {
        menuTitle({ title: $r('app.string.block_menu_data_options') })

        menuButton({
          text: `󰃟  ${resource2String($r('app.string.block_size_byte'), this.context)}`, onClickAction: () => {
            this.obj.item.dataMode = meowDataMode.BYTES_1000;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰃟  ${resource2String($r('app.string.block_size_byte_1024'), this.context)}`, onClickAction: () => {
            this.obj.item.dataMode = meowDataMode.BYTES_1024;
            this.myMeowHonk.requestRefresh();
          }
        })
      } // Size options

      if (this.obj.item.type == meowBlockType.REGEX) {
        menuTitle({ title: $r('app.string.block_menu_regex_options') }) // Regex Options

        menuButton({
          text: `󰛌  ${resource2String($r('app.string.block_regex_match'), this.context)}`, onClickAction: () => {
            this.obj.item.regexIsReplaceMode = false;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰅌  ${resource2String($r('app.string.block_regex_replace'), this.context)}`, onClickAction: () => {
            this.obj.item.regexIsReplaceMode = true;
            this.myMeowHonk.requestRefresh();
          }
        })

        menuTitle({ title: $r('app.string.block_menu_common_regex') }) // Frequently Used

        menuButton({
          text: `󰏚  ${resource2String($r('app.string.block_menu_common_regex_date'), this.context)}`, onClickAction: () => {
            this.obj.item.textContent = '(\\d{4})[-/_.]?(\\d{1,2})[-/_.]?(\\d{1,2})';
            this.obj.item.regexSign = 'g';
            this.obj.item.regexReplacePattern = '$1-$2-$3'
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰏚  ${resource2String($r('app.string.block_menu_common_regex_date_mdy'), this.context)}`, onClickAction: () => {
            this.obj.item.textContent = '(\\d{1,2})[-/_.]?(\\d{1,2})[-/_.]?(\\d{4})';
            this.obj.item.regexSign = 'g';
            this.obj.item.regexReplacePattern = '$1-$2-$3'
            this.myMeowHonk.requestRefresh();
          }
        })
      } // Regex options

      if (meowNameBlock.textTypes.includes(this.obj.item.type)) {
        menuTitle({ title: $r('app.string.block_menu_text_editing') })

        menuButton({
          text: `󰁽  ${resource2String($r('app.string.block_bare_name_case_original'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.ORIGINAL;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰃘  ${resource2String($r('app.string.block_bare_name_case_upper'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.UPPER;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰃛  ${resource2String($r('app.string.block_bare_name_case_lower'), this.context)}`, onClickAction: () => {
            this.obj.item.caseMode = meowCaseMode.LOWER;
            this.myMeowHonk.requestRefresh();
          }
        })
      } // Text options

      if (meowNameBlock.dateTypes.includes(this.obj.item.type) || meowNameBlock.timeTypes.includes(this.obj.item.type)) {
        menuTitle({ title: $r('app.string.block_menu_date_options') })
        menuButton({
          text: `󰛌  ${resource2String($r('app.string.block_date_default_builder'), this.context)}`, onClickAction: () => {
            this.obj.item.dateTimeCustomFormat = false;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰅌  ${resource2String($r('app.string.block_date_custom_builder'), this.context)}`, onClickAction: () => {
            this.obj.item.dateTimeCustomFormat = true;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰀫  ${resource2String($r('app.string.block_date_fixed_length'), this.context)}`, onClickAction: () => {
            this.obj.item.dateFixedLength = true;
            this.myMeowHonk.requestRefresh();
          }
        })
        menuButton({
          text: `󰀷  ${resource2String($r('app.string.block_date_var_length'), this.context)}`, onClickAction: () => {
            this.obj.item.dateFixedLength = false;
            this.myMeowHonk.requestRefresh();
          }
        })
      } // Date options

      menuTitle({ title: $r('app.string.block_dangerous') })
      Text(`󰀁  ${resource2String($r('app.string.block_delete'), this.context)}`)
        .fontColor($r('sys.color.warning'))
        .onClick(() => {
          this.myMeowHonk.blocks.splice(this.obj.index, 1);
          this.myMeowHonk.requestRefresh();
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
struct meowTextInput {
  @Param @Require onChangeAction: (e: string) => void;
  @Param @Require placeholder: ResourceStr;
  @Param text: string = '';
  @Param @Once inType: InputType = InputType.Normal;

  build() {
    TextInput({ text: this.text, placeholder: this.placeholder })
      .onChange((e) => {
        if (this.onChangeAction) {
          this.onChangeAction(e);
        }
      })
      .type(this.inType)
      .caretColor($r('app.color.meow_brand'))
      .selectedBackgroundColor($r('sys.color.font'))
      .textAlign(TextAlign.Center)
      .constraintSize({ minWidth: 20 })
      .borderRadius(5)
      .padding(defaultCompactInputPadding)
      .width('auto')
  }
}