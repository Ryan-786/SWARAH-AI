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

    const [key, ...valueParts] = trimmed.split("=");
    if (!process.env[key]) {
      process.env[key] = valueParts.join("=").replace(/^["']|["']$/g, "");
    }
  }
}

function sendJson(res, statusCode, body) {
  res.writeHead(statusCode, {
    "Access-Control-Allow-Origin": process.env.ALLOWED_ORIGIN || "*",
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

function normalizeContacts(rawContacts) {
  if (!Array.isArray(rawContacts)) {
    return [];
  }

  return rawContacts
    .map((contact) => ({
      name: String(contact.name || "Emergency contact").trim(),
      phone: String(contact.phone || "").trim(),
      isPrimary: Boolean(contact.isPrimary),
    }))
    .filter((contact) => contact.phone.length > 0);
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
  try {
    if (req.method === "OPTIONS") {
      sendJson(res, 204, {});
      return;
    }

    if (req.method === "GET" && req.url === "/health") {
      sendJson(res, 200, {
        ok: true,
        twilioConfigured: Boolean(
          process.env.TWILIO_ACCOUNT_SID &&
            process.env.TWILIO_AUTH_TOKEN &&
            process.env.TWILIO_FROM_NUMBER,
        ),
        dryRun: isDryRun(),
      });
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
  return process.env.TWILIO_DRY_RUN !== "false";
}
