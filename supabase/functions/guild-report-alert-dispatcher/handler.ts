const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const MAX_BATCH_SIZE = 10;
const MIN_DISPATCH_TOKEN_LENGTH = 64;

type HandlerDependencies = {
  getEnv: (name: string) => string | undefined;
  fetcher: typeof fetch;
};

type ServiceCredentials = {
  apiKey: string;
  authorization?: string;
};

type ClaimedAlert = {
  outboxId: string;
  eventCode: "guild_report_received" | "guild_alert_dispatch_test";
  reportId: string | null;
  correlationId: string;
  createdAt: string;
  attemptCount: number;
  claimToken: string;
};

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
    },
  });
}

function defaultKey(value: string | undefined): string | undefined {
  if (!value) return undefined;
  try {
    const keys = JSON.parse(value) as Record<string, unknown>;
    return typeof keys.default === "string" ? keys.default : undefined;
  } catch {
    return undefined;
  }
}

function serviceCredentials(
  getEnv: HandlerDependencies["getEnv"],
): ServiceCredentials | undefined {
  const legacyKey = getEnv("SUPABASE_SERVICE_ROLE_KEY");
  if (legacyKey) {
    return { apiKey: legacyKey, authorization: `Bearer ${legacyKey}` };
  }

  const secretKey = defaultKey(getEnv("SUPABASE_SECRET_KEYS"));
  return secretKey ? { apiKey: secretKey } : undefined;
}

function constantTimeEqual(left: string, right: string): boolean {
  const leftBytes = new TextEncoder().encode(left);
  const rightBytes = new TextEncoder().encode(right);
  const length = Math.max(leftBytes.length, rightBytes.length);
  let difference = leftBytes.length ^ rightBytes.length;

  for (let index = 0; index < length; index++) {
    difference |= (leftBytes[index] ?? 0) ^ (rightBytes[index] ?? 0);
  }

  return difference === 0;
}

function isSlackWebhookUrl(value: string): boolean {
  try {
    const url = new URL(value);
    return url.protocol === "https:" && url.hostname === "hooks.slack.com" &&
      url.pathname.startsWith("/services/");
  } catch {
    return false;
  }
}

function parseClaim(value: unknown): ClaimedAlert | undefined {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    return undefined;
  }

  const claim = value as Record<string, unknown>;
  const isReportAlert = claim.event_code === "guild_report_received";
  const isTestAlert = claim.event_code === "guild_alert_dispatch_test";
  if (
    (!isReportAlert && !isTestAlert) ||
    typeof claim.outbox_id !== "string" ||
    !UUID_PATTERN.test(claim.outbox_id) ||
    (isReportAlert &&
      (typeof claim.report_id !== "string" ||
        !UUID_PATTERN.test(claim.report_id))) ||
    (isTestAlert && claim.report_id !== null) ||
    typeof claim.correlation_id !== "string" ||
    !UUID_PATTERN.test(claim.correlation_id) ||
    typeof claim.claim_token !== "string" ||
    !UUID_PATTERN.test(claim.claim_token) ||
    typeof claim.created_at !== "string" ||
    !Number.isFinite(Date.parse(claim.created_at)) ||
    typeof claim.attempt_count !== "number" ||
    !Number.isInteger(claim.attempt_count) || claim.attempt_count < 1
  ) {
    return undefined;
  }

  return {
    outboxId: claim.outbox_id.toLowerCase(),
    eventCode: claim.event_code as ClaimedAlert["eventCode"],
    reportId: isReportAlert ? (claim.report_id as string).toLowerCase() : null,
    correlationId: claim.correlation_id.toLowerCase(),
    createdAt: new Date(claim.created_at).toISOString(),
    attemptCount: claim.attempt_count,
    claimToken: claim.claim_token.toLowerCase(),
  };
}

