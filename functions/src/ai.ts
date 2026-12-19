/**
 * Swappable AI layer: voice note or typed text -> one action from a fixed
 * list. Gemini (free tier) handles audio and function calling in one call;
 * Groq (free tier) is the backup: Whisper for speech, an open model for the
 * action. Pick the order with AI_PROVIDERS, e.g. "gemini,groq".
 *
 * Only the words needed are sent: never customer phone numbers.
 */
import { FunctionCallingConfigMode, GoogleGenAI, Type } from "@google/genai";

export const INTENTS = [
  "nextClient",
  "startService",
  "completeService",
  "reportLowStock",
  "myEarnings",
  "requestLeave",
  "moveBooking",
  "recordExpense",
  "requestAdvance",
  "checkIn",
  "checkOut",
  "startBreak",
  "endBreak",
  "addWalkIn",
  "todaySales",
  "teamStatus",
  "pendingApprovals",
  "askShop",
  "joinQueue",
  "myWaitTime",
  "myStamps",
  "cancelBooking",
  "queueStatus",
  "navigate",
  "switchLanguage",
  "signOut",
  "help",
  "unknown",
] as const;
export type Intent = (typeof INTENTS)[number];

export const PAYMENT_METHODS = ["cash", "jazzCash", "easypaisa", "raast", "card"] as const;

export interface VoiceAction {
  intent: Intent;
  transcript: string;
  customerName?: string | null;
  serviceIds?: string[];
  amount?: number | null;
  method?: string | null;
  item?: string | null;
  when?: string | null;
  toBarberName?: string | null;
  target?: string | null;
  language?: string | null;
}

/** Screens the app can open, per role (same names as the app's tabs). */
export const SCREENS: Record<string, string[]> = {
  customer: ["home", "book", "queue", "rewards", "profile"],
  barber: ["today", "earnings", "me"],
  partner: ["floor", "counter", "cash", "stock", "me"],
  admin: ["home", "team", "floor", "inbox", "me"],
};

/** Which roles may use each intent. The server checks this after the AI. */
export const INTENT_ROLES: Record<Intent, string[]> = {
  nextClient: ["barber", "partner", "admin"],
  startService: ["barber", "partner", "admin"],
  completeService: ["barber", "partner", "admin"],
  reportLowStock: ["barber", "partner", "admin"],
  myEarnings: ["barber", "partner", "admin"],
  requestLeave: ["barber", "partner"],
  requestAdvance: ["barber", "partner"],
  checkIn: ["barber", "partner"],
  checkOut: ["barber", "partner"],
  startBreak: ["barber", "partner"],
  endBreak: ["barber", "partner"],
  moveBooking: ["partner", "admin"],
  recordExpense: ["partner", "admin"],
  addWalkIn: ["partner", "admin"],
  todaySales: ["partner", "admin"],
  teamStatus: ["partner", "admin"],
  pendingApprovals: ["admin"],
  askShop: ["admin"],
  joinQueue: ["customer"],
  myWaitTime: ["customer"],
  myStamps: ["customer"],
  cancelBooking: ["customer"],
  queueStatus: ["customer", "barber", "partner", "admin"],
  navigate: ["customer", "barber", "partner", "admin"],
  switchLanguage: ["customer", "barber", "partner", "admin"],
  signOut: ["customer", "barber", "partner", "admin"],
  help: ["customer", "barber", "partner", "admin"],
  unknown: ["customer", "barber", "partner", "admin"],
};

export interface AiContext {
  services: { id: string; nameEn: string }[];
  barbers: string[];
  language: string;
  /** Who is speaking and which tab they are on. */
  role?: string;
  screen?: string;
}

export interface AiInput {
  text?: string | null;
  audioBase64?: string | null;
  mimeType?: string;
}

