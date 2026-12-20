/** Timed jobs. Netlify runs them from netlify/functions/cron-*.mts (UTC times). */
export interface ScheduleOptions {
  schedule: string;
  timeZone?: string;
  secrets?: unknown[];
}

export interface ScheduledFunction {
  readonly __kind: "schedule";
  readonly schedule: string;
  readonly timeZone: string;
  run(): Promise<void>;
}

export function onSchedule(opts: ScheduleOptions | string, handler: () => unknown): ScheduledFunction {
  const o = typeof opts === "string" ? { schedule: opts } : opts;
  return {
    __kind: "schedule",
    schedule: o.schedule,
    timeZone: o.timeZone ?? "Asia/Karachi",
    run: async () => {
      await handler();
    },
  };
}
