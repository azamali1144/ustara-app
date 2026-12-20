// /hook/whatsappWebhook and /hook/peopleCount (door camera counter).
import { handleHook } from "../../src/server";
import { lastPart } from "./api";

export default async (req: Request) => handleHook(lastPart(req.url), req);
