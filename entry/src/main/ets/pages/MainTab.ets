// MainTab.ets
import router from '@ohos.router';

// ✅ 注意：只 TasksPage 由你实现，其他页面为占位（队友后续替换）
import { TasksPage } from './TasksPage';
import { CalendarPage } from './CalendarPage'; // 队友开发
import { StatisticsPage } from './StatisticsPage'; // 队友开发
import { MinePage } from './MinePage'; // 队友开发

@Entry
@Component
struct MainTab {
  private controller: TabsController = new TabsController();

  @Builder
  taskTabBuilder() {
    Column() {
      Image($r('app.media.icon_task'))
        .width(24)
        .height(24)
      Text($r('app.string.tab_tasks'))
        .fontSize(10)
    }
  }

  @Builder
  calendarTabBuilder() {
    Column() {
      Image($r('app.media.icon_calendar'))
        .width(24)
        .height(24)
      Text($r('app.string.tab_calendar'))
        .fontSize(10)
    }
  }

  @Builder
  statsTabBuilder() {
    Column() {
      Image($r('app.media.icon_stats'))
        .width(24)
        .height(24)
      Text($r('app.string.tab_stats'))
        .fontSize(10)
    }
  }

  @Builder
  mineTabBuilder() {
    Column() {
      Image($r('app.media.icon_user'))
        .width(24)
        .height(24)
      Text($r('app.string.tab_mine'))
        .fontSize(10)
    }
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
        // 任务 Tab
        TabContent() {
          TasksPage()
        }
        .tabBar(this.taskTabBuilder())

        // 日历 Tab（占位）
        TabContent() {
          CalendarPage()
        }
        .tabBar(this.calendarTabBuilder())

        // 统计 Tab（占位）
        TabContent() {
          StatisticsPage()
        }
        .tabBar(this.statsTabBuilder())

        // 我的 Tab（占位）
        TabContent() {
          MinePage()
        }
        .tabBar(this.mineTabBuilder())
      }
      .barHeight(56)
      .width('100%')
      .height('100%')
    }
  }
}