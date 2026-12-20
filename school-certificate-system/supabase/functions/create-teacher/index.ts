import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  const url = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  const authHeader = req.headers.get("Authorization") || "";
  const userClient = createClient(url, anon, { global: { headers: { Authorization: authHeader } } });
  const { data: { user }, error: authError } = await userClient.auth.getUser();
  if (authError || !user) return Response.json({ error: "Unauthorized" }, { status: 401 });
  const adminClient = createClient(url, service);
  const { data: profile } = await adminClient.from("profiles").select("role,active").eq("id", user.id).single();
  if (!profile || profile.role !== "admin" || !profile.active) return Response.json({ error: "Admin only" }, { status: 403 });
  const body = await req.json().catch(() => ({}));
  const email = String(body.email || "").trim();
  const password = String(body.password || "");
  const full_name = String(body.full_name || "").trim();
  if (!email || password.length < 10 || !full_name) return Response.json({ error: "Name, email and a password of at least 10 characters are required" }, { status: 400 });
  const { data, error } = await adminClient.auth.admin.createUser({ email, password, email_confirm: true, user_metadata: { full_name } });
  if (error) return Response.json({ error: error.message }, { status: 400 });
  const { error: profileError } = await adminClient.from("profiles").upsert({ id: data.user.id, full_name, role: "teacher", active: true });
  if (profileError) return Response.json({ error: profileError.message }, { status: 500 });
  return Response.json({ message: "Teacher account created", user_id: data.user.id });
});