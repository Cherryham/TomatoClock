import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { LocalTaskService } from '../services/LocalTaskService';
import { BoxedTask } from '../model/TaskModel';
import { BusinessError } from '@kit.BasicServicesKit';

@Entry
@Component
export default struct PomodoroTimerPage {
  @State task: BoxedTask | null = null;
  @State totalTime: number = 25 * 60;
  @State remainingTime: number = 25 * 60;
  @State isRunning: boolean = false;
  @State isFocusMode: boolean = true;
  timerId: number = -1;

  async aboutToAppear() {
    try {
      const params = router.getParams() as Record<string, Object>;
      if (params && params['taskId']) {
        const taskId = params['taskId'] as string;
        const tasks = await LocalTaskService.getInstance().getTasks();
        const found = tasks.find(t => t.id === taskId);
        if (found) {
          this.task = found;
          this.totalTime = this.task.focusMinutes * 60;
          this.remainingTime = this.totalTime;
        }
      }
    } catch (err) {
      console.error('Get params failed:', err);
    }
  }

  aboutToDisappear() {
    this.stopTimer();
  }

  startTimer() {
    if (this.isRunning) return;
    this.isRunning = true;
    this.timerId = setInterval(() => {
      if (this.remainingTime > 0) {
        this.remainingTime--;
      } else {
        this.handleTimerComplete();
      }
    }, 1000);
  }

  stopTimer() {
    clearInterval(this.timerId);
    this.isRunning = false;
  }

  handleTimerComplete() {
    this.stopTimer();
    try {
      promptAction.showDialog({
        title: this.isFocusMode ? '专注结束！' : '休息结束',
        message: this.isFocusMode ? '休息一下吧！' : '准备开始新的专注？',
        buttons: [{ text: '好的', color: '#D81E06' }]
      }).then(() => {
        if (this.isFocusMode) {
          this.isFocusMode = false;
          this.totalTime = 5 * 60; // 休息5分钟
          this.remainingTime = this.totalTime;
          this.startTimer();
        } else {
          try { router.back(); } catch (e) {}
        }
      });
    } catch (err) {
      console.error('Show dialog failed', err);
    }
  }

  // 退出前的确认逻辑
  handleQuit() {
    if (this.isRunning || this.remainingTime !== this.totalTime) {
      try {
        promptAction.showDialog({
          title: '确定放弃？',
          message: '当前正在专注中，放弃将无法获得番茄奖励。',
          buttons: [
            { text: '继续专注', color: '#666666' },
            { text: '放弃', color: '#FF0000' }
          ]
        }).then((data) => {
          if (data.index === 1) {
            try { router.back(); } catch (e) {}
          }
        });
      } catch (e) {}
    } else {
      try { router.back(); } catch (e) {}
    }
  }

  formatTime(seconds: number): string {
    const m = Math.floor(seconds / 60).toString().padStart(2, '0');
    const s = (seconds % 60).toString().padStart(2, '0');
    return `${m}:${s}`;
  }

  build() {
    Stack() {
      // 1. 背景层
      // 如果您有背景图，请解开注释并确保 resources/base/media/ 下有 bg_timer.png
      Image($r('app.media.bg_timer'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)

      // 如果没有背景图，暂时用深蓝色渐变模拟截图效果
      /*
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#1E2B58', 0.0], ['#2C4C74', 1.0]]
        })
      */

      // 半透明遮罩，确保背景太亮时文字依然清晰
      Column().width('100%').height('100%').backgroundColor('#33000000')

      // 2. 内容层
      Column() {
        // --- 顶部导航栏 ---
        Row() {
          // 左上角：关闭图标
          Image($r('app.media.icon_return'))
            .width(24).height(24)
            .fillColor(Color.White) // 如果是SVG可填色
            .onClick(() => this.handleQuit())

          Blank()

          // 右上角：设置图标
          Image($r('app.media.icon_settings'))
            .width(24).height(24)
            .fillColor(Color.White)
            .onClick(() => {
              // 拓展功能：音效设置等
              try { promptAction.showToast({ message: '设置功能开发中' }); } catch(e){}
            })
        }
        .width('100%')
        .padding({ top: 16, left: 16, right: 16 })

        // --- 任务标题 ---
        Text(this.task?.title || '专注任务')
          .fontSize(20)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
          .margin({ top: 40 })

        // --- 中间计时器 ---
        Stack() {
          // 细线条的进度环
          Progress({
            value: (this.totalTime - this.remainingTime),
            total: this.totalTime,
            type: ProgressType.Ring
          })
            .color(Color.White)          // 进度颜色：白
            .backgroundColor('#33FFFFFF') // 底色：半透明白
            .width(280)
            .style({ strokeWidth: 2 })    // 截图中的线条很细
            .rotate({ angle: -90 })       // 从正上方开始

          // 中间的大字时间
          Text(this.formatTime(this.remainingTime))
            .fontSize(64)
            .fontWeight(FontWeight.Normal) // 截图字体较细
            .fontColor(Color.White)
            .fontFamily('HarmonyOS Sans SC') // 确保数字字体好看
        }
        .margin({ top: 60 })
        .layoutWeight(1) // 占据中间空间，把按钮挤下去

        // --- 底部按钮区 ---
        Row({ space: 24 }) {
          // 左侧按钮：继续/暂停 (实心白底)
          Button(this.isRunning ? '暂停' : '继续')
            .type(ButtonType.Capsule)
            .backgroundColor(Color.White)
            .fontColor('#333333')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .width(140)
            .height(48)
            .onClick(() => {
              if (this.isRunning) this.stopTimer();
              else this.startTimer();
            })

          // 右侧按钮：放弃 (空心白框)
          Button('放弃')
            .type(ButtonType.Capsule)
            .backgroundColor(Color.Transparent)
            .border({ width: 1, color: '#FFFFFF' })
            .fontColor(Color.White)
            .fontSize(16)
            .width(140)
            .height(48)
            .onClick(() => this.handleQuit())
        }
        .margin({ bottom: 40 })

        // --- 最底部文字 ---
        Text('第1个番茄钟')
          .fontSize(14)
          .fontColor('#CCFFFFFF') // 次级白
          .margin({ bottom: 30 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}