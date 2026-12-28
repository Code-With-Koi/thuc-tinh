import { createGuildReportOperatorHandler } from "./handler.ts";

const OPERATOR_ID = "00000000-0000-0000-0000-000000005004";
const OTHER_ID = "00000000-0000-0000-0000-000000005003";
const REPORT_ID = "00000000-0000-0000-0000-000000005201";
const GUILD_ID = "00000000-0000-0000-0000-000000005100";

function assertEquals(actual: unknown, expected: unknown): void {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(
      `Expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`,
    );
  }
}

function request(
  body: unknown,
  token = "session-token",
  method = "POST",
): Request {
  return new Request("http://localhost/functions/v1/guild-report-operator", {
    method,
    headers: token
      ? { authorization: `Bearer ${token}`, "content-type": "application/json" }
      : {},
    body: method === "POST" ? JSON.stringify(body) : undefined,
  });
}

function fixture(options: {
  operatorIds?: string;
  userId?: string;
  authStatus?: number;
  rpcStatus?: number;
  rpcBody?: unknown;
} = {}) {
  const requests: Array<{ url: string; init?: RequestInit }> = [];
  const env = new Map<string, string>([
    ["SUPABASE_URL", "http://127.0.0.1:54321"],
    [
      "SUPABASE_PUBLISHABLE_KEYS",
      JSON.stringify({ default: "publishable-test-key" }),
    ],
    ["SUPABASE_SECRET_KEYS", JSON.stringify({ default: "secret-test-key" })],
    ["GUILD_REPORT_OPERATOR_IDS", options.operatorIds ?? OPERATOR_ID],
  ]);
  const fetcher: typeof fetch = async (input, init) => {
    const url = String(input);
    requests.push({ url, init });
    if (url.endsWith("/auth/v1/user")) {
      return new Response(
        JSON.stringify({ id: options.userId ?? OPERATOR_ID }),
        {
          status: options.authStatus ?? 200,
        },
      );
    }
    return new Response(
      JSON.stringify(options.rpcBody ?? [{ id: REPORT_ID }]),
      {
        status: options.rpcStatus ?? 200,
      },
    );
  };
  const handler = createGuildReportOperatorHandler({
    getEnv: (name) => env.get(name),
    fetcher,
  });
  return { handler, requests, env };
}

Deno.test("requires a bearer token before contacting Auth", async () => {
  const { handler, requests } = fixture();
  const response = await handler(request({}, "", "POST"));
  assertEquals(response.status, 401);
  assertEquals(requests.length, 0);
});

Deno.test("rejects invalid user JWTs without reaching operator RPCs", async () => {
  const { handler, requests } = fixture({ authStatus: 401 });
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 401);
  assertEquals(requests.length, 1);
});

Deno.test("an empty operator allowlist denies access by default", async () => {
  const { handler, requests } = fixture({ operatorIds: "" });
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 403);
  assertEquals(requests.length, 1);
});

Deno.test("a malformed operator allowlist fails closed", async () => {
  const { handler, requests } = fixture({
    operatorIds: `${OPERATOR_ID},not-a-uuid`,
  });
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 403);
  assertEquals(requests.length, 1);
});

Deno.test("a valid non-operator is denied before service credentials are used", async () => {
  const { handler, requests } = fixture({ userId: OTHER_ID });
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 403);
  assertEquals(requests.length, 1);
});

Deno.test("list requests use a bounded payload and only the server secret API key", async () => {
  const { handler, requests } = fixture();
  const response = await handler(
    request({ action: "list_guild_reports", status: "received" }),
  );
  assertEquals(response.status, 200);
  assertEquals(await response.json(), [{ id: REPORT_ID }]);
  assertEquals(requests.length, 2);
  const rpc = requests[1];
  assertEquals(
    rpc.url,
    "http://127.0.0.1:54321/rest/v1/rpc/operator_list_guild_reports",
  );
  const headers = new Headers(rpc.init?.headers);
  assertEquals(headers.get("apikey"), "secret-test-key");
  assertEquals(headers.get("authorization"), null);
  assertEquals(JSON.parse(String(rpc.init?.body)), {
    p_status: "received",
    p_limit: 50,
  });
});

Deno.test("resolve passes only the authenticated operator identity and validated fields", async () => {
  const { handler, requests } = fixture();
  const response = await handler(request({
    action: "resolve_guild_report",
    report_id: REPORT_ID,
    status: "closed",
  }));
  assertEquals(response.status, 200);
  const rpc = requests[1];
  assertEquals(rpc.url.endsWith("/operator_resolve_guild_report"), true);
  assertEquals(JSON.parse(String(rpc.init?.body)), {
    p_report_id: REPORT_ID,
    p_status: "closed",
    p_operator_user_id: OPERATOR_ID,
  });
});

Deno.test("invite suspension accepts only UUID and boolean inputs", async () => {
  const { handler, requests } = fixture();
  const response = await handler(request({
    action: "suspend_guild_invites",
    guild_id: GUILD_ID,
    suspended: true,
  }));
  assertEquals(response.status, 200);
  assertEquals(JSON.parse(String(requests[1].init?.body)), {
    p_guild_id: GUILD_ID,
    p_suspended: true,
    p_operator_user_id: OPERATOR_ID,
  });
});

Deno.test("rejects free-text and unknown request fields", async () => {
  const { handler, requests } = fixture();
  const response = await handler(request({
    action: "resolve_guild_report",
    report_id: REPORT_ID,
    status: "closed",
    notes: "private report text",
  }));
  assertEquals(response.status, 400);
  assertEquals(requests.length, 1);
});

Deno.test("does not disclose internal database errors", async () => {
  const { handler } = fixture({
    rpcStatus: 500,
    rpcBody: { message: "do not expose internal database details" },
  });
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 502);
  assertEquals(await response.json(), { error: "report_service_unavailable" });
});

Deno.test("rejects oversized payloads", async () => {
  const { handler, requests } = fixture();
  const oversized = new Request(
    "http://localhost/functions/v1/guild-report-operator",
    {
      method: "POST",
      headers: {
        authorization: "Bearer session-token",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        action: "list_guild_reports",
        padding: "x".repeat(5000),
      }),
    },
  );
  const response = await handler(oversized);
  assertEquals(response.status, 413);
  assertEquals(requests.length, 1);
});

Deno.test("legacy service JWTs are sent in both API and authorization headers", async () => {
  const { handler, requests, env } = fixture();
  env.set("SUPABASE_SERVICE_ROLE_KEY", "legacy-service-jwt");
  const response = await handler(request({ action: "list_guild_reports" }));
  assertEquals(response.status, 200);
  const headers = new Headers(requests[1].init?.headers);
  assertEquals(headers.get("apikey"), "legacy-service-jwt");
  assertEquals(headers.get("authorization"), "Bearer legacy-service-jwt");
});
