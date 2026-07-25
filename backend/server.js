const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = Number(process.env.PORT || 8787);

loadEnvFile(path.join(__dirname, ".env"));

function loadEnvFile(filePath) {
  if (!fs.existsSync(filePath)) {
    return;
  }

  const lines = fs.readFileSync(filePath, "utf8").split(/\r?\n/);
  for (const line of lines) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#") || !trimmed.includes("=")) {
      continue;
    }

    const [rawKey, ...valueParts] = trimmed.split("=");
    const key = rawKey.trim();
    const value = valueParts.join("=").trim().replace(/^["']|["']$/g, "");
    process.env[key] = value;
  }
}

function sendJson(res, statusCode, body) {
  const requestOrigin = res.req.headers.origin;
  const allowedOrigins = (process.env.ALLOWED_ORIGIN || "*")
    .split(",")
    .map((origin) => origin.trim())
    .filter(Boolean);
  // For local development, prefer echoing back the request origin when present
  // so that browsers accept the CORS response. If no request origin is present,
  // fall back to configured allowed origins or "*".
  let allowOrigin = "*";
  if (requestOrigin) {
    // Echo back the request origin to satisfy browser CORS checks during
    // local development.
    allowOrigin = requestOrigin;
  } else {
    allowOrigin = allowedOrigins.includes("*") ? "*" : allowedOrigins[0] || "*";
  }

  res.writeHead(statusCode, {
    "Access-Control-Allow-Origin": allowOrigin,
    "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type",
    "Content-Type": "application/json; charset=utf-8",
  });
  res.end(JSON.stringify(body));
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let body = "";
    req.on("data", (chunk) => {
      body += chunk;
      if (body.length > 1024 * 1024) {
        req.destroy();
        reject(new Error("Request body too large"));
      }
    });
    req.on("end", () => {
      try {
        resolve(body ? JSON.parse(body) : {});
      } catch (error) {
        reject(error);
      }
    });
    req.on("error", reject);
  });
}

function escapeXml(value) {
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&apos;");
}

const WRONG_RYAN_NUMBERS = new Set([
  "917985895744",
  "18887917125",
  "17307931949",
]);
const VERIFIED_RYAN_NUMBER = "+917985898744";

function digitsOnly(value) {
  return String(value || "").replace(/\D/g, "");
}

function verifiedContactPhone(phone) {
  return WRONG_RYAN_NUMBERS.has(digitsOnly(phone)) ? VERIFIED_RYAN_NUMBER : phone;
}

function formatInternationalPhone(phone) {
  const d = digitsOnly(phone);
  if (!d) return '';

  // If plain 10-digit local number, assume India +91
  if (d.length === 10) {
    return `+91${d}`;
  }

  // If starts with US country code '1' and total 11 digits, convert to +91
  if (d.length === 11 && d.startsWith('1')) {
    return `+91${d.slice(1)}`;
  }

  // If already has leading '91' country code without plus
  if (d.length >= 12 && d.startsWith('91')) {
    return `+${d}`;
  }

  // If starts with one or more zeros, strip and try to make it 10-digit
  if (d.startsWith('0')) {
    const stripped = d.replace(/^0+/, '');
    if (stripped.length === 10) return `+91${stripped}`;
  }

  // Fallback: ensure a leading plus is present
  return `+${d}`;
}

function verifiedContactPhone(phone) {
  const d = digitsOnly(phone);
  if (WRONG_RYAN_NUMBERS.has(d)) return VERIFIED_RYAN_NUMBER;
  return formatInternationalPhone(phone);
}

function normalizeContacts(rawContacts) {
  if (!Array.isArray(rawContacts)) {
    return [];
  }

  return rawContacts
    .map((contact) => ({
      name: String(contact.name || "Emergency contact").trim(),
      phone: verifiedContactPhone(String(contact.phone || "").trim()),
      isPrimary: Boolean(contact.isPrimary),
    }))
    .filter((contact) => contact.phone.length > 0);
}

