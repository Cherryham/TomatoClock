// TaskListItem.ets
import { Task } from '../model/TaskModel';
import router from '@ohos.router';

interface ListItemPaddingOptions {
  top: number;
  bottom: number;
  left: number;
  right: number;
}

@Component
export struct TaskListItem {
  private task: Task = {} as Task;
  private onTaskToggle: (id: string, completed: boolean) => void = () => {
  };

  build() {
    Row() {
      // 左侧勾选框
      Checkbox({
        name: 'task-complete'
      })
        .select(this.task.completed)
        .onChange((isChecked: boolean) => {
          this.onTaskToggle(this.task.id, isChecked);
        })
        .width(24)
        .height(24)
        .margin({ right: 12 })

      // 中间任务信息
      Column() {
        // 标题（高亮）
        Text(this.task.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Start)
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 辅助信息（弱化）
        if (this.task.listId || this.task.focusMinutes || this.task.estimatedPomodoros) {
          Text(`${this.getPriorityText()} | ${this.task.focusMinutes}分钟 | ${this.task.estimatedPomodoros}个番茄`)
            .fontSize(12)
            .fontColor('#999999')
            .textAlign(TextAlign.Start)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 右侧：到期日 + 番茄按钮
      Column() {
        // 到期日
        if (this.task.dueDate) {
          Text(this.formatDueDate(this.task.dueDate))
            .fontSize(12)
            .fontColor('#666666')
            .margin({ bottom: 8 })
        }

        // 番茄计时按钮
        if (!this.task.completed) {
          Image($r('app.media.icon_pomodoro'))
            .width(24)
            .height(24)
            .onClick(() => {
              // 跳转到计时页面，携带任务ID和专注时长
              router.pushUrl({
                url: 'pages/PomodoroSessionPage',
                params: {
                  taskId: this.task.id,
                  focusMinutes: this.task.focusMinutes
                }
              });
            })
        }
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({
      top: 12,
      bottom: 12,
      left: 16,
      right: 16
    } as ListItemPaddingOptions)
    .borderRadius(8)
    .backgroundColor(this.task.completed ? '#f5f5f5' : '#ffffff')
  }

  // 格式化到期日为 MM-DD
  private formatDueDate(isoString: string): string {
    const date = new Date(isoString);
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${month}-${day}`;
  }

  // 获取优先级文本（用于未来扩展，当前暂不显示）
  private getPriorityText(): string {
    switch (this.task.priority) {
      case 3:
        return '高';
      case 2:
        return '中';
      case 1:
        return '低';
      default:
        return '无';
    }
  }
}