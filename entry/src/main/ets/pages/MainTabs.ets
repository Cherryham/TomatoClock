import { TasksPage } from './TasksPage'; // 引用名为 TasksPage 的组件

@Entry
@Component
struct MainTabs {
  @State currentIndex: number = 0;

  // 重新进入页面时，通知任务列表刷新
  onPageShow() {
    // 这里使用 @State 或 EventHub 刷新较复杂
    // 简单起见，TasksPage 的 aboutToAppear 会处理初始加载
    // 如果需要添加任务返回后刷新，建议使用 router 传参或 LocalStorage，
    // 或者简单地利用组件重绘。
  }

  @Builder
  TabBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontColor(this.currentIndex === index ? '#D81E06' : '#999')
        .fontSize(12)
        .margin({ top: 4 })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
  }

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        // 这里直接实例化组件
        TasksPage()
      }
      .tabBar(this.TabBuilder('任务', 0))

      TabContent() {
        Column() { Text("日历 (Coming Soon)") }.justifyContent(FlexAlign.Center).height('100%')
      }
      .tabBar(this.TabBuilder('日历', 1))

      TabContent() {
        Column() { Text("统计 (Coming Soon)") }.justifyContent(FlexAlign.Center).height('100%')
      }
      .tabBar(this.TabBuilder('统计', 1))
      TabContent() {
        Column() { Text("我的 (Coming Soon)") }.justifyContent(FlexAlign.Center).height('100%')
      }
      .tabBar(this.TabBuilder('我的', 1))
      // ... 其他 Tab
    }
    .onChange((index) => {
      this.currentIndex = index;
    })
  }
}