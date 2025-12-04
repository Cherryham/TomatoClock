import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { LocalTaskService } from '../services/LocalTaskService';
import { BoxedTask, TaskList, TaskUtils, TaskPriority } from '../model/TaskModel';

@Entry
@Component
export default struct AddTaskPage {
  @State title: string = '';
  @State lists: TaskList[] = [];
  @State selectedListIndex: number = 0;
  @State priority: TaskPriority = '无';
  @State focusMinutes: number = 25;
  @State dueDate: Date = new Date();

  private priorities: TaskPriority[] = ['无', '低', '中', '高'];

  async aboutToAppear() {
    this.lists = await LocalTaskService.getInstance().getTaskLists();
    if (this.lists.length === 0) {
      this.lists = [{id: 'default', name: '默认清单'}];
    }
  }

  async saveTask() {
    if (!this.title.trim()) {
      try {
        promptAction.showToast({ message: '请输入任务标题' });
      } catch(e) {}
      return;
    }

    const targetList = this.lists[this.selectedListIndex] || this.lists[0];

    const task: BoxedTask = {
      id: TaskUtils.generateId(),
      title: this.title,
      listId: targetList.id,
      listName: targetList.name,
      priority: this.priority,
      repeat: '不重复',
      dueDate: this.dueDate.toISOString(),
      focusMinutes: this.focusMinutes,
      pomodoros: 1,
      completed: false
    };

    await LocalTaskService.getInstance().addTask(task);

    try {
      router.back();
    } catch (e) {}
  }

  build() {
    Column() {
      Row() {
        Text('取消')
          .fontColor('#666')
          .onClick(() => {
            try { router.back() } catch(e){}
          })
        Text('新建任务').fontSize(18).fontWeight(FontWeight.Bold)
        Text('保存').fontColor('#D81E06').onClick(() => this.saveTask())
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .padding(16)
      .backgroundColor(Color.White)

      Scroll() {
        Column({ space: 20 }) {
          TextInput({ placeholder: '准备做什么？', text: this.title })
            .fontSize(20)
            .backgroundColor(Color.Transparent)
            .onChange((val) => this.title = val)

          Divider()

          Row() {
            Text('清单').width(80).fontColor('#666')
            if (this.lists.length > 0) {
              Select(this.lists.map(l => ({ value: l.name } as SelectOption)))
                .value(this.lists[this.selectedListIndex]?.name || '默认清单')
                .onSelect((index) => this.selectedListIndex = index)
            }
          }.width('100%')

          Row() {
            Text('优先级').width(80).fontColor('#666')
            Select(this.priorities.map(p => ({ value: p } as SelectOption)))
              .value(this.priority)
              .onSelect((index) => this.priority = this.priorities[index])
          }.width('100%')

          Row() {
            Text('专注时长').width(80).fontColor('#666')
            Counter() {
              Text(`${this.focusMinutes} 分钟`).fontSize(16)
            }
            .onInc(() => { if(this.focusMinutes < 120) this.focusMinutes += 5 })
            .onDec(() => { if(this.focusMinutes > 5) this.focusMinutes -= 5 })
          }.width('100%')

          Row() {
            Text('截止日期').width(80).fontColor('#666')
            Text(`${this.dueDate.getFullYear()}-${(this.dueDate.getMonth()+1).toString().padStart(2,'0')}-${this.dueDate.getDate().toString().padStart(2,'0')}`)
              .fontSize(16)
              .onClick(() => {
                DatePickerDialog.show({
                  start: new Date(),
                  end: new Date("2100-12-31"),
                  selected: this.dueDate,
                  onAccept: (value: DatePickerResult) => {
                    if (value.year !== undefined && value.month !== undefined && value.day !== undefined) {
                      this.dueDate.setFullYear(value.year, value.month, value.day);
                      this.dueDate = new Date(this.dueDate);
                    }
                  }
                })
              })
          }.width('100%')

        }
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .margin(16)
      }
    }
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}