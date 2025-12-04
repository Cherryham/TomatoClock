import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { LocalTaskService } from '../services/LocalTaskService';
import { BoxedTask, TaskList } from '../model/TaskModel';
import { BusinessError } from '@kit.BasicServicesKit';
// 引入曲线库用于动画
import { curves } from '@kit.ArkUI';

// 1. 数据结构
interface TaskGroup {
  key: string;
  title: string;
  tasks: BoxedTask[];
  isExpanded: boolean;
}

@Component
export struct TasksPage {
  // --- 原有状态 ---
  @State tasks: BoxedTask[] = [];
  @State groupedTasks: TaskGroup[] = [];
  @State isSearchExpanded: boolean = false;
  @State searchText: string = '';

  // --- 新增状态：控制抽屉和筛选 ---
  @State isDrawerOpen: boolean = false; // 控制侧边栏开关
  @State taskLists: TaskList[] = [];    // 所有清单数据
  @State currentListFilter: string = 'all'; // 当前选中的清单ID
  @State currentListTitle: string = '全部'; // 当前显示的标题

  async aboutToAppear() {
    this.refreshData();
  }

  async refreshData() {
    this.tasks = await LocalTaskService.getInstance().getTasks();
    // 获取清单列表用于抽屉展示
    this.taskLists = await LocalTaskService.getInstance().getTaskLists();
    this.groupTasks();
  }

  // 修改后的分组逻辑：支持按清单筛选
  groupTasks() {
    const todayStr = new Date().toISOString().split('T')[0];

    const tempGroups: TaskGroup[] = [
      { key: 'today', title: '今日', tasks: [], isExpanded: true },
      { key: 'pending', title: '待定', tasks: [], isExpanded: true },
      { key: 'completed', title: '已完成', tasks: [], isExpanded: true }
    ];

    // 1. 先筛选清单
    let source = this.tasks;
    if (this.currentListFilter !== 'all') {
      source = source.filter(t => t.listId === this.currentListFilter);
    }

    // 2. 再筛选搜索词
    if (this.searchText) {
      source = source.filter(t => t.title.includes(this.searchText));
    }

    // 3. 分组
    source.forEach(task => {
      if (task.completed) {
        tempGroups[2].tasks.push(task);
      } else {
        const taskDate = task.dueDate ? task.dueDate.split('T')[0] : '';
        if (taskDate === todayStr) {
          tempGroups[0].tasks.push(task);
        } else {
          tempGroups[1].tasks.push(task);
        }
      }
    });

    this.groupedTasks = tempGroups;
  }

  // 辅助：计算清单任务数
  getCountForList(listId: string): number {
    if (listId === 'all') return this.tasks.length;
    return this.tasks.filter(t => t.listId === listId).length;
  }

