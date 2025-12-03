# 🍅 TomatoClock - 番茄时钟 for HarmonyOS

一款基于 **HarmonyOS** 开发的番茄工作法专注工具，帮助你高效管理任务、专注当下、远离干扰。

> “不是时间不够，而是专注力稀缺。” —— TomatoClock

## 🌟 核心功能
- ✅ 任务管理（分组：明日 / 待定 / 已完成）
- ✅ 自定义番茄时长（默认 25 分钟）
- ✅ 本地 SQLite 存储（支持导出 `.db` 文件调试）
- ✅ 清单分类 & 优先级标记
- ✅ 四 Tab 架构：任务 / 日历 / 统计 / 我的
- 🔜 即将支持：云同步（AGC Cloud DB）、多设备协同

## 🛠 技术栈
- **平台**：HarmonyOS NEXT（Stage 模型）
- **语言**：ArkTS
- **存储**：`@ohos.data.relationalStore`（SQLite）
- **架构**：面向接口编程（`ITaskService`），便于未来迁移到云端
- **调试友好**：生成 `tomato.db` 文件，可通过 DevEco Studio 导出查看

## 📦 项目结构
src/
├── model/          # 数据模型
├── services/       # 服务层（LocalTaskService 实现）
├── components/     # 可复用组件（如 TaskListItem）
├── pages/          # 页面（TasksPage, MainTab 等）
└── utils/          # 工具类（UUID、日期处理）

## 🚀 如何运行
1. 使用 **DevEco Studio** 打开本项目
2. 连接模拟器或真机
3. 点击 ▶️ 运行
4. （可选）通过 **Device Manager → File Explorer** 导出 `tomato.db` 查看数据

## 🤝 贡献与协作
- 本项目采用 **Git 分支开发模式**
- `TasksPage` 由 @Cherryham 负责，其他页面由团队成员并行开发
- 请勿提交 `.db`、`build/` 等本地文件（已配置 `.gitignore`）

---

Made with ❤️ using HarmonyOS | [License: ZAFU]