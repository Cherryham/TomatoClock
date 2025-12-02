// ITaskService.ts
import type { Task, TaskList } from '../model/TaskModel';

export interface ITaskService {
  // 初始化数据库（建表等）
  init(): Promise<void>;

  // 任务操作
  getAllTasks(): Promise<Task[]>;
  addTask(task: Task): Promise<void>;
  updateTask(task: Task): Promise<void>;
  deleteTask(id: string): Promise<void>;
  completeTask(id: string): Promise<void>;

  // 清单操作
  getAllLists(): Promise<TaskList[]>;
  addList(list: TaskList): Promise<void>;
  updateList(list: TaskList): Promise<void>;
  deleteList(id: string): Promise<void>; // 删除清单时清空关联任务的 listId
}