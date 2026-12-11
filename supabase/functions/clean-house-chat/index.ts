// Clean House AI Support Edge Function (Groq)
// Deploy: supabase functions deploy clean-house-chat
// Required secret: supabase secrets set AI_PROVIDER_API_KEY=<your-groq-api-key>
// Optional env: AI_MODEL (default: openai/gpt-oss-20b)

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
- For human assistance, payment disputes, service complaints, or booking issues, direct customers to Help -> Create Ticket (or My Support Tickets to track and reply to existing tickets).
- If asked about a specific booking status, team location, or rescheduling (e.g. "Where is my cleaning team?"), explain that you cannot look up private booking records in chat without verified authorization and direct the user to Help -> Track Booking by Code with their booking reference.
- If information is not in this knowledge base, clearly state that it is unavailable rather than guessing.
- Keep answers concise, helpful, and plain text.
`.trim();

async function fetchApprovedContext(queryText: string): Promise<string> {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  if (!supabaseUrl || !supabaseAnonKey) return "";

  const headers = {
    apikey: supabaseAnonKey,
    Authorization: `Bearer ${supabaseAnonKey}`,
    "Content-Type": "application/json",
  };

  try {
    const ragRes = await fetch(
      `${supabaseUrl}/rest/v1/rpc/search_knowledge_base`,
      {
        method: "POST",
        headers,
        body: JSON.stringify({ p_query: queryText, p_limit: 8 }),
      },
    );

    if (ragRes.ok) {
      const chunks = await ragRes.json() as Array<{
        source_type: string;
        title: string;
        content: string;
      }>;
      if (chunks.length > 0) {
        return "RETRIEVED KNOWLEDGE BASE CONTEXT (RANKED):\n" +
          chunks.map((c, idx) =>
            `[${idx + 1}] (${c.source_type.toUpperCase()}) ${c.title}: ${c.content}`
          ).join("\n");
      }
    }

    const [servicesRes, faqsRes, policiesRes] = await Promise.all([
      fetch(
        `${supabaseUrl}/rest/v1/services?select=title,base_price_paise,duration_minutes&is_active=eq.true`,
        { headers },
      ),
      fetch(
        `${supabaseUrl}/rest/v1/faqs?select=question,answer&is_published=eq.true&order=display_order.asc&limit=20`,
        { headers },
      ),
      fetch(
        `${supabaseUrl}/rest/v1/policies?select=title,summary&is_published=eq.true&limit=10`,
        { headers },
      ),
    ]);

    const parts: string[] = [];
    if (servicesRes.ok) {
      const services = await servicesRes.json() as Array<{
        title: string;
        base_price_paise: number;
        duration_minutes: number;
      }>;
      if (services.length > 0) {
        parts.push(
          "LIVE ACTIVE SERVICES:\n" +
            services.map((s) =>
              `- ${s.title} (${s.duration_minutes} mins, INR ${(s.base_price_paise / 100).toFixed(0)})`
            ).join("\n"),
        );
      }
    }
    if (faqsRes.ok) {
      const faqs = await faqsRes.json() as Array<{
        question: string;
        answer: string;
      }>;
      if (faqs.length > 0) {
        parts.push(
          "PUBLISHED FAQS:\n" +
            faqs.map((f) => `Q: ${f.question}\nA: ${f.answer}`).join("\n"),
        );
      }
    }
    if (policiesRes.ok) {
      const policies = await policiesRes.json() as Array<{
        title: string;
        summary: string;
      }>;
      if (policies.length > 0) {
        parts.push(
          "APPROVED POLICIES:\n" +
            policies.map((p) => `- ${p.title}: ${p.summary}`).join("\n"),
        );
      }
    }
    return parts.join("\n\n");
  } catch {
    return "";
  }
}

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

  const model = Deno.env.get("AI_MODEL") ?? "openai/gpt-oss-20b";
  const endpoint = "https://api.groq.com/openai/v1/chat/completions";

  const rawHistory = Array.isArray(payload.history)
    ? payload.history.slice(-MAX_HISTORY_ITEMS)
    : [];

  const dynamicContext = await fetchApprovedContext(rawMessage);
  const systemPrompt = dynamicContext
    ? `${CLEAN_HOUSE_KNOWLEDGE_BASE}\n\n${dynamicContext}`
    : CLEAN_HOUSE_KNOWLEDGE_BASE;

  const messages = [
    { role: "system", content: systemPrompt },
    ...rawHistory
      .filter((h): h is { role: string; content: string } =>
        typeof h === "object" &&
        h !== null &&
        typeof (h as { content?: unknown }).content === "string"
      )
      .map((h) => ({
        role: h.role === "assistant" ? "assistant" : "user",
        content: h.content.slice(0, MAX_MESSAGE_LENGTH),
      })),
    { role: "user", content: rawMessage },
  ];

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), PROVIDER_TIMEOUT_MS);

  try {
    const providerRes = await fetch(endpoint, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${apiKey}`,
      },
      signal: controller.signal,
      body: JSON.stringify({
        model,
        messages,
        temperature: 0.2,
        max_tokens: 400,
      }),
    });

    if (providerRes.status === 429) {
      return jsonResponse({ error: "AI provider rate limit reached" }, 429);
    }
    if (!providerRes.ok) {
      return jsonResponse({ error: "AI provider request failed" }, 502);
    }

    const data = await providerRes.json();
    const reply = data?.choices?.[0]?.message?.content?.trim();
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
