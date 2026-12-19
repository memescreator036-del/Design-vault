const JSON_HEADERS = {
  "content-type": "application/json; charset=utf-8",
  "cache-control": "no-store, private",
  "x-content-type-options": "nosniff",
  "referrer-policy": "no-referrer",
};

const json = (status, body) =>
  new Response(JSON.stringify(body), { status, headers: JSON_HEADERS });

export default async (req) => {
  if (req.method !== "GET") {
    return new Response(null, {
      status: 405,
      headers: { ...JSON_HEADERS, allow: "GET" },
    });
  }

  const token = new URL(req.url).searchParams.get("token");
  // Tokens are 192-bit random values encoded as 48 lowercase hex characters.
  if (!token || !/^[a-f0-9]{48}$/.test(token)) {
    return json(404, { error: "Preview not found" });
  }

  const supabaseUrl = process.env.SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!supabaseUrl || !serviceKey) {
    return json(503, { error: "Preview service is not configured" });
  }

  let apiBase;
  try {
    apiBase = new URL(supabaseUrl);
    if (apiBase.protocol !== "https:" || apiBase.username || apiBase.password) {
      return json(503, { error: "Preview service configuration is invalid" });
    }
  } catch {
    return json(503, { error: "Preview service configuration is invalid" });
  }

  const headers = {
    apikey: serviceKey,
    authorization: `Bearer ${serviceKey}`,
    accept: "application/json",
  };
  const timeout = AbortSignal.timeout(8000);

  try {
    const linkQuery = new URL("/rest/v1/share_links", apiBase);
    linkQuery.search = new URLSearchParams({
      token: `eq.${token}`,
      active: "eq.true",
      select: "project_id,owner_id",
      limit: "1",
    }).toString();

    const linkResponse = await fetch(linkQuery, { headers, signal: timeout });
    if (!linkResponse.ok) return json(502, { error: "Preview lookup failed" });
    const links = await linkResponse.json();
    const link = links[0];
    if (!link?.project_id || !link?.owner_id) {
      return json(404, { error: "Preview not found" });
    }

    const projectQuery = new URL("/rest/v1/projects", apiBase);
    projectQuery.search = new URLSearchParams({
      id: `eq.${link.project_id}`,
      status: "eq.active",
      select: "name,preview_url,owner_id",
      limit: "1",
    }).toString();

    const projectResponse = await fetch(projectQuery, { headers, signal: timeout });
    if (!projectResponse.ok) return json(502, { error: "Project lookup failed" });
    const projects = await projectResponse.json();
    const project = projects[0];

    // A share record must belong to the same owner as its target project.
    if (!project || project.owner_id !== link.owner_id) {
      return json(404, { error: "Preview not found" });
    }

    let preview;
    try {
      preview = new URL(project.preview_url);
    } catch {
      return json(500, { error: "Invalid preview website URL" });
    }

    if (
      preview.protocol !== "https:" ||
      preview.username ||
      preview.password ||
      !preview.hostname
    ) {
      return json(400, { error: "Only valid public HTTPS website URLs are allowed" });
    }

    return json(200, {
      name: String(project.name || "Website preview").slice(0, 120),
      preview_url: preview.href,
    });
  } catch (error) {
    if (error?.name === "TimeoutError" || error?.name === "AbortError") {
      return json(504, { error: "Preview lookup timed out" });
    }
    return json(500, { error: "Preview service temporarily unavailable" });
  }
};
