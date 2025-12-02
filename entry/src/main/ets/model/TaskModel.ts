// TaskModel.ts
export interface Task {
  id: string;                 // UUID
  userId: string;             // 'local_user'（离线）或真实用户ID
  title: string;              // 任务标题
  listId: string;             // 所属清单ID（默认为 'default_list'）
  priority: number;           // 0=无, 1=低, 2=中, 3=高
  repeatType: string;         // 'none' | 'daily' | 'weekly' | 'monthly'
  dueDate?: string;           // ISO 8601 字符串，如 "2024-11-04T00:00:00.000Z"
  estimatedPomodoros: number; // 预计番茄数
  focusMinutes: number;       // 每次专注分钟数（默认25）
  completed: boolean;         // 是否完成
  completedAt?: string;       // 完成时间（ISO）
}

export interface TaskList {
  id: string;
  name: string;
  userId: string;
}