async function hasEmptyObjectBody(request: Request): Promise<boolean> {
  const contentLength = Number(request.headers.get("content-length"));
  if (Number.isFinite(contentLength) && contentLength > 64) return false;

  try {
    const reader = request.body?.getReader();
    if (!reader) return false;

    const chunks: Uint8Array[] = [];
    let totalBytes = 0;
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      totalBytes += value.byteLength;
      if (totalBytes > 64) {
        await reader.cancel();
        return false;
      }
      chunks.push(value);
    }

    const bytes = new Uint8Array(totalBytes);
    let offset = 0;
    for (const chunk of chunks) {
      bytes.set(chunk, offset);
      offset += chunk.byteLength;
    }
    const value: unknown = JSON.parse(new TextDecoder().decode(bytes));
    return value !== null && typeof value === "object" &&
      !Array.isArray(value) && Object.keys(value).length === 0;
  } catch {
    return false;
  }
}

function rpcHeaders(credentials: ServiceCredentials): Headers {
  const headers = new Headers({
    apikey: credentials.apiKey,
    "content-type": "application/json",
  });
  if (credentials.authorization) {
    headers.set("authorization", credentials.authorization);
  }
  return headers;
}

async function callRpc(
  dependencies: HandlerDependencies,
  baseUrl: string,
  credentials: ServiceCredentials,
  name: string,
  body: Record<string, unknown>,
): Promise<{ ok: boolean; value?: unknown }> {
  try {
    const response = await dependencies.fetcher(
      new URL(`/rest/v1/rpc/${name}`, baseUrl),
      {
        method: "POST",
        headers: rpcHeaders(credentials),
        body: JSON.stringify(body),
      },
    );
    if (!response.ok) return { ok: false };
    return { ok: true, value: await response.json() };
  } catch {
    return { ok: false };
  }
}

async function postSlack(
  dependencies: HandlerDependencies,
  webhookUrl: string,
  alert: ClaimedAlert,
): Promise<boolean> {
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 5000);
  try {
    const identifier = alert.reportId ?? alert.outboxId;
    const identifierLabel = alert.reportId === null
      ? "Synthetic alert ID"
      : "Report ID";
    const response = await dependencies.fetcher(webhookUrl, {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        text: [
          `Guild safety alert: ${alert.eventCode}`,
          `${identifierLabel}: ${identifier}`,
          `Received: ${alert.createdAt}`,
          `Correlation ID: ${alert.correlationId}`,
        ].join("\n"),
      }),
      signal: controller.signal,
    });
    return response.ok;
  } catch {
    return false;
  } finally {
    clearTimeout(timeout);
  }
}

