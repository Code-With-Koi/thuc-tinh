import { createGuildReportAlertDispatcherHandler } from "./handler.ts";

const DISPATCH_TOKEN = "d".repeat(64);
const TEST_TOKEN = "t".repeat(64);
const REPORT_ID = "00000000-0000-0000-0000-000000006201";
const OUTBOX_ID = "00000000-0000-0000-0000-000000006202";
const CORRELATION_ID = "00000000-0000-0000-0000-000000006203";
const CLAIM_TOKEN = "00000000-0000-0000-0000-000000006204";
const TEST_OUTBOX_ID = "00000000-0000-0000-0000-000000006205";
const TEST_CORRELATION_ID = "00000000-0000-0000-0000-000000006206";
const TEST_CLAIM_TOKEN = "00000000-0000-0000-0000-000000006207";
const WEBHOOK_URL = "https://hooks.slack.com/services/T000/B000/test-secret";

function assertEquals(actual: unknown, expected: unknown): void {
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(
      `Expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`,
    );
  }
}

function assert(
  condition: boolean,
  message = "Assertion failed",
): asserts condition {
  if (!condition) throw new Error(message);
}

function request(
  token = DISPATCH_TOKEN,
  method = "POST",
  body = "{}",
): Request {
  return new Request(
    "http://localhost/functions/v1/guild-report-alert-dispatcher",
    {
      method,
      headers: token
        ? {
          authorization: `Bearer ${token}`,
          "content-type": "application/json",
        }
        : {},
      body: method === "POST" ? body : undefined,
    },
  );
}

function fixture(options: {
  env?: Record<string, string | undefined>;
  claims?: unknown;
  testClaims?: unknown;
  testEnqueueResult?: unknown;
  claimStatus?: number;
  completeStatus?: number;
  completeResult?: unknown;
  retryStatus?: number;
  retryResult?: unknown;
  slackStatus?: number;
  throwOnSlack?: boolean;
} = {}) {
  const requests: Array<{ url: string; init?: RequestInit }> = [];
  const env = new Map<string, string>([
    ["SUPABASE_URL", "http://127.0.0.1:54321"],
    ["SUPABASE_SECRET_KEYS", JSON.stringify({ default: "service-test-key" })],
    ["GUILD_REPORT_ALERT_DISPATCH_TOKEN", DISPATCH_TOKEN],
    ["GUILD_REPORT_ALERT_TEST_TOKEN", TEST_TOKEN],
    ["GUILD_REPORT_SLACK_WEBHOOK_URL", WEBHOOK_URL],
  ]);
  for (const [name, value] of Object.entries(options.env ?? {})) {
    if (value === undefined) {
      env.delete(name);
    } else {
      env.set(name, value);
    }
  }
  const defaultClaim = {
    event_code: "guild_report_received",
    outbox_id: OUTBOX_ID,
    report_id: REPORT_ID,
    correlation_id: CORRELATION_ID,
    created_at: "2026-12-28T01:00:00.000Z",
    attempt_count: 1,
    claim_token: CLAIM_TOKEN,
  };
  const defaultTestClaim = {
    event_code: "guild_alert_dispatch_test",
    outbox_id: TEST_OUTBOX_ID,
    report_id: null,
    correlation_id: TEST_CORRELATION_ID,
    created_at: "2026-12-28T01:00:00.000Z",
    attempt_count: 1,
    claim_token: TEST_CLAIM_TOKEN,
  };
  const fetcher: typeof fetch = async (input, init) => {
    const url = String(input);
    requests.push({ url, init });
    if (url.endsWith("/rpc/claim_guild_report_alerts")) {
      return new Response(JSON.stringify(options.claims ?? [defaultClaim]), {
        status: options.claimStatus ?? 200,
      });
    }
    if (url.endsWith("/rpc/enqueue_guild_report_alert_test")) {
      return new Response(
        JSON.stringify(options.testEnqueueResult ?? "enqueued"),
        { status: 200 },
      );
    }
    if (url.endsWith("/rpc/claim_guild_report_alert_tests")) {
      return new Response(
        JSON.stringify(options.testClaims ?? [defaultTestClaim]),
        { status: options.claimStatus ?? 200 },
      );
    }
    if (url.endsWith("/rpc/complete_guild_report_alert")) {
      return new Response(
        JSON.stringify(
          options.completeResult === undefined ? true : options.completeResult,
        ),
        {
          status: options.completeStatus ?? 200,
        },
      );
    }
    if (url.endsWith("/rpc/retry_guild_report_alert")) {
      return new Response(JSON.stringify(options.retryResult ?? true), {
        status: options.retryStatus ?? 200,
      });
    }
    if (url === WEBHOOK_URL) {
      if (options.throwOnSlack) throw new Error("private network failure");
      return new Response("slack response must not be echoed", {
        status: options.slackStatus ?? 200,
      });
    }
    return new Response("not found", { status: 404 });
  };
  const handler = createGuildReportAlertDispatcherHandler({
    getEnv: (name) => env.get(name),
    fetcher,
  });
  return { handler, requests, env };
}