const SYSTEM = (c: AiContext) => {
  const role = c.role || "barber";
  const intents = INTENTS.filter((i) => INTENT_ROLES[i].includes(role));
  return `You are the voice helper of USTARA, a barber shop in Pakistan. You turn one short voice note or typed line into one action.
People speak Urdu, Punjabi, Roman Urdu or English, often mixed, and many cannot read well, so be forgiving with spelling and grammar.
Always call record_action exactly once.
The speaker is a ${role}${c.screen ? ` looking at the "${c.screen}" screen` : ""}. Use the screen to break ties: "ho gaya" on a barber's screen means the client in their chair is done.
Services (use these ids): ${c.services.map((s) => `${s.id} = ${s.nameEn}`).join("; ")}.
Barbers: ${c.barbers.join(", ")}.
Allowed intents for this speaker: ${intents.join(", ")}.
Meanings: nextClient (who is next), startService (client sits in the chair), completeService (service finished, maybe with amount and payment method),
reportLowStock (an item is running out), myEarnings (how much did I earn), requestLeave (time off, put the time phrase in "when"),
requestAdvance (asks the owner for money in advance, with amount), checkIn (I have arrived), checkOut (I am leaving for the day),
startBreak (prayer, tea, food or any break), endBreak (back from break), moveBooking (move a client to another barber),
recordExpense (shop spending with amount), addWalkIn (a new customer arrived at the counter, with name and services),
todaySales (today's sales), teamStatus (who is in the shop and busy), pendingApprovals (requests waiting for the owner),
askShop (any other question about the shop's numbers), joinQueue (customer wants to join today's line), myWaitTime (how long until my turn),
myStamps (loyalty stamps and free cuts), cancelBooking (cancel my booking), queueStatus (how many are waiting),
navigate (open a screen; put one of ${(SCREENS[role] || []).join(", ")} in "target"), switchLanguage (put "ur" or "en" in "language"),
signOut, help (what can I say), unknown (anything else).
"transcript" is exactly what was said, in the script it was said in. Write names in "customerName" in English letters (بلال = Bilal).
Amounts are whole rupees ("chaudah sau" = 1400, "ڈیڑھ ہزار" = 1500). Do not invent names or amounts that were not said.`;
};

const PARAMS = (c: AiContext) => ({
  type: Type.OBJECT,
  properties: {
    intent: { type: Type.STRING, enum: [...INTENTS] },
    transcript: { type: Type.STRING },
    customerName: { type: Type.STRING, nullable: true },
    serviceIds: { type: Type.ARRAY, items: { type: Type.STRING, enum: c.services.map((s) => s.id) } },
    amount: { type: Type.INTEGER, nullable: true },
    method: { type: Type.STRING, enum: [...PAYMENT_METHODS], nullable: true },
    item: { type: Type.STRING, nullable: true },
    when: { type: Type.STRING, nullable: true },
    toBarberName: { type: Type.STRING, nullable: true },
    target: { type: Type.STRING, nullable: true },
    language: { type: Type.STRING, enum: ["ur", "en"], nullable: true },
  },
  required: ["intent", "transcript"],
});

/** Keeps only known values so the model cannot smuggle in anything else. */
export function sanitize(raw: Record<string, unknown>, c: AiContext, fallbackTranscript: string): VoiceAction {
  const intent = INTENTS.includes(raw.intent as Intent) ? (raw.intent as Intent) : "unknown";
  const ids = new Set(c.services.map((s) => s.id));
  const str = (v: unknown) => (typeof v === "string" && v.trim() ? v.trim().slice(0, 120) : null);
  const amount = typeof raw.amount === "number" && Number.isFinite(raw.amount) && raw.amount > 0 ? Math.round(raw.amount) : null;
  const method = PAYMENT_METHODS.includes(raw.method as never) ? (raw.method as string) : null;
  const barber = str(raw.toBarberName);
  return {
    intent,
    transcript: str(raw.transcript) ?? fallbackTranscript,
    customerName: str(raw.customerName),
    serviceIds: Array.isArray(raw.serviceIds) ? raw.serviceIds.filter((s): s is string => typeof s === "string" && ids.has(s)) : [],
    amount,
    method,
    item: str(raw.item),
    when: str(raw.when),
    toBarberName: barber && c.barbers.includes(barber) ? barber : null,
    target: typeof raw.target === "string" && (SCREENS[c.role || "barber"] || []).includes(raw.target) ? raw.target : null,
    language: raw.language === "ur" || raw.language === "en" ? raw.language : null,
  };
}

