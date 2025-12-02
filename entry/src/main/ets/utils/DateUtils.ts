// DateUtils.ts
export function formatDateToISO(date: Date): string {
  return date.toISOString();
}

export function parseISOToDate(isoString: string): Date {
  return new Date(isoString);
}

// 获取明天日期（00:00:00 UTC）
export function getTomorrowStart(): string {
  const tomorrow = new Date();
  tomorrow.setDate(tomorrow.getDate() + 1);
  tomorrow.setHours(0, 0, 0, 0);
  return formatDateToISO(tomorrow);
}

// 获取今天日期（00:00:00 UTC）
export function getTodayStart(): string {
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  return formatDateToISO(today);
}

// 判断是否为明天
export function isDueTomorrow(dueDate: string): boolean {
  if (!dueDate) return false;
  const due = new Date(dueDate);
  const tomorrow = new Date();
  tomorrow.setDate(tomorrow.getDate() + 1);
  return (
    due.getFullYear() === tomorrow.getFullYear() &&
      due.getMonth() === tomorrow.getMonth() &&
      due.getDate() === tomorrow.getDate()
  );
}

// 判断是否 ≥ 后天
export function isDueOnOrAfterDayAfterTomorrow(dueDate: string): boolean {
  if (!dueDate) return false;
  const due = new Date(dueDate);
  const dayAfterTomorrow = new Date();
  dayAfterTomorrow.setDate(dayAfterTomorrow.getDate() + 2);
  dayAfterTomorrow.setHours(0, 0, 0, 0);
  return due >= dayAfterTomorrow;
}