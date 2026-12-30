// Supabase Edge Function: login-by-username
// Deploy with: supabase functions deploy login-by-username
// Set SUPABASE_URL and SUPABASE_ANON_KEY as function secrets (anon key is public).
// This function does not use or expose the service-role key.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

Deno.serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  const cors = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Content-Type": "application/json"
  };
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const { username, password } = await req.json();
    if (typeof username !== "string" || typeof password !== "string" || !username || !password) {
      return new Response(JSON.stringify({ error: "Username and password are required." }), { status: 400, headers: cors });
    }
    const adminClient = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: profile, error: profileError } = await adminClient
      .from("profiles").select("id").eq("username", username.toLowerCase()).maybeSingle();
    if (profileError || !profile) {
      return new Response(JSON.stringify({ error: "Invalid username or password." }), { status: 401, headers: cors });
    }
    const { data: authUser, error: userError } = await adminClient.auth.admin.getUserById(profile.id);
    const internalEmail = authUser?.user?.email;
    if (userError || !internalEmail) {
      return new Response(JSON.stringify({ error: "Account is not configured." }), { status: 401, headers: cors });
    }
    const publicClient = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!);
    const { data, error } = await publicClient.auth.signInWithPassword({ email: internalEmail, password });
    if (error || !data.session) {
      return new Response(JSON.stringify({ error: "Invalid username or password." }), { status: 401, headers: cors });
    }
    return new Response(JSON.stringify(data.session), { status: 200, headers: cors });
  } catch {
    return new Response(JSON.stringify({ error: "Unable to sign in." }), { status: 400, headers: cors });
  }
});