Deno.test("rejects non-POST requests without making network calls", async () => {
  const { handler, requests } = fixture();
  const response = await handler(request(DISPATCH_TOKEN, "GET"));
  assertEquals(response.status, 405);
  assertEquals(requests.length, 0);
});

Deno.test("rejects missing and invalid dispatch bearer tokens", async () => {
  const missing = fixture();
  assertEquals((await missing.handler(request(""))).status, 401);
  const invalid = fixture();
  assertEquals((await invalid.handler(request("incorrect"))).status, 401);
  assertEquals(missing.requests.length + invalid.requests.length, 0);
});

Deno.test("fails closed when the dispatch token is unset or too short", async () => {
  const unset = fixture({
    env: {
      GUILD_REPORT_ALERT_DISPATCH_TOKEN: undefined,
      GUILD_REPORT_ALERT_TEST_TOKEN: undefined,
    },
  });
  assertEquals((await unset.handler(request())).status, 503);
  const short = fixture({
    env: {
      GUILD_REPORT_ALERT_DISPATCH_TOKEN: "short",
      GUILD_REPORT_ALERT_TEST_TOKEN: undefined,
    },
  });
  assertEquals((await short.handler(request())).status, 503);
  assertEquals(unset.requests.length + short.requests.length, 0);
});

Deno.test("does not claim work until all required secrets are valid", async () => {
  const noWebhook = fixture({
    env: { GUILD_REPORT_SLACK_WEBHOOK_URL: undefined },
  });
  assertEquals((await noWebhook.handler(request())).status, 503);
  assertEquals(noWebhook.requests.length, 0);

  const invalidWebhook = fixture({
    env: { GUILD_REPORT_SLACK_WEBHOOK_URL: "https://example.test/hook" },
  });
  assertEquals((await invalidWebhook.handler(request())).status, 503);
  assertEquals(invalidWebhook.requests.length, 0);
});

Deno.test("an empty queue does not contact Slack", async () => {
  const { handler, requests } = fixture({ claims: [] });
  const response = await handler(request());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    claimed: 0,
    delivered: 0,
    retry_scheduled: 0,
  });
  assertEquals(requests.length, 1);
});

