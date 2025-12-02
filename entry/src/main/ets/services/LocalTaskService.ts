// LocalTaskService.ts
import relationalStore from '@ohos.data.relationalStore';
import type { Task, TaskList } from '../model/TaskModel';
import { generateUUID } from '../utils/UuidUtils';
import { formatDateToISO } from '../utils/DateUtils';
import type { ITaskService } from './ITaskService';
import common from '@ohos.app.ability.common';

const DB_NAME = 'tomato.db';
const TASK_TABLE = 'tasks';
const LIST_TABLE = 'task_lists';

const CREATE_TASK_TABLE_SQL = `
  CREATE TABLE IF NOT EXISTS ${TASK_TABLE} (
    id TEXT PRIMARY KEY,
    userId TEXT NOT NULL,
    title TEXT NOT NULL,
    listId TEXT NOT NULL,
    priority INTEGER NOT NULL,
    repeatType TEXT NOT NULL,
    dueDate TEXT,
    estimatedPomodoros INTEGER NOT NULL,
    focusMinutes INTEGER NOT NULL,
    completed INTEGER NOT NULL,
    completedAt TEXT
  );
`;

const CREATE_LIST_TABLE_SQL = `
  CREATE TABLE IF NOT EXISTS ${LIST_TABLE} (
    id TEXT PRIMARY KEY,
    userId TEXT NOT NULL,
    name TEXT NOT NULL
  );
`;

const DEFAULT_USER_ID = 'local_user';
const DEFAULT_LIST_ID = 'default_list';

export class LocalTaskService implements ITaskService {
  private store?: relationalStore.RdbStore;
  private context: common.Context;

  constructor(context: common.Context) {
    this.context = context;
  }

  async init(): Promise<void> {
    if (this.store) {
      return;
    }

    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    this.store = await relationalStore.getRdbStore(this.context, config);

    // 执行建表操作
    await this.store.executeSql(CREATE_TASK_TABLE_SQL);
    await this.store.executeSql(CREATE_LIST_TABLE_SQL);

    // 确保默认清单存在
    const defaultListExists = await this.store.querySql(`SELECT 1 FROM ${LIST_TABLE} WHERE id = ?`, [DEFAULT_LIST_ID]);
    if (!defaultListExists.rowCount) {
      await this.store.executeSql(
        `INSERT INTO ${LIST_TABLE} (id, userId, name) VALUES (?, ?, ?)`,
        [DEFAULT_LIST_ID, DEFAULT_USER_ID, '默认']
      );
    }
  }

  private taskFromResultSet(resultSet: relationalStore.ResultSet): Task {
    return {
      id: resultSet.getString(resultSet.getColumnIndex('id')),
      userId: resultSet.getString(resultSet.getColumnIndex('userId')),
      title: resultSet.getString(resultSet.getColumnIndex('title')),
      listId: resultSet.getString(resultSet.getColumnIndex('listId')),
      priority: (resultSet as any).getInt(resultSet.getColumnIndex('priority')),
      repeatType: resultSet.getString(resultSet.getColumnIndex('repeatType')),
      dueDate: (resultSet as any).isNull(resultSet.getColumnIndex('dueDate'))
        ? undefined
        : resultSet.getString(resultSet.getColumnIndex('dueDate')),
      estimatedPomodoros: (resultSet as any).getInt(resultSet.getColumnIndex('estimatedPomodoros')),
      focusMinutes: (resultSet as any).getInt(resultSet.getColumnIndex('focusMinutes')),
      completed: (resultSet as any).getInt(resultSet.getColumnIndex('completed')) === 1,
      completedAt: (resultSet as any).isNull(resultSet.getColumnIndex('completedAt'))
        ? undefined
        : resultSet.getString(resultSet.getColumnIndex('completedAt'))
    };
  }

  private listFromResultSet(resultSet: relationalStore.ResultSet): TaskList {
    return {
      id: resultSet.getString(resultSet.getColumnIndex('id')),
      userId: resultSet.getString(resultSet.getColumnIndex('userId')),
      name: resultSet.getString(resultSet.getColumnIndex('name'))
    };
  }

