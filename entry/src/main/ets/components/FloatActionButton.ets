// components/FloatActionButton.ets
@Entry
@Component
export struct FloatActionButton {
  @Prop onClick: () => void = () => {};

  build() {
    Button('+')
      .width(56)
      .height(56)
      .fontSize(24)
      .backgroundColor('#FF6B6B')
      .borderRadius(28)
      .position({ x: '85%', y: '80%' })
      .onClick(this.onClick)
  }
}