Deno.test("sends only validated minimal metadata and completes the claim", async () => {
  const { handler, requests } = fixture({
    claims: [{
      event_code: "guild_report_received",
      outbox_id: OUTBOX_ID,
      report_id: REPORT_ID,
      correlation_id: CORRELATION_ID,
      created_at: "2026-12-28T01:00:00.000Z",
      attempt_count: 1,
      claim_token: CLAIM_TOKEN,
      reason_code: "safety_concern",
      reporter_user_id: "private-user-id",
      guild_id: "private-guild-id",
    }],
  });
  const response = await handler(request());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    claimed: 1,
    delivered: 1,
    retry_scheduled: 0,
  });

  const slackCall = requests.find((call) => call.url === WEBHOOK_URL);
  assert(slackCall !== undefined, "the Slack webhook must receive an alert");
  const slackBody = JSON.parse(String(slackCall.init?.body));
  assertEquals(Object.keys(slackBody), ["text"]);
  assert(
    slackBody.text.includes("guild_report_received"),
    "event code missing",
  );
  assert(slackBody.text.includes(REPORT_ID), "opaque report ID missing");
  assert(slackBody.text.includes(CORRELATION_ID), "correlation ID missing");
  assert(!slackBody.text.includes("safety_concern"), "reason code leaked");
  assert(!slackBody.text.includes("private-user-id"), "user ID leaked");
  assert(!slackBody.text.includes("private-guild-id"), "guild ID leaked");
  const slackHeaders = new Headers(slackCall.init?.headers);
  assertEquals(slackHeaders.get("authorization"), null);
  assertEquals(slackHeaders.get("apikey"), null);

  const completeCall = requests.find((call) =>
    call.url.endsWith("/rpc/complete_guild_report_alert")
  );
  assert(
    completeCall !== undefined,
    "the successful delivery must be completed",
  );
  assertEquals(JSON.parse(String(completeCall.init?.body)), {
    p_outbox_id: OUTBOX_ID,
    p_claim_token: CLAIM_TOKEN,
  });
});

Deno.test("retries failed Slack responses without echoing provider content", async () => {
  const { handler, requests } = fixture({ slackStatus: 500 });
  const response = await handler(request());
  assertEquals(response.status, 200);
  const responseBody = await response.text();
  assertEquals(JSON.parse(responseBody), {
    claimed: 1,
    delivered: 0,
    retry_scheduled: 1,
  });
  const retryCall = requests.find((call) =>
    call.url.endsWith("/rpc/retry_guild_report_alert")
  );
  assert(retryCall !== undefined, "failed Slack delivery must be retried");
  assertEquals(JSON.parse(String(retryCall.init?.body)), {
    p_outbox_id: OUTBOX_ID,
    p_claim_token: CLAIM_TOKEN,
    p_failure_code: "delivery_failed",
  });
  assert(!responseBody.includes("slack response must not be echoed"));
});

Deno.test("retries network failures with the same bounded failure code", async () => {
  const { handler, requests } = fixture({ throwOnSlack: true });
  const response = await handler(request());
  assertEquals(response.status, 200);
  assertEquals((await response.json()).retry_scheduled, 1);
  const retryCall = requests.find((call) =>
    call.url.endsWith("/rpc/retry_guild_report_alert")
  );
  assertEquals(
    JSON.parse(String(retryCall?.init?.body)).p_failure_code,
    "delivery_failed",
  );
});

Deno.test("does not contact Slack when the queue RPC fails", async () => {
  const { handler, requests } = fixture({ claimStatus: 500 });
  const response = await handler(request());
  assertEquals(response.status, 502);
  assertEquals(requests.length, 1);
});

Deno.test("does not send malformed claims to Slack", async () => {
  const { handler, requests } = fixture({
    claims: [{ report_id: "not-a-uuid" }],
  });
  const response = await handler(request());
  assertEquals(response.status, 502);
  assertEquals(requests.length, 1);
});

Deno.test("does not disclose or complete an alert if completion fails", async () => {
  const { handler, requests } = fixture({ completeResult: false });
  const response = await handler(request());
  assertEquals(response.status, 502);
  assertEquals((await response.text()).includes(REPORT_ID), false);
  assertEquals(requests.length, 3);
});

