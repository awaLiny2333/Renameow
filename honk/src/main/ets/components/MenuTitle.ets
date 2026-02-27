@ComponentV2
struct menuTitle {
  @Param @Require title: ResourceStr;

  build() {
    Text(this.title)
      .fontWeight(FontWeight.Bolder)
      .opacity(0.4)
      .padding(8)
  }
}

export default menuTitle;