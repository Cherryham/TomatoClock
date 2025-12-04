// ListModel.ts
export interface TaskList {
  id: string;         // 唯一ID
  name: string;       // 清单名称，如“学习”
  color?: string;     // 可选颜色（未来扩展）
  createdAt: string;  // 创建时间 ISO 字符串
}