async function withGemini(input: AiInput, c: AiContext): Promise<VoiceAction> {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) throw new Error("GEMINI_API_KEY not set");
  const ai = new GoogleGenAI({ apiKey });
  const parts: { text?: string; inlineData?: { mimeType: string; data: string } }[] = [];
  if (input.audioBase64) parts.push({ inlineData: { mimeType: input.mimeType ?? "audio/mp4", data: input.audioBase64 } });
  parts.push({ text: input.text ? `Voice note text: ${input.text}` : "Listen to the voice note and record the action." });
  const res = await ai.models.generateContent({
    model: process.env.GEMINI_MODEL || "gemini-flash-latest",
    contents: [{ role: "user", parts }],
    config: {
      systemInstruction: SYSTEM(c),
      tools: [{ functionDeclarations: [{ name: "record_action", description: "Record the single action the speaker wants.", parameters: PARAMS(c) }] }],
      toolConfig: { functionCallingConfig: { mode: FunctionCallingConfigMode.ANY, allowedFunctionNames: ["record_action"] } },
    },
  });
  const call = res.functionCalls?.[0];
  if (!call?.args) throw new Error("Gemini returned no action");
  return sanitize(call.args as Record<string, unknown>, c, input.text ?? "");
}

async function groqTranscribe(audioBase64: string, mimeType: string, language: string): Promise<string> {
  const key = process.env.GROQ_API_KEY;
  if (!key) throw new Error("GROQ_API_KEY not set");
  const form = new FormData();
  form.append("file", new Blob([Buffer.from(audioBase64, "base64")], { type: mimeType }), "voice.m4a");
  form.append("model", process.env.GROQ_STT_MODEL || "whisper-large-v3");
  form.append("language", language === "en" ? "en" : "ur");
  const r = await fetch("https://api.groq.com/openai/v1/audio/transcriptions", {
    method: "POST",
    headers: { Authorization: `Bearer ${key}` },
    body: form,
  });
  if (!r.ok) throw new Error(`Groq speech ${r.status}`);
  return ((await r.json()) as { text: string }).text;
}

async function withGroq(input: AiInput, c: AiContext): Promise<VoiceAction> {
  const key = process.env.GROQ_API_KEY;
  if (!key) throw new Error("GROQ_API_KEY not set");
  const text = input.text || (input.audioBase64 ? await groqTranscribe(input.audioBase64, input.mimeType ?? "audio/mp4", c.language) : "");
  const params = JSON.parse(JSON.stringify(PARAMS(c)).replace(/"type":"(\w+)"/g, (_m, t: string) => `"type":"${t.toLowerCase()}"`));
  const r = await fetch("https://api.groq.com/openai/v1/chat/completions", {
    method: "POST",
    headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      model: process.env.GROQ_LLM_MODEL || "llama-3.3-70b-versatile",
      messages: [
        { role: "system", content: SYSTEM(c) },
        { role: "user", content: text },
      ],
      tools: [{ type: "function", function: { name: "record_action", description: "Record the single action.", parameters: params } }],
      tool_choice: { type: "function", function: { name: "record_action" } },
      temperature: 0,
    }),
  });
  if (!r.ok) throw new Error(`Groq chat ${r.status}`);
  const body = (await r.json()) as { choices: { message: { tool_calls?: { function: { arguments: string } }[] } }[] };
  const args = body.choices[0]?.message.tool_calls?.[0]?.function.arguments;
  if (!args) throw new Error("Groq returned no action");
  return sanitize({ transcript: text, ...JSON.parse(args) }, c, text);
}

