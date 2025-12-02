// TasksPage.ets
import { Task } from '../model/TaskModel';
import { LocalTaskService } from '../services/LocalTaskService';
import { isDueTomorrow, isDueOnOrAfterDayAfterTomorrow } from '../utils/DateUtils';
import { TaskListItem } from '../components/TaskListItem';
import router from '@ohos.router';

interface GroupedTasks {
  tomorrow: Task[];
  later: Task[];
  completed: Task[];
}

interface PaddingOptions {
  left: number;
  right: number;
  top: number;
  bottom: number;
}

interface TextPaddingOptions {
  left: number;
  top: number;
  bottom: number;
}

// 初始化服务（单例）
const taskService = new LocalTaskService(getContext());

@Entry
@Component
export struct TasksPage {
  @State tasks: Task[] = [];
  @State searchKeyword: string = '';
  @State sortBy: 'dueDate' | 'priority' = 'dueDate'; // 当前仅支持按日期排序

  aboutToAppear() {
    this.loadTasks();
  }

  private async loadTasks() {
    try {
      await taskService.init();
      const allTasks = await taskService.getAllTasks();
      this.tasks = allTasks;
    } catch (error) {
      console.error('Failed to load tasks:', error);
    }
  }

  private onTaskToggle = async (id: string, completed: boolean) => {
    const task = this.tasks.find(t => t.id === id);
    if (task) {
      task.completed = completed;
      if (completed) {
        task.completedAt = new Date().toISOString();
      } else {
        task.completedAt = undefined;
      }
      await taskService.updateTask(task);
      // 重新加载以确保分组正确（简单实现）
      this.loadTasks();
    }
  };

  // 分组逻辑
  private getGroupedTasks(): GroupedTasks {
    const filtered = this.tasks.filter(task =>
    task.title.toLowerCase().includes(this.searchKeyword.toLowerCase())
    );

    const tomorrow: Task[] = [];
    const later: Task[] = [];
    const completed: Task[] = [];

    filtered.forEach(task => {
      if (task.completed) {
        completed.push(task);
      } else if (task.dueDate && isDueTomorrow(task.dueDate)) {
        tomorrow.push(task);
      } else if (task.dueDate && isDueOnOrAfterDayAfterTomorrow(task.dueDate)) {
        later.push(task);
      } else {
        // 无到期日或今天到期的任务，暂时归入“待定”（根据你需求可调整）
        later.push(task);
      }
    });

    // 排序：按到期日升序（未来可扩展）
    const sortTasks = (a: Task, b: Task) => {
      if (!a.dueDate) {
        return 1;
      }
      if (!b.dueDate) {
        return -1;
      }
      return a.dueDate.localeCompare(b.dueDate);
    };

    tomorrow.sort(sortTasks);
    later.sort(sortTasks);
    completed.sort((a, b) => (b.completedAt || '').localeCompare(a.completedAt || ''));

    return { tomorrow, later, completed };
  }

  build() {
    Column() {
      // 顶部控制栏
      Row() {
        TextInput({
          placeholder: $r('app.string.search_tasks'),
          text: this.searchKeyword
        })
          .onChange((value: string) => {
            this.searchKeyword = value;
          })
          .width(200)
          .height(36)
          .borderRadius(8)
          .backgroundColor('#f0f0f0')
          .margin({ right: 12 })

        // 排序下拉（简化为图标，未来可扩展）
        Image($r('app.media.icon_sort'))
          .width(20)
          .height(20)
          .onClick(() => {
            // 切换排序（当前仅一种，预留扩展）
            this.sortBy = this.sortBy === 'dueDate' ? 'priority' : 'dueDate';
            this.loadTasks(); // 实际应重排而非重载
          })
      }
      .padding({
        left: 16,
        right: 16,
        top: 12,
        bottom: 8
      })
      .width('100%')

      // 任务列表
      List() {
        // 明日
        if (this.getGroupedTasks().tomorrow.length > 0) {
          ListItem() {
            Text($r('app.string.tomorrow'))
              .fontSize(14)
              .fontColor('#666666')
              .padding({ left: 16, top: 8, bottom: 8 })
              .width('100%')
          }
          .sticky(Sticky.Normal)

          ForEach(this.getGroupedTasks().tomorrow, (task: Task) => {
            ListItem() {
              TaskListItem({ task: task, onTaskToggle: this.onTaskToggle })
            }
          }, (item: Task) => item.id)
        }
        // 待定（≥后天 + 无日期）
        if (this.getGroupedTasks().later.length > 0) {
          ListItem() {
            Text($r('app.string.pending'))
              .fontSize(14)
              .fontColor('#666666')
              .padding({ left: 16, top: 8, bottom: 8 })
              .width('100%')
          }
          .sticky(Sticky.Normal)

          ForEach(this.getGroupedTasks().later, (task: Task) => {
            ListItem() {
              TaskListItem({ task: task, onTaskToggle: this.onTaskToggle })
            }
          }, (item: Task) => item.id)
        }

        // 已完成
        if (this.getGroupedTasks().completed.length > 0) {
          ListItem() {
            Text($r('app.string.completed'))
              .fontSize(14)
              .fontColor('#666666')
              .padding({ left: 16, top: 8, bottom: 8 })
              .width('100%')
          }
          .sticky(Sticky.Normal)

          ForEach(this.getGroupedTasks().completed, (task: Task) => {
            ListItem() {
              TaskListItem({ task: task, onTaskToggle: this.onTaskToggle })
            }
          }, (item: Task) => item.id)
        }

        // 空状态
        if (this.tasks.length === 0) {
          ListItem() {
            Column() {
              Text($r('app.string.no_tasks'))
                .fontSize(16)
                .fontColor('#999999')
                .margin({ top: 40 })
            }
            .width('100%')
            .height('100%')
          }
        }
      }
      .listDirection(Axis.Vertical)
      .divider({ strokeWidth: 1, color: '#eeeeee' })
      .scrollBar(BarState.Off)
      .width('100%')
      .layoutWeight(1)

      // 浮动按钮
      Button($r('app.string.add_task'), { type: ButtonType.Capsule, stateEffect: true })
        .width(56)
        .height(56)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .backgroundColor('#ff6b6b')
        .fontColor('#ffffff')
        .position({ x: '85%', y: '80%' })
        .onClick(() => {
          router.pushUrl({ url: 'pages/AddTaskPage' });
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f9f9f9')
  }
}