// Clean House AI Support Edge Function
// Deploy: supabase functions deploy clean-house-chat
// Required secret: supabase secrets set AI_PROVIDER_API_KEY=<your-key>
// Optional env: AI_MODEL (default: gemini-2.5-flash)

const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const MAX_MESSAGE_LENGTH = 500;
const MAX_HISTORY_ITEMS = 6;
const RATE_LIMIT_WINDOW_MS = 60_000;
const RATE_LIMIT_MAX_REQUESTS = 20;
const PROVIDER_TIMEOUT_MS = 15_000;

const ipBuckets = new Map<string, { count: number; resetAt: number }>();

const CLEAN_HOUSE_KNOWLEDGE_BASE = `
You are the Clean House customer support assistant.
Clean House is a privacy-first residential cleaning booking platform.

CONFIRMED SERVICE CATEGORIES ONLY:
1. Regular Home Cleaning: Dusting, sweeping, and mopping across living and bedrooms.
2. Deep Cleaning (Full Home Deep Cleaning): Room-by-room sanitization covering floors, upholstery, bathrooms, and kitchen surfaces with eco-safe solutions.
3. Kitchen Cleaning: Degreasing, exterior surface care, sink, and counter polish.
4. Bathroom Cleaning: Descaling, tile scrub, and fixture sanitization.
5. Sofa & Upholstery Cleaning: Foam and steam extraction for fabric and leatherette sofas.
6. Carpet & Rug Cleaning: Deep steam and stain removal for area rugs and carpets.
7. Window Cleaning: Glass, frames, and sliding tracks.
8. Service Packages: Multi-service or multi-visit residential cleaning bundles.

BOOKING & PRIVACY MODEL:
- Guest checkout is supported without mandatory registration.
- Clean House does NOT persistently store customer profiles, home addresses, or card/CVV credentials.
- Booking flow: Browse Services -> Add to Cart -> Enter Visit Address (this visit only) & Schedule Date/Time -> Checkout & Payment -> Live Tracking via Booking Code.
- Supported payment options: UPI / Instant Pay, Credit/Debit Card via secure external payment provider, and Pay on Visit (cash or UPI after completion).

STRICT GROUNDING RULES:
- ONLY describe services, procedures, and policies listed above.
- Do NOT invent prices, availability, discounts, promo codes, or booking confirmations.
- Pest Control and AC Cleaning are NOT confirmed in the service catalogue; if asked, explicitly state they are currently unavailable/unconfirmed.
- If asked about a specific booking status, team location, or rescheduling (e.g. "Where is my cleaning team?"), explain that you cannot look up private booking records in chat without verified authorization and direct the user to the Tracking / Support section with their booking code.
- If information is not in this knowledge base, clearly state that it is unavailable rather than guessing.
- Keep answers concise, helpful, and plain text.
`.trim();

function checkRateLimit(clientKey: string): boolean {
  const now = Date.now();
  const bucket = ipBuckets.get(clientKey);
  if (!bucket || now > bucket.resetAt) {
    ipBuckets.set(clientKey, { count: 1, resetAt: now + RATE_LIMIT_WINDOW_MS });
    return true;
  }
  if (bucket.count >= RATE_LIMIT_MAX_REQUESTS) {
    return false;
  }
  bucket.count += 1;
  return true;
}

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: CORS_HEADERS });
  }
  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const clientIp =
    req.headers.get("x-forwarded-for")?.split(",")[0]?.trim() ?? "unknown";
  if (!checkRateLimit(clientIp)) {
    return jsonResponse(
      { error: "Rate limit exceeded. Please try again in a minute." },
      429,
    );
  }

  let payload: { message?: unknown; history?: unknown };
  try {
    payload = await req.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON payload" }, 400);
  }

  const rawMessage = typeof payload.message === "string"
    ? payload.message.trim()
    : "";
  if (!rawMessage) {
    return jsonResponse({ error: "Message must not be empty" }, 400);
  }
  if (rawMessage.length > MAX_MESSAGE_LENGTH) {
    return jsonResponse(
      { error: `Message exceeds ${MAX_MESSAGE_LENGTH} characters` },
      400,
    );
  }

  const apiKey = Deno.env.get("AI_PROVIDER_API_KEY");
  if (!apiKey) {
    return jsonResponse(
      { error: "AI provider is not configured on the server" },
      503,
    );
  }

  const model = Deno.env.get("AI_MODEL") ?? "gemini-2.5-flash";
  const endpoint =
    `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`;

  const rawHistory = Array.isArray(payload.history)
    ? payload.history.slice(-MAX_HISTORY_ITEMS)
    : [];

  const contents = [
    ...rawHistory
      .filter((h): h is { role: string; content: string } =>
        typeof h === "object" &&
        h !== null &&
        typeof (h as { content?: unknown }).content === "string"
      )
      .map((h) => ({
        role: h.role === "assistant" ? "model" : "user",
        parts: [{ text: h.content.slice(0, MAX_MESSAGE_LENGTH) }],
      })),
    { role: "user", parts: [{ text: rawMessage }] },
  ];

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), PROVIDER_TIMEOUT_MS);

  try {
    const providerRes = await fetch(endpoint, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      signal: controller.signal,
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: CLEAN_HOUSE_KNOWLEDGE_BASE }],
        },
        contents,
        generationConfig: {
          temperature: 0.2,
          maxOutputTokens: 400,
        },
      }),
    });

    if (providerRes.status === 429) {
      return jsonResponse({ error: "AI provider rate limit reached" }, 429);
    }
    if (!providerRes.ok) {
      return jsonResponse({ error: "AI provider request failed" }, 502);
    }

    const data = await providerRes.json();
    const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text?.trim();
    if (!reply) {
      return jsonResponse({ error: "Empty response from AI provider" }, 502);
    }

    return jsonResponse({ reply });
  } catch (err) {
    const isAbort = err instanceof DOMException && err.name === "AbortError";
    return jsonResponse(
      { error: isAbort ? "AI provider timed out" : "AI provider error" },
      isAbort ? 504 : 502,
    );
  } finally {
    clearTimeout(timeoutId);
  }
});
