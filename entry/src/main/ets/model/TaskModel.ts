// entry/src/main/ets/model/TaskModel.ts

export type TaskPriority = '无' | '低' | '中' | '高';
export type TaskRepeat = '不重复' | '每天' | '每周' | '每月';

export interface BoxedTask {
  id: string;
  title: string;
  listId: string;
  listName: string;
  priority: TaskPriority;
  repeat: TaskRepeat;
  dueDate?: string; // ISO String
  focusMinutes: number;
  pomodoros: number;
  completed: boolean;
}

export interface TaskList {
  id: string;
  name: string;
}

export class TaskUtils {
  static generateId(): string {
    return new Date().getTime().toString() + Math.floor(Math.random() * 1000).toString();
  }

  static getTodayDateString(): string {
    const date = new Date();
    // 简单的 YYYY-MM-DD 格式比较，忽略时区复杂度
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }
}