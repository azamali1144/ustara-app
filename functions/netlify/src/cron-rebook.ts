// 11 am Pakistan time: smart rebooking nudges.
import { runSchedule } from "../../src/server";

export default async () => {
  await runSchedule("rebookingNudges");
};

