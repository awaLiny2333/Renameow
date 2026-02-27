import { defaultMenuItemRadius } from '../catstypicalframework/utils/ui';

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

export default menuButton;