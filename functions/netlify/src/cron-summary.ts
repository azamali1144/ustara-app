// 10:30 pm Pakistan time: plain-words summary to the owner.
import { runSchedule } from "../../src/server";

export default async () => {
  await runSchedule("dailySummary");
};

