import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { LocalTaskService } from '../services/LocalTaskService';
import { TaskList } from '../model/TaskModel';

@Entry
@Component
export default struct ListManagementPage {
  @State lists: TaskList[] = [];

  async aboutToAppear() {
    this.refresh();
  }

  async refresh() {
    this.lists = await LocalTaskService.getInstance().getTaskLists();
  }

  build() {
    Column() {
      Row() {
        Image($r('app.media.icon_return')).width(24).height(24).onClick(() => {
          try { router.back() } catch(e){}
        })
        Text('清单管理').fontSize(18).fontWeight(FontWeight.Bold).margin({ left: 16 })
        Blank()
        Text('新建').fontColor('#D81E06').onClick(() => {
          try {
            promptAction.showDialog({
              title: '新建清单',
              message: '确定创建一个新的随机清单吗？(简化演示)',
              buttons: [{ text: '取消', color: '#666' }, { text: '创建', color: '#D81E06' }]
            }).then((data) => {
              if (data.index === 1) {
                LocalTaskService.getInstance().addTaskList(`清单 ${new Date().getSeconds()}`);
                this.refresh();
              }
            })
          } catch(e) {}
        })
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)

      List() {
        ForEach(this.lists, (list: TaskList) => {
          ListItem() {
            Row() {
              Text(list.name).fontSize(16).layoutWeight(1)
              if (list.id !== 'default') {
                Text('删除')
                  .fontColor(Color.Red)
                  .onClick(() => {
                    try {
                      promptAction.showDialog({
                        title: '删除清单',
                        message: '该清单下的任务将移动至默认清单，确定删除？',
                        buttons: [{ text: '取消', color: '#666' }, { text: '删除', color: '#F00' }]
                      }).then(async (data) => {
                        if (data.index === 1) {
                          await LocalTaskService.getInstance().deleteTaskList(list.id);
                          this.refresh();
                        }
                      })
                    } catch(e) {}
                  })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .margin({ bottom: 1 })
          }
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')
    }
    .backgroundColor('#F5F5F5')
  }
}