  formatDateDisplay(isoDate?: string): string {
    if (!isoDate) return '';
    const date = new Date(isoDate);
    const today = new Date();

    if (date.toDateString() === today.toDateString()) {
      return '今天';
    }
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    if (date.toDateString() === tomorrow.toDateString()) {
      return '明天';
    }
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  toggleGroup(index: number) {
    this.groupedTasks[index].isExpanded = !this.groupedTasks[index].isExpanded;
    this.groupedTasks = [...this.groupedTasks];
  }

  // --- 新增：抽屉单项组件 ---
  @Builder
  DrawerItem(id: string, name: string, isInbox: boolean = false) {
    Row() {
      // 图标逻辑
      if (id === 'all') {
        // 模拟“全部”图标（红色四方块）
        Row() {
          Grid() {
            GridItem().backgroundColor('#D81E06').borderRadius(1)
            GridItem().backgroundColor('#D81E06').borderRadius(1)
            GridItem().backgroundColor('#D81E06').borderRadius(1)
            GridItem().backgroundColor('#D81E06').borderRadius(1)
          }
          .columnsTemplate('1fr 1fr').rowsTemplate('1fr 1fr').columnsGap(2).rowsGap(2)
          .width(14).height(14)
        }.width(24).justifyContent(FlexAlign.Start)
      } else if (isInbox) {
        // 收集箱图标
        Text('🏷️').fontSize(16).fontColor('#666').width(24)
      } else {
        // 普通清单图标
        Text('🔖').fontSize(16).fontColor('#5C6BC0').width(24)
      }

      Text(name)
        .fontSize(16)
        .fontColor('#333')
        .fontWeight(this.currentListFilter === id ? FontWeight.Bold : FontWeight.Regular)
        .layoutWeight(1)
        .margin({ left: 8 })

      Text(this.getCountForList(id).toString())
        .fontSize(14)
        .fontColor('#999')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 16, bottom: 16 })
    .backgroundColor(this.currentListFilter === id ? '#FFF0F0' : Color.Transparent) // 选中高亮
    .onClick(() => {
      this.currentListFilter = id;
      this.currentListTitle = name;
      this.groupTasks(); // 重新筛选
      // 关闭抽屉
      animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
        this.isDrawerOpen = false;
      });
    })
  }

  // --- 新增：抽屉内容布局 ---
  @Builder
  DrawerContent() {
    Column() {
      // 1. 顶部头像区 (修复了 overlay 报错，改用 Stack)
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Circle({ width: 50, height: 50 }).fill('#F0F0F0')
          Text('👤').fontSize(24)
        }
        .margin({ right: 16 })

        Column() {
          Text('点击登录')
            .fontSize(18).fontWeight(FontWeight.Medium).fontColor('#333')
          Text('同步数据，多端共享')
            .fontSize(12).fontColor('#999').margin({ top: 4 })
        }.alignItems(HorizontalAlign.Start)

        Blank()
        Text('›').fontSize(24).fontColor('#CCC')
      }
      .width('100%')
      .padding({ top: 40, bottom: 20, left: 20, right: 20 })

      // 2. 清单列表
      Scroll() {
        Column() {
          // 全部
          this.DrawerItem('all', '全部')

          Divider().color('#F5F5F5').margin({ top: 4, bottom: 4 })

          // 动态清单
          ForEach(this.taskLists, (list: TaskList) => {
            if (list.id === 'default') {
              this.DrawerItem(list.id, '收集箱', true)
            } else {
              this.DrawerItem(list.id, list.name)
            }
          })
        }
      }
      .layoutWeight(1)
      .width('100%')

      // 3. 底部操作栏
      Row() {
        Row() {
          Text('+').fontSize(20).margin({ right: 4 })
          Text('创建清单').fontSize(16)
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
        .onClick(() => {
          try {
            promptAction.showDialog({
              title: '新建清单',
              message: '请输入清单名称',
              buttons: [{ text: '取消', color: '#666' }, { text: '创建', color: '#D81E06' }]
            }).then((data) => {
              if (data.index === 1) {
                LocalTaskService.getInstance().addTaskList(`清单 ${new Date().getSeconds()}`);
                this.refreshData();
              }
            })
          } catch(e) {}
        })

        Divider().vertical(true).height(20).color('#EEE')

        Row() {
          Text('⚙').fontSize(16).margin({ right: 4 })
          Text('管理清单').fontSize(16)
        }
        .layoutWeight(1).justifyContent(FlexAlign.Center)
        .onClick(() => {
          try { router.pushUrl({ url: 'pages/ListManagementPage' }); } catch(e){}
        })
      }
      .width('100%')
      .height(60)
      .border({ width: { top: 1 }, color: '#F5F5F5' })
      .backgroundColor(Color.White)
    }
    .width('85%')
    .height('100%')
    .backgroundColor(Color.White)
  }

  // --- 原有 Builder 保持不变 ---
  @Builder
  GroupHeader(group: TaskGroup, index: number) {
    Row() {
      Text(`${group.title} (${group.tasks.length})`)
        .fontSize(14)
        .fontColor('#666')
        .fontWeight(FontWeight.Medium)
      Blank()
      Text(group.isExpanded ? '⌄' : '›')
        .fontSize(20)
        .fontColor('#999')
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 4 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 8 })
    .backgroundColor('#F9F9F9')
    .onClick(() => {
      this.toggleGroup(index);
    })
    .animation({ duration: 300 })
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
        .margin({ right: 12 })

      Column() {
        Row() {
          Text(task.title)
            .fontSize(16)
            .fontWeight(FontWeight.Regular)
            .fontColor(task.completed ? '#AAA' : '#333')
            .decoration({ type: task.completed ? TextDecorationType.LineThrough : TextDecorationType.None })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          // 仅在“全部”视图下显示清单名称
          if (this.currentListFilter === 'all') {
            Text(`(${task.listName})`)
              .fontSize(14)
              .fontColor('#999')
              .margin({ left: 4 })
          }
        }
        .width('100%')

        Row() {
          Text(`每次:${task.focusMinutes}分钟`)
            .fontSize(12)
            .fontColor('#999')
          Text(` (预计:0/${task.pomodoros})`)
            .fontSize(12)
            .fontColor('#999')
        }
        .width('100%')
        .margin({ top: 4 })

        if (task.completed) {
          Text('完成时间: 刚刚')
            .fontSize(12).fontColor('#AAA').margin({top: 2})
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column() {
        Text(this.formatDateDisplay(task.dueDate))
          .fontSize(12)
          .fontColor(task.completed ? '#AAA' : (this.formatDateDisplay(task.dueDate) === '今天' ? '#D81E06' : '#999'))
          .margin({ bottom: 8 })

        if (!task.completed) {
          Image($r('app.media.icon_pomodoro'))
            .width(28)
            .height(28)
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
      .alignItems(HorizontalAlign.End)
      .justifyContent(FlexAlign.Center)
      .width(60)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(Color.White)
    .gesture(
      LongPressGesture()
        .onAction(() => {
          try {
            promptAction.showDialog({
              title: '删除任务',
              message: `确定要删除 "${task.title}" 吗？`,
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
          } catch (e) {}
        })
    )
  }

  build() {
    Stack({ alignContent: Alignment.Start }) {

      // --- 层级 1: 主页面内容 ---
      Column() {
        // 顶部导航栏
        Row() {
          Image($r('app.media.icon_menu'))
            .width(24)
            .height(24)
            .fillColor('#666666')
            .onClick(() => {
              animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
                this.isDrawerOpen = true;
              });
            })

          Text(this.currentListTitle)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333')
            .margin({ left: 16 })

          Blank()

          if (!this.isSearchExpanded) {
            Image($r('app.media.icon_search'))
              .width(24)
              .height(24)
              .margin({ right: 20 })
              .onClick(() => this.isSearchExpanded = true)
          } else {
            TextInput({ placeholder: '搜索...', text: this.searchText })
              .width(150)
              .height(35)
              .margin({ right: 10 })
              .onChange((val) => {
                this.searchText = val;
                this.groupTasks();
              })
            Text('✕').fontSize(18).onClick(() => {
              this.isSearchExpanded = false;
              this.searchText = '';
              this.groupTasks();
            }).margin({ right: 10 })
          }

          Text('⋮')
            .fontSize(24)
            .fontColor('#666')
            .onClick(() => {
              promptAction.showToast({ message: '更多功能开发中...' });
            })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .shadow({ radius: 2, color: '#F0F0F0', offsetY: 1 })
        .zIndex(10)

        // 任务列表
        List() {
          ForEach(this.groupedTasks, (group: TaskGroup, index: number) => {
            if (group.tasks.length > 0 || group.key !== 'hidden_empty') {
              ListItemGroup({ header: this.GroupHeader(group, index) }) {
                if (group.isExpanded) {
                  ForEach(group.tasks, (task: BoxedTask) => {
                    ListItem() {
                      this.TaskItem(task)
                    }
                    .border({ width: { bottom: 1 }, color: '#F5F5F5' })
                    .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
                  }, (item: BoxedTask) => item.id)
                }
              }
            }
          }, (group: TaskGroup) => group.key)
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Color.White)
        .scrollBar(BarState.Auto)
      }
      .width('100%')
      .height('100%')

      // --- 层级 2: 黑色遮罩层 ---
      if (this.isDrawerOpen) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000')
          .opacity(0.5)
          .zIndex(100)
          .transition(TransitionEffect.OPACITY.animation({ duration: 300 }))
          .onClick(() => {
            animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
              this.isDrawerOpen = false;
            });
          })
      }

      // --- 层级 3: 侧滑抽屉内容 ---
      if (this.isDrawerOpen) {
        Column() {
          this.DrawerContent()
        }
        .width('100%')
        .height('100%')
        .alignItems(HorizontalAlign.Start)
        .zIndex(101)
        // 修复了之前的报错，使用 move(TransitionEdge.START)
        .transition(TransitionEffect.move(TransitionEdge.START).animation({ duration: 300, curve: Curve.EaseOut }))
      }

      // FAB 悬浮按钮 (仅在抽屉关闭时可用)
      if (!this.isDrawerOpen) {
        Button('+')
          .type(ButtonType.Circle)
          .width(56)
          .height(56)
          .fontSize(32)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#FF5252')
          .shadow({ radius: 6, color: '#00000033', offsetY: 4 })
          .position({ x: '80%', y: '85%' })
          .onClick(() => {
            try {
              router.pushUrl({ url: 'pages/AddTaskPage' });
            } catch (e) {
              console.error('Router failed', e);
            }
          })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}