Deno.test("synthetic token only enqueues and claims the fixed test event", async () => {
  const { handler, requests } = fixture({
    testClaims: [{
      event_code: "guild_alert_dispatch_test",
      outbox_id: TEST_OUTBOX_ID,
      report_id: null,
      correlation_id: TEST_CORRELATION_ID,
      created_at: "2026-12-28T01:00:00.000Z",
      attempt_count: 1,
      claim_token: TEST_CLAIM_TOKEN,
      reason_code: "must_not_be_forwarded",
      reporter_user_id: "private-user-id",
      guild_id: "private-guild-id",
    }],
  });
  const response = await handler(request(TEST_TOKEN));
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    claimed: 1,
    delivered: 1,
    retry_scheduled: 0,
    synthetic: true,
  });

  const enqueueCall = requests.find((call) =>
    call.url.endsWith("/rpc/enqueue_guild_report_alert_test")
  );
  assert(enqueueCall !== undefined, "test request must enqueue a fixed event");
  assertEquals(JSON.parse(String(enqueueCall.init?.body)), {});
  assert(
    requests.some((call) =>
      call.url.endsWith("/rpc/claim_guild_report_alert_tests")
    ),
    "test request must claim only synthetic events",
  );
  assert(
    !requests.some((call) =>
      call.url.endsWith("/rpc/claim_guild_report_alerts")
    ),
    "test token must not claim report alerts",
  );

  const slackCall = requests.find((call) => call.url === WEBHOOK_URL);
  assert(slackCall !== undefined, "Slack must receive the synthetic alert");
  const slackBody = JSON.parse(String(slackCall.init?.body));
  assertEquals(Object.keys(slackBody), ["text"]);
  assert(slackBody.text.includes("guild_alert_dispatch_test"));
  assert(slackBody.text.includes(`Synthetic alert ID: ${TEST_OUTBOX_ID}`));
  assert(slackBody.text.includes(TEST_CORRELATION_ID));
  assert(!slackBody.text.includes(REPORT_ID));
  assert(!slackBody.text.includes("must_not_be_forwarded"));
  assert(!slackBody.text.includes("private-user-id"));
  assert(!slackBody.text.includes("private-guild-id"));
});

Deno.test("synthetic test fails closed when report intake is enabled", async () => {
  const { handler, requests } = fixture({
    testEnqueueResult: "intake_enabled",
  });
  const response = await handler(request(TEST_TOKEN));
  assertEquals(response.status, 409);
  assertEquals(requests.length, 1);
  assert(requests[0].url.endsWith("/rpc/enqueue_guild_report_alert_test"));
});

Deno.test("synthetic test respects the server-side cooldown", async () => {
  const { handler, requests } = fixture({ testEnqueueResult: "cooldown" });
  const response = await handler(request(TEST_TOKEN));
  assertEquals(response.status, 429);
  assertEquals(requests.length, 1);
  assert(requests[0].url.endsWith("/rpc/enqueue_guild_report_alert_test"));
});

Deno.test("synthetic test rejects caller-supplied payload fields", async () => {
  const { handler, requests } = fixture();
  const response = await handler(
    request(TEST_TOKEN, "POST", JSON.stringify({ event_code: "fake" })),
  );
  assertEquals(response.status, 400);
  assertEquals(requests.length, 0);

  const oversized = fixture();
  assertEquals(
    (await oversized.handler(request(TEST_TOKEN, "POST", " ".repeat(1024))))
      .status,
    400,
  );
  assertEquals(oversized.requests.length, 0);
});

Deno.test("synthetic test token is independent and cannot replace dispatch token", async () => {
  const missing = fixture({
    env: { GUILD_REPORT_ALERT_TEST_TOKEN: undefined },
  });
  assertEquals((await missing.handler(request(TEST_TOKEN))).status, 401);
  assertEquals(missing.requests.length, 0);

  const short = fixture({
    env: { GUILD_REPORT_ALERT_TEST_TOKEN: "short" },
  });
  assertEquals((await short.handler(request("short"))).status, 401);
  assertEquals(short.requests.length, 0);

  const reused = fixture({
    env: { GUILD_REPORT_ALERT_TEST_TOKEN: DISPATCH_TOKEN },
  });
  assertEquals((await reused.handler(request(DISPATCH_TOKEN))).status, 503);
  assertEquals(reused.requests.length, 0);
});