export function createGuildReportAlertDispatcherHandler(
  dependencies: HandlerDependencies = {
    getEnv: (name) => Deno.env.get(name),
    fetcher: fetch,
  },
): (request: Request) => Promise<Response> {
  return async (request: Request): Promise<Response> => {
    if (request.method !== "POST") {
      return jsonResponse({ error: "method_not_allowed" }, 405);
    }

    const dispatchToken = dependencies.getEnv(
      "GUILD_REPORT_ALERT_DISPATCH_TOKEN",
    );
    const testToken = dependencies.getEnv("GUILD_REPORT_ALERT_TEST_TOKEN");
    if (dispatchToken && testToken && dispatchToken === testToken) {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }
    const dispatchTokenValid = Boolean(
      dispatchToken && dispatchToken.length >= MIN_DISPATCH_TOKEN_LENGTH,
    );
    const testTokenValid = Boolean(
      testToken && testToken.length >= MIN_DISPATCH_TOKEN_LENGTH &&
        testToken !== dispatchToken,
    );
    if (!dispatchTokenValid && !testTokenValid) {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }

    const bearer = request.headers.get("authorization")?.match(
      /^Bearer\s+([^\s]+)$/i,
    )?.[1];
    if (!bearer || bearer.length > 512) {
      return jsonResponse({ error: "unauthorized" }, 401);
    }

    const syntheticOnly = testTokenValid &&
      constantTimeEqual(bearer, testToken!);
    const hasDispatchAccess = dispatchTokenValid &&
      constantTimeEqual(bearer, dispatchToken!);
    if (!syntheticOnly && !hasDispatchAccess) {
      return jsonResponse({ error: "unauthorized" }, 401);
    }

    if (!(await hasEmptyObjectBody(request))) {
      return jsonResponse({ error: "invalid_request" }, 400);
    }

    const baseUrl = dependencies.getEnv("SUPABASE_URL")?.replace(/\/+$/, "");
    const webhookUrl = dependencies.getEnv("GUILD_REPORT_SLACK_WEBHOOK_URL");
    const credentials = serviceCredentials(dependencies.getEnv);
    if (
      !baseUrl || !webhookUrl || !isSlackWebhookUrl(webhookUrl) || !credentials
    ) {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }

    let parsedBaseUrl: URL;
    try {
      parsedBaseUrl = new URL(baseUrl);
    } catch {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }

    if (syntheticOnly) {
      const enqueueResult = await callRpc(
        dependencies,
        parsedBaseUrl.toString(),
        credentials,
        "enqueue_guild_report_alert_test",
        {},
      );
      if (!enqueueResult.ok) {
        return jsonResponse({ error: "alert_queue_unavailable" }, 502);
      }
      if (enqueueResult.value === "intake_enabled") {
        return jsonResponse({ error: "synthetic_test_unavailable" }, 409);
      }
      if (enqueueResult.value === "cooldown") {
        return jsonResponse({ error: "synthetic_test_rate_limited" }, 429);
      }
      if (
        enqueueResult.value !== "pending" &&
        enqueueResult.value !== "enqueued"
      ) {
        return jsonResponse({ error: "alert_queue_unavailable" }, 502);
      }
    }

    const claimResult = await callRpc(
      dependencies,
      parsedBaseUrl.toString(),
      credentials,
      syntheticOnly
        ? "claim_guild_report_alert_tests"
        : "claim_guild_report_alerts",
      syntheticOnly ? {} : { p_limit: MAX_BATCH_SIZE },
    );
    if (!claimResult.ok || !Array.isArray(claimResult.value)) {
      return jsonResponse({ error: "alert_queue_unavailable" }, 502);
    }

    if (claimResult.value.length > MAX_BATCH_SIZE) {
      return jsonResponse({ error: "alert_queue_unavailable" }, 502);
    }

    let delivered = 0;
    let retryScheduled = 0;
    for (const rawAlert of claimResult.value) {
      const alert = parseClaim(rawAlert);
      if (!alert) {
        return jsonResponse({ error: "alert_queue_unavailable" }, 502);
      }

      if (await postSlack(dependencies, webhookUrl, alert)) {
        const completeResult = await callRpc(
          dependencies,
          parsedBaseUrl.toString(),
          credentials,
          "complete_guild_report_alert",
          {
            p_outbox_id: alert.outboxId,
            p_claim_token: alert.claimToken,
          },
        );
        if (!completeResult.ok || completeResult.value !== true) {
          return jsonResponse({ error: "alert_queue_unavailable" }, 502);
        }
        delivered++;
        continue;
      }

      const retryResult = await callRpc(
        dependencies,
        parsedBaseUrl.toString(),
        credentials,
        "retry_guild_report_alert",
        {
          p_outbox_id: alert.outboxId,
          p_claim_token: alert.claimToken,
          p_failure_code: "delivery_failed",
        },
      );
      if (!retryResult.ok || retryResult.value !== true) {
        return jsonResponse({ error: "alert_queue_unavailable" }, 502);
      }
      retryScheduled++;
    }

    const responseBody = {
      claimed: claimResult.value.length,
      delivered,
      retry_scheduled: retryScheduled,
      ...(syntheticOnly ? { synthetic: true } : {}),
    };
    return jsonResponse(
      responseBody,
      syntheticOnly && delivered === 0 ? 202 : 200,
    );
  };
}
