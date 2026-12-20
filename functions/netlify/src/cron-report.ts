// 11 pm Pakistan time: nightly report email to the owner.
import { runSchedule } from "../../src/server";

export default async () => {
  await runSchedule("dailyReportEmail");
};

