export default async (req) => {
  const headers = { "content-type": "application/json; charset=utf-8", "cache-control": "no-store", "x-content-type-options": "nosniff" };
  const fail = (status, message) => new Response(JSON.stringify({ error: message }), { status, headers });
  const token = new URL(req.url).searchParams.get("token");
  if (!token || !/^[a-f0-9]{48}$/.test(token)) return fail(404, "Preview not found");
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) return fail(503, "Preview service is not configured");
  const endpoint = url + "/rest/v1/share_links?token=eq." + token + "&active=eq.true&select=project_id";
  const linkRes = await fetch(endpoint, { headers: { apikey: key, authorization: "Bearer " + key } });
  if (!linkRes.ok) return fail(502, "Preview lookup failed");
  const links = await linkRes.json();
  if (!links.length) return fail(404, "Preview not found");
  const projectRes = await fetch(url + "/rest/v1/projects?id=eq." + links[0].project_id + "&status=eq.active&select=name,preview_url", { headers: { apikey: key, authorization: "Bearer " + key } });
  if (!projectRes.ok) return fail(502, "Project lookup failed");
  const projects = await projectRes.json();
  if (!projects.length) return fail(404, "Preview not found");
  let preview; try { preview = new URL(projects[0].preview_url); } catch { return fail(500, "Invalid preview URL"); }
  if (preview.protocol !== "https:") return fail(400, "Only HTTPS preview websites are allowed");
  return new Response(JSON.stringify({ name: projects[0].name, preview_url: preview.href }), { status: 200, headers });
};