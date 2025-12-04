import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { LocalTaskService } from '../services/LocalTaskService';
import { BoxedTask } from '../model/TaskModel';
import { BusinessError } from '@kit.BasicServicesKit';

@Component
export struct TasksPage {
  @State tasks: BoxedTask[] = [];
  @State filteredTasks: BoxedTask[] = [];
  @State searchText: string = '';
  @State showCompleted: boolean = true;
  @State sortBy: 'time' | 'priority' = 'time';

  async aboutToAppear() {
    this.refreshData();
  }

  async refreshData() {
    this.tasks = await LocalTaskService.getInstance().getTasks();
    this.filterAndSort();
  }

  filterAndSort() {
    let temp = this.tasks;
    if (this.searchText) {
      temp = temp.filter(t => t.title.includes(this.searchText));
    }
    if (!this.showCompleted) {
      temp = temp.filter(t => !t.completed);
    }
    temp.sort((a, b) => {
      if (this.sortBy === 'priority') {
        const pMap: Record<string, number> = { '高': 3, '中': 2, '低': 1, '无': 0 };
        return pMap[b.priority] - pMap[a.priority];
      } else {
        return parseInt(b.id) - parseInt(a.id);
      }
    });
    this.filteredTasks = [...temp];
  }

  @Builder
  TaskItem(task: BoxedTask) {
    Row() {
      Checkbox({ name: 'completed', group: 'tasks' })
        .select(task.completed)
        .selectedColor('#D81E06')
        .onChange(async (val) => {
          task.completed = val;
          await LocalTaskService.getInstance().updateTask(task);
          this.refreshData();
        })

      Column() {
        Text(task.title)
          .fontSize(16)
          .decoration({ type: task.completed ? TextDecorationType.LineThrough : TextDecorationType.None, color: '#999' })
          .fontColor(task.completed ? '#999' : '#333')

        Row() {
          Text(task.listName).fontSize(12).fontColor('#666').backgroundColor('#F0F0F0').padding(4).borderRadius(4)
          if(task.dueDate) Text(`📅 ${task.dueDate.split('T')[0]}`).fontSize(12).fontColor('#666').margin({ left: 8 })
          if(task.priority !== '无') Text(`❗${task.priority}`).fontSize(12).fontColor('#D81E06').margin({ left: 8 })
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 10 })

      if (!task.completed) {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Text('🍅').fontSize(20)
        }
        .width(40)
        .height(40)
        .backgroundColor('#FFF0F0')
        .onClick(() => {
          try {
            router.pushUrl({
              url: 'pages/PomodoroTimerPage',
              params: { taskId: task.id }
            });
          } catch (err) {
            console.error(`Router failed: ${(err as BusinessError).message}`);
          }
        })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ bottom: 10 })
    .gesture(
      LongPressGesture()
        .onAction(() => {
          try {
            promptAction.showDialog({
              title: '删除任务',
              message: '确定要删除这个任务吗？',
              buttons: [
                { text: '取消', color: '#666666' },
                { text: '删除', color: '#FF0000' }
              ]
            }).then(async (data) => {
              if (data.index === 1) {
                await LocalTaskService.getInstance().deleteTask(task.id);
                this.refreshData();
              }
            });
          } catch (e) {
            console.error('Dialog failed', e);
          }
        })
    )
  }

  build() {
    Column() {
      Row() {
        Search({ placeholder: '搜索任务...' })
          .onChange((value) => {
            this.searchText = value;
            this.filterAndSort();
          })
          .layoutWeight(1)

        Button('清单')
          .fontSize(12)
          .height(30)
          .backgroundColor('#F0F0F0')
          .fontColor('#333')
          .margin({ left: 8 })
          .onClick(() => {
            try {
              router.pushUrl({ url: 'pages/ListManagementPage' });
            } catch (e) {}
          })
      }
      .padding(12)

      Row() {
        Text(this.sortBy === 'time' ? '按时间 ⬇' : '按优先级 ⬇')
          .fontSize(14)
          .fontColor('#666')
          .onClick(() => {
            this.sortBy = this.sortBy === 'time' ? 'priority' : 'time';
            this.filterAndSort();
          })

        Blank()

        Toggle({ type: ToggleType.Switch, isOn: !this.showCompleted })
          .onChange((isOn) => {
            this.showCompleted = !isOn;
            this.filterAndSort();
          })
          .scale({ x: 0.8, y: 0.8 })
        Text('隐藏完成').fontSize(12).fontColor('#666')
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      List() {
        ForEach(this.filteredTasks, (task: BoxedTask) => {
          ListItem() {
            this.TaskItem(task)
          }
        }, (item: BoxedTask) => item.id)
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#F5F5F5')

      Button('+')
        .type(ButtonType.Circle)
        .width(60)
        .height(60)
        .fontSize(30)
        .backgroundColor('#D81E06')
        .position({ x: '80%', y: '85%' })
        .onClick(() => {
          try {
            router.pushUrl({ url: 'pages/AddTaskPage' });
          } catch (e) {
            console.error('Router failed', e);
          }
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}