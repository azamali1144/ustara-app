// Every 15 minutes: booking reminders, rating requests, held messages, and the website's queue count (9 am to midnight).
import { runSchedule } from "../../src/server";

export default async () => {
  const pkHour = (new Date().getUTCHours() + 5) % 24;
  await Promise.all([runSchedule("messageJobs"), pkHour >= 9 ? runSchedule("publicSiteTick") : Promise.resolve()]);
};