const PROVIDERS: Record<string, (i: AiInput, c: AiContext) => Promise<VoiceAction>> = { gemini: withGemini, groq: withGroq };

/** Tries each configured provider in order; the first answer wins. */
export async function interpret(input: AiInput, c: AiContext): Promise<VoiceAction> {
  const order = (process.env.AI_PROVIDERS || "gemini,groq").split(",").map((s) => s.trim()).filter((s) => PROVIDERS[s]);
  const errors: string[] = [];
  for (const name of order) {
    try {
      return await PROVIDERS[name](input, c);
    } catch (e) {
      errors.push(`${name}: ${(e as Error).message}`);
    }
  }
  console.warn("All AI providers failed", errors);
  return { intent: "unknown", transcript: input.text ?? "" };
}

/** Plain text answer (review replies), with the same provider fallback. */
export async function generateText(system: string, prompt: string): Promise<string | null> {
  const order = (process.env.AI_PROVIDERS || "gemini,groq").split(",").map((s) => s.trim());
  for (const name of order) {
    try {
      if (name === "gemini" && process.env.GEMINI_API_KEY) {
        const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
        const r = await ai.models.generateContent({
          model: process.env.GEMINI_MODEL || "gemini-flash-latest",
          contents: prompt,
          config: { systemInstruction: system },
        });
        if (r.text) return r.text.trim();
      }
      if (name === "groq" && process.env.GROQ_API_KEY) {
        const r = await fetch("https://api.groq.com/openai/v1/chat/completions", {
          method: "POST",
          headers: { Authorization: `Bearer ${process.env.GROQ_API_KEY}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            model: process.env.GROQ_LLM_MODEL || "llama-3.3-70b-versatile",
            messages: [
              { role: "system", content: system },
              { role: "user", content: prompt },
            ],
          }),
        });
        if (r.ok) {
          const body = (await r.json()) as { choices: { message: { content: string } }[] };
          const t = body.choices[0]?.message.content;
          if (t) return t.trim();
        }
      }
    } catch (e) {
      console.warn(`${name} text failed`, (e as Error).message);
    }
  }
  return null;
}

export interface AssistantTool {
  name: string;
  description: string;
  parameters: Record<string, unknown>;
  run: (args: Record<string, unknown>) => Promise<unknown>;
}

/**
 * A short tool-using conversation with Gemini for the WhatsApp assistant.
 * Returns the reply text, or null if the AI is unavailable (the chat is
 * then handed to a person).
 */
export async function runAssistant(system: string, history: { role: "user" | "model"; text: string }[], tools: AssistantTool[]): Promise<string | null> {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) return null;
  const ai = new GoogleGenAI({ apiKey });
  const contents: { role: string; parts: Record<string, unknown>[] }[] = history.map((h) => ({ role: h.role, parts: [{ text: h.text }] }));
  const declarations = tools.map((t) => ({ name: t.name, description: t.description, parameters: t.parameters }));
  for (let turn = 0; turn < 4; turn++) {
    const res = await ai.models.generateContent({
      model: process.env.GEMINI_MODEL || "gemini-flash-latest",
      contents: contents as never,
      config: { systemInstruction: system, tools: [{ functionDeclarations: declarations as never }] },
    });
    const calls = res.functionCalls ?? [];
    if (calls.length === 0) return res.text?.trim() || null;
    contents.push({ role: "model", parts: calls.map((c) => ({ functionCall: c })) });
    const responses = [];
    for (const c of calls) {
      const tool = tools.find((t) => t.name === c.name);
      let output: unknown;
      try {
        output = tool ? await tool.run((c.args ?? {}) as Record<string, unknown>) : { error: "unknown tool" };
      } catch (e) {
        output = { error: (e as Error).message };
      }
      responses.push({ functionResponse: { name: c.name, response: { output } } });
    }
    contents.push({ role: "user", parts: responses });
  }
  return null;
}
