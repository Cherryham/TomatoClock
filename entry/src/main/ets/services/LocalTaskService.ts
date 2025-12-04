import preferences from '@ohos.data.preferences';
import { BoxedTask, TaskList, TaskUtils } from '../model/TaskModel';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@kit.BasicServicesKit';

const PREF_NAME = 'tomato_pref';
const KEY_TASKS = 'tasks';
const KEY_LISTS = 'lists';

export class LocalTaskService {
  private static instance: LocalTaskService;
  private pref: preferences.Preferences | null = null;

  private constructor() {}

  public static getInstance(): LocalTaskService {
    if (!LocalTaskService.instance) {
      LocalTaskService.instance = new LocalTaskService();
    }
    return LocalTaskService.instance;
  }

  async init(context: common.UIAbilityContext) {
    try {
      this.pref = await preferences.getPreferences(context, PREF_NAME);
      await this.initDefaultList();
    } catch (err) {
      console.error(`Failed to get preferences: ${(err as BusinessError).message}`);
    }
  }

  private async initDefaultList() {
    try {
      const lists = await this.getTaskLists();
      if (lists.length === 0) {
        const defaultList: TaskList = { id: 'default', name: '默认清单' };
        await this.saveTaskLists([defaultList]);
      }
    } catch (err) {
      console.error('Init default list failed', err);
    }
  }

  // --- 任务管理 ---

  async getTasks(): Promise<BoxedTask[]> {
    if (!this.pref) return [];
    try {
      const jsonStr = await this.pref.get(KEY_TASKS, '[]') as string;
      return JSON.parse(jsonStr) as BoxedTask[];
    } catch (err) {
      console.error('Get tasks failed', err);
      return [];
    }
  }

  async saveTasks(tasks: BoxedTask[]) {
    if (!this.pref) return;
    try {
      await this.pref.put(KEY_TASKS, JSON.stringify(tasks));
      await this.pref.flush();
    } catch (err) {
      console.error('Save tasks failed', err);
    }
  }

  async addTask(task: BoxedTask) {
    const tasks = await this.getTasks();
    tasks.push(task);
    await this.saveTasks(tasks);
  }

  async updateTask(updatedTask: BoxedTask) {
    const tasks = await this.getTasks();
    const index = tasks.findIndex(t => t.id === updatedTask.id);
    if (index !== -1) {
      tasks[index] = updatedTask;
      await this.saveTasks(tasks);
    }
  }

  async deleteTask(taskId: string) {
    let tasks = await this.getTasks();
    tasks = tasks.filter(t => t.id !== taskId);
    await this.saveTasks(tasks);
  }

  // --- 清单管理 ---

  async getTaskLists(): Promise<TaskList[]> {
    if (!this.pref) return [];
    try {
      const jsonStr = await this.pref.get(KEY_LISTS, '[]') as string;
      return JSON.parse(jsonStr) as TaskList[];
    } catch (err) {
      console.error('Get lists failed', err);
      return [];
    }
  }

  async saveTaskLists(lists: TaskList[]) {
    if (!this.pref) return;
    try {
      await this.pref.put(KEY_LISTS, JSON.stringify(lists));
      await this.pref.flush();
    } catch (err) {
      console.error('Save lists failed', err);
    }
  }

  async addTaskList(name: string) {
    const lists = await this.getTaskLists();
    lists.push({ id: TaskUtils.generateId(), name });
    await this.saveTaskLists(lists);
  }

  async deleteTaskList(listId: string) {
    if (listId === 'default') return;

    const lists = await this.getTaskLists();
    const newLists = lists.filter(l => l.id !== listId);
    await this.saveTaskLists(newLists);

    const tasks = await this.getTasks();
    let hasChange = false;
    tasks.forEach(t => {
      if (t.listId === listId) {
        t.listId = 'default';
        t.listName = '默认清单';
        hasChange = true;
      }
    });
    if (hasChange) {
      await this.saveTasks(tasks);
    }
  }
}