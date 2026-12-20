// GET /img/<id>: public pictures (logo, gallery, profile photos).
import { handleImage } from "../../src/server";
import { lastPart } from "./api";

export default async (req: Request) => handleImage(lastPart(req.url), req);