  async getAllTasks(): Promise<Task[]> {
    await this.init();
    const predicates = new relationalStore.RdbPredicates(TASK_TABLE);
    const resultSet = await this.store.query(predicates, []);
    const tasks: Task[] = [];
    while (resultSet.goToNextRow()) {
      tasks.push(this.taskFromResultSet(resultSet));
    }
    resultSet.close();
    return tasks;
  }

  async addTask(task: Task): Promise<void> {
    await this.init();
    const valuesBucket = {};
    valuesBucket['id'] = task.id;
    valuesBucket['userId'] = task.userId;
    valuesBucket['title'] = task.title;
    valuesBucket['listId'] = task.listId;
    valuesBucket['priority'] = task.priority;
    valuesBucket['repeatType'] = task.repeatType;
    valuesBucket['dueDate'] = task.dueDate || null;
    valuesBucket['estimatedPomodoros'] = task.estimatedPomodoros;
    valuesBucket['focusMinutes'] = task.focusMinutes;
    valuesBucket['completed'] = task.completed ? 1 : 0;
    valuesBucket['completedAt'] = task.completedAt || null;
    await this.store.insert(TASK_TABLE, valuesBucket);
  }

  async updateTask(task: Task): Promise<void> {
    await this.init();
    const valuesBucket = {};
    valuesBucket['title'] = task.title;
    valuesBucket['listId'] = task.listId;
    valuesBucket['priority'] = task.priority;
    valuesBucket['repeatType'] = task.repeatType;
    valuesBucket['dueDate'] = task.dueDate || null;
    valuesBucket['estimatedPomodoros'] = task.estimatedPomodoros;
    valuesBucket['focusMinutes'] = task.focusMinutes;
    valuesBucket['completed'] = task.completed ? 1 : 0;
    valuesBucket['completedAt'] = task.completedAt || null;
    const predicates = new relationalStore.RdbPredicates(TASK_TABLE);
    predicates.equalTo('id', task.id);
    await this.store.update(valuesBucket, predicates);
  }

  async deleteTask(id: string): Promise<void> {
    await this.init();
    const predicates = new relationalStore.RdbPredicates(TASK_TABLE);
    predicates.equalTo('id', id);
    await this.store.delete(predicates);
  }

  async completeTask(id: string): Promise<void> {
    await this.init();
    const valuesBucket = {};
    valuesBucket['completed'] = 1;
    valuesBucket['completedAt'] = formatDateToISO(new Date());
    const predicates = new relationalStore.RdbPredicates(TASK_TABLE);
    predicates.equalTo('id', id);
    await this.store.update(valuesBucket, predicates);
  }

  async getAllLists(): Promise<TaskList[]> {
    await this.init();
    const predicates = new relationalStore.RdbPredicates(LIST_TABLE);
    const resultSet = await this.store.query(predicates, []);
    const lists: TaskList[] = [];
    while (resultSet.goToNextRow()) {
      lists.push(this.listFromResultSet(resultSet));
    }
    resultSet.close();
    return lists;
  }

  async addList(list: TaskList): Promise<void> {
    await this.init();
    const valuesBucket = {};
    valuesBucket['id'] = list.id;
    valuesBucket['userId'] = list.userId;
    valuesBucket['name'] = list.name;
    await this.store.insert(LIST_TABLE, valuesBucket);
  }

  async updateList(list: TaskList): Promise<void> {
    await this.init();
    const valuesBucket = {};
    valuesBucket['name'] = list.name;
    const predicates = new relationalStore.RdbPredicates(LIST_TABLE);
    predicates.equalTo('id', list.id);
    await this.store.update(valuesBucket, predicates);
  }

  async deleteList(id: string): Promise<void> {
    if (id === DEFAULT_LIST_ID) {
      throw new Error('Cannot delete default list');
    }
    await this.init();
    // 先将所有关联任务的 listId 清空为默认清单
    const valuesBucket = {};
    valuesBucket['listId'] = DEFAULT_LIST_ID;
    const taskPredicates = new relationalStore.RdbPredicates(TASK_TABLE);
    taskPredicates.equalTo('listId', id);
    await this.store.update(valuesBucket, taskPredicates);

    // 再删除清单
    const listPredicates = new relationalStore.RdbPredicates(LIST_TABLE);
    listPredicates.equalTo('id', id);
    await this.store.delete(listPredicates);
  }
}