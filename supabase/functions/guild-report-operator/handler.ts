const MAX_BODY_BYTES = 4096;
const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const REPORT_STATUSES = new Set(["received", "triaging", "actioned", "closed"]);

type HandlerDependencies = {
  getEnv: (name: string) => string | undefined;
  fetcher: typeof fetch;
};

type ServiceCredentials = {
  apiKey: string;
  authorization?: string;
};

class BodyTooLargeError extends Error {}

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

function operatorIds(value: string | undefined): Set<string> {
  if (!value?.trim()) return new Set();
  const ids = value.split(",").map((id) => id.trim().toLowerCase());
  if (ids.some((id) => !UUID_PATTERN.test(id))) return new Set();
  return new Set(ids);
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

async function readRequestBody(
  request: Request,
): Promise<Record<string, unknown>> {
  const contentLength = Number(request.headers.get("content-length"));
  if (Number.isFinite(contentLength) && contentLength > MAX_BODY_BYTES) {
    throw new BodyTooLargeError();
  }

  const reader = request.body?.getReader();
  if (!reader) throw new SyntaxError("Request body is required");

  const chunks: Uint8Array[] = [];
  let totalBytes = 0;
  while (true) {
    const { done, value } = await reader.read();
    if (done) break;
    totalBytes += value.byteLength;
    if (totalBytes > MAX_BODY_BYTES) {
      await reader.cancel();
      throw new BodyTooLargeError();
    }
    chunks.push(value);
  }

  const bytes = new Uint8Array(totalBytes);
  let offset = 0;
  for (const chunk of chunks) {
    bytes.set(chunk, offset);
    offset += chunk.byteLength;
  }

  const parsed: unknown = JSON.parse(new TextDecoder().decode(bytes));
  if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) {
    throw new SyntaxError("Expected an object");
  }
  return parsed as Record<string, unknown>;
}

function onlyKeys(body: Record<string, unknown>, allowed: string[]): boolean {
  return Object.keys(body).every((key) => allowed.includes(key));
}

export function createGuildReportOperatorHandler(
  dependencies: HandlerDependencies = {
    getEnv: (name) => Deno.env.get(name),
    fetcher: fetch,
  },
): (request: Request) => Promise<Response> {
  return async (request: Request): Promise<Response> => {
    if (request.method !== "POST") {
      return jsonResponse({ error: "method_not_allowed" }, 405);
    }

    const bearer = request.headers.get("authorization")?.match(
      /^Bearer\s+([^\s]+)$/i,
    )?.[1];
    if (!bearer) return jsonResponse({ error: "unauthorized" }, 401);

    const baseUrl = dependencies.getEnv("SUPABASE_URL")?.replace(/\/+$/, "");
    const publishableKey = dependencies.getEnv("SUPABASE_ANON_KEY") ??
      defaultKey(dependencies.getEnv("SUPABASE_PUBLISHABLE_KEYS"));
    if (!baseUrl || !publishableKey) {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }

    let authResponse: Response;
    try {
      authResponse = await dependencies.fetcher(
        new URL("/auth/v1/user", baseUrl),
        {
          headers: {
            apikey: publishableKey,
            authorization: `Bearer ${bearer}`,
          },
        },
      );
    } catch {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }
    if (!authResponse.ok) return jsonResponse({ error: "unauthorized" }, 401);

    let userId: string;
    try {
      const user: unknown = await authResponse.json();
      if (
        user === null || typeof user !== "object" ||
        typeof (user as Record<string, unknown>).id !== "string" ||
        !UUID_PATTERN.test((user as Record<string, string>).id)
      ) {
        return jsonResponse({ error: "unauthorized" }, 401);
      }
      userId = (user as Record<string, string>).id.toLowerCase();
    } catch {
      return jsonResponse({ error: "unauthorized" }, 401);
    }

    if (
      !operatorIds(dependencies.getEnv("GUILD_REPORT_OPERATOR_IDS")).has(userId)
    ) {
      return jsonResponse({ error: "forbidden" }, 403);
    }

    const adminCredentials = serviceCredentials(dependencies.getEnv);
    if (!adminCredentials) {
      return jsonResponse({ error: "service_unavailable" }, 503);
    }

    let body: Record<string, unknown>;
    try {
      body = await readRequestBody(request);
    } catch (error) {
      return error instanceof BodyTooLargeError
        ? jsonResponse({ error: "request_too_large" }, 413)
        : jsonResponse({ error: "invalid_request" }, 400);
    }

    let rpcName: string;
    let rpcBody: Record<string, unknown>;
    if (body.action === "list_guild_reports") {
      if (!onlyKeys(body, ["action", "status", "limit"])) {
        return jsonResponse({ error: "invalid_request" }, 400);
      }
      const status = body.status ?? null;
      const limit = body.limit ?? 50;
      if (
        (status !== null &&
          (typeof status !== "string" || !REPORT_STATUSES.has(status))) ||
        typeof limit !== "number" || !Number.isInteger(limit) || limit < 1 ||
        limit > 100
      ) {
        return jsonResponse({ error: "invalid_request" }, 400);
      }
      rpcName = "operator_list_guild_reports";
      rpcBody = { p_status: status, p_limit: limit };
    } else if (body.action === "resolve_guild_report") {
      if (
        !onlyKeys(body, ["action", "report_id", "status"]) ||
        typeof body.report_id !== "string" ||
        !UUID_PATTERN.test(body.report_id) ||
        typeof body.status !== "string" ||
        !["triaging", "actioned", "closed"].includes(body.status)
      ) {
        return jsonResponse({ error: "invalid_request" }, 400);
      }
      rpcName = "operator_resolve_guild_report";
      rpcBody = {
        p_report_id: body.report_id,
        p_status: body.status,
        p_operator_user_id: userId,
      };
    } else if (body.action === "suspend_guild_invites") {
      if (
        !onlyKeys(body, ["action", "guild_id", "suspended"]) ||
        typeof body.guild_id !== "string" ||
        !UUID_PATTERN.test(body.guild_id) ||
        typeof body.suspended !== "boolean"
      ) {
        return jsonResponse({ error: "invalid_request" }, 400);
      }
      rpcName = "operator_suspend_guild_invites";
      rpcBody = {
        p_guild_id: body.guild_id,
        p_suspended: body.suspended,
        p_operator_user_id: userId,
      };
    } else {
      return jsonResponse({ error: "invalid_request" }, 400);
    }

    const headers = new Headers({
      apikey: adminCredentials.apiKey,
      "content-type": "application/json",
    });
    if (adminCredentials.authorization) {
      headers.set("authorization", adminCredentials.authorization);
    }

    try {
      const rpcResponse = await dependencies.fetcher(
        new URL(`/rest/v1/rpc/${rpcName}`, baseUrl),
        { method: "POST", headers, body: JSON.stringify(rpcBody) },
      );
      if (!rpcResponse.ok) {
        return jsonResponse({ error: "report_service_unavailable" }, 502);
      }
      return jsonResponse(await rpcResponse.json(), 200);
    } catch {
      return jsonResponse({ error: "report_service_unavailable" }, 502);
    }
  };
}