function getTwilioStatus() {
  const hasCoreTwilioCredentials = Boolean(
    process.env.TWILIO_ACCOUNT_SID && process.env.TWILIO_AUTH_TOKEN,
  );

  return {
    callConfigured: Boolean(
      hasCoreTwilioCredentials && process.env.TWILIO_FROM_NUMBER,
    ),
    smsConfigured: Boolean(
      hasCoreTwilioCredentials &&
        (process.env.TWILIO_FROM_NUMBER ||
          process.env.TWILIO_MESSAGING_SERVICE_SID),
    ),
  };
}

function requireTwilioConfig(res, type) {
  if (isDryRun()) {
    return true;
  }

  const status = getTwilioStatus();
  const configured =
    type === "call" ? status.callConfigured : status.smsConfigured;

  if (configured) {
    return true;
  }

  sendJson(res, 503, {
    ok: false,
    error:
      type === "call"
        ? "Real AI voice call is enabled, but Twilio Voice is not configured. Add TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and TWILIO_FROM_NUMBER in backend/.env."
        : "Real SMS is enabled, but Twilio SMS is not configured. Add TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and TWILIO_FROM_NUMBER or TWILIO_MESSAGING_SERVICE_SID in backend/.env.",
  });
  return false;
}

async function placeTwilioCall({ to, script }) {
  const accountSid = process.env.TWILIO_ACCOUNT_SID;
  const authToken = process.env.TWILIO_AUTH_TOKEN;
  const from = process.env.TWILIO_FROM_NUMBER;

  if (!accountSid || !authToken || !from) {
    throw new Error(
      "Twilio is not configured. Set TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and TWILIO_FROM_NUMBER.",
    );
  }

  const twiml = `<Response><Say voice="alice">${escapeXml(script)}</Say></Response>`;
  const params = new URLSearchParams({
    To: to,
    From: from,
    Twiml: twiml,
  });

  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${accountSid}/Calls.json`,
    {
      method: "POST",
      headers: {
        Authorization:
          "Basic " + Buffer.from(`${accountSid}:${authToken}`).toString("base64"),
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: params,
    },
  );

  const responseBody = await response.text();
  let parsed;
  try {
    parsed = JSON.parse(responseBody);
  } catch (_) {
    parsed = { raw: responseBody };
  }

  if (!response.ok) {
    throw new Error(parsed.message || `Twilio call failed with ${response.status}`);
  }

  return {
    sid: parsed.sid,
    status: parsed.status,
    to: parsed.to,
  };
}

async function sendTwilioMessage({ to, message }) {
  const accountSid = process.env.TWILIO_ACCOUNT_SID;
  const authToken = process.env.TWILIO_AUTH_TOKEN;
  const from = process.env.TWILIO_FROM_NUMBER;
  const messagingServiceSid = process.env.TWILIO_MESSAGING_SERVICE_SID;

  if (!accountSid || !authToken || (!from && !messagingServiceSid)) {
    throw new Error(
      "Twilio SMS is not configured. Set TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, and either TWILIO_FROM_NUMBER or TWILIO_MESSAGING_SERVICE_SID.",
    );
  }

  const params = new URLSearchParams({
    To: to,
    Body: message,
  });
  if (messagingServiceSid) {
    params.set("MessagingServiceSid", messagingServiceSid);
  } else {
    params.set("From", from);
  }

  const response = await fetch(
    `https://api.twilio.com/2010-04-01/Accounts/${accountSid}/Messages.json`,
    {
      method: "POST",
      headers: {
        Authorization:
          "Basic " + Buffer.from(`${accountSid}:${authToken}`).toString("base64"),
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: params,
    },
  );

  const responseBody = await response.text();
  let parsed;
  try {
    parsed = JSON.parse(responseBody);
  } catch (_) {
    parsed = { raw: responseBody };
  }

  if (!response.ok) {
    throw new Error(
      parsed.message || `Twilio message failed with ${response.status}`,
    );
  }

  return {
    sid: parsed.sid,
    status: parsed.status,
    to: parsed.to,
  };
}

