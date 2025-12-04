// components/PomodoroDisplay.ets
@Entry
@Component
export struct PomodoroDisplay {
  @Prop timeText: string = '25:00';
  @Prop statusText: string = '准备开始';

  build() {
    Column() {
      Text(this.timeText)
        .fontSize(60)
        .fontWeight(FontWeight.Bold)
        .fontFamily('monospace')
        .margin({ bottom: 16 })

      Text(this.statusText)
        .fontSize(20)
        .fontColor('#666')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}