async function handleEmergencyAlert(req, res) {
  const body = await readJson(req);
  const contacts = normalizeContacts(body.contacts);
  const message = String(body.message || "").trim();

  if (!message) {
    sendJson(res, 400, { ok: false, error: "Missing emergency message." });
    return;
  }

  if (contacts.length === 0) {
    sendJson(res, 400, { ok: false, error: "Add at least one emergency contact." });
    return;
  }

  const sortedContacts = [
    ...contacts.filter((contact) => contact.isPrimary),
    ...contacts.filter((contact) => !contact.isPrimary),
  ];

  if (!requireTwilioConfig(res, "sms")) {
    return;
  }

  if (isDryRun()) {
    sendJson(res, 200, {
      ok: true,
      dryRun: true,
      messages: sortedContacts.map((contact) => ({
        to: contact.phone,
        name: contact.name,
        status: "dry-run",
      })),
    });
    return;
  }

  const messages = [];
  for (const contact of sortedContacts) {
    const result = await sendTwilioMessage({
      to: contact.phone,
      message,
    });
    messages.push({ ...result, name: contact.name });
  }

  sendJson(res, 200, { ok: true, messages });
}

async function handleAiCall(req, res) {
  const body = await readJson(req);
  const contacts = normalizeContacts(body.contacts);
  const script = String(body.script || "").trim();

  if (!script) {
    sendJson(res, 400, { ok: false, error: "Missing AI call script." });
    return;
  }

  if (contacts.length === 0) {
    sendJson(res, 400, { ok: false, error: "Add at least one emergency contact." });
    return;
  }

  if (!requireTwilioConfig(res, "call")) {
    return;
  }

  if (isDryRun()) {
    sendJson(res, 200, {
      ok: true,
      dryRun: true,
      calls: contacts.map((contact) => ({
        to: contact.phone,
        name: contact.name,
        status: "dry-run",
      })),
    });
    return;
  }

  const sortedContacts = [
    ...contacts.filter((contact) => contact.isPrimary),
    ...contacts.filter((contact) => !contact.isPrimary),
  ];
  const calls = [];

  for (const contact of sortedContacts) {
    const result = await placeTwilioCall({
      to: contact.phone,
      script,
    });
    calls.push({ ...result, name: contact.name });
  }

  sendJson(res, 200, { ok: true, calls });
}

const server = http.createServer(async (req, res) => {
  // Log incoming requests for debugging CORS / routing issues
  try {
    const now = new Date().toISOString();
    const origin = req.headers && req.headers.origin ? req.headers.origin : '<no-origin>';
    console.log(`[backend] ${now} ${req.method} ${req.url} Origin:${origin}`);
    if (req.method === "OPTIONS") {
      sendJson(res, 204, {});
      return;
    }

    if (req.method === "GET" && req.url === "/health") {
      const status = getTwilioStatus();
      sendJson(res, 200, {
        ok: true,
        twilioCallConfigured: status.callConfigured,
        twilioSmsConfigured: status.smsConfigured,
        dryRun: isDryRun(),
      });
      return;
    }

    if (req.method === "POST" && req.url === "/api/emergency-alert") {
      await handleEmergencyAlert(req, res);
      return;
    }

    if (req.method === "POST" && req.url === "/api/ai-call") {
      await handleAiCall(req, res);
      return;
    }

    sendJson(res, 404, { ok: false, error: "Route not found." });
  } catch (error) {
    sendJson(res, 500, { ok: false, error: error.message || String(error) });
  }
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`Swarah AI call backend running at http://127.0.0.1:${PORT}`);
});

function isDryRun() {
  return process.env.TWILIO_DRY_RUN === "true";
}
