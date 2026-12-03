import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

const normalizeEmail = (value: unknown) =>
  typeof value === "string" ? value.trim().toLowerCase() : "";

function validKiotEmail(value: string): boolean {
  return value.length <= 254 &&
    /^[a-z0-9.!#$%&'*+/=?^`{|}~-]+@kiot\.ac\.in$/.test(value) &&
    !value.split("@")[0].startsWith(".") &&
    !value.split("@")[0].endsWith(".") &&
    !value.split("@")[0].includes("..");
}

async function findAuthUserByEmail(admin: ReturnType<typeof createClient>, email: string) {
  // Auth Admin does not expose a public email lookup. Page until a match or the
  // end; a hard cap prevents an unbounded Edge Function invocation.
  for (let page = 1; page <= 100; page++) {
    const { data, error } = await admin.auth.admin.listUsers({ page, perPage: 1000 });
    if (error) throw error;
    const user = data.users.find((candidate) =>
      normalizeEmail(candidate.email) === email
    );
    if (user) return user;
    if (data.users.length < 1000) return null;
  }
  throw new Error("Account lookup exceeded its safe page limit.");
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") return json(405, { error: "POST is required." });

  const projectUrl = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!projectUrl || !anonKey || !serviceRoleKey) {
    return json(503, { error: "The trusted identity service is not configured." });
  }

  const authorization = request.headers.get("Authorization") ?? "";
  const token = authorization.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!token) return json(401, { error: "Sign in as an administrator." });

  const service = createClient(projectUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const caller = createClient(projectUrl, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
    global: { headers: { Authorization: `Bearer ${token}` } },
  });

  const { data: callerResult, error: callerError } = await caller.auth.getUser(token);
  const actor = callerResult.user;
  if (callerError || !actor) return json(401, { error: "Your session is invalid or expired." });
  if (!actor.email_confirmed_at || !validKiotEmail(normalizeEmail(actor.email))) {
    return json(403, { error: "A verified KIOT administrator account is required." });
  }

  const { data: actorProfile, error: actorProfileError } = await service
    .from("profiles")
    .select("role")
    .eq("id", actor.id)
    .maybeSingle();
  if (actorProfileError) return json(503, { error: "Administrator authorization could not be checked." });
  if (actorProfile?.role !== "admin") {
    return json(403, { error: "Administrator permission is required." });
  }

  let body: Record<string, unknown>;
  try {
    const parsed: unknown = await request.json();
    if (typeof parsed !== "object" || parsed === null || Array.isArray(parsed)) {
      return json(400, { error: "A valid request body is required." });
    }
    body = parsed as Record<string, unknown>;
  } catch {
    return json(400, { error: "A valid JSON request body is required." });
  }

  try {
    if (body.action === "list_shops") {
      const { data, error } = await service.from("shops").select("id, name").order("name");
      if (error) return json(503, { error: "Shop records are unavailable." });
      return json(200, { shops: data ?? [] });
    }

    if (body.action === "list_owners") {
      const { data: rows, error } = await service
        .from("profiles")
        .select("id, full_name, assigned_shop_id, created_at")
        .eq("role", "shop_owner")
        .order("created_at", { ascending: false });
      if (error) return json(503, { error: "Owner records are unavailable." });
      const owners = await Promise.all((rows ?? []).map(async (row) => {
        const { data, error: authError } = await service.auth.admin.getUserById(row.id);
        if (authError) throw authError;
        return {
          id: row.id,
          full_name: row.full_name,
          assigned_shop_id: row.assigned_shop_id,
          created_at: row.created_at,
          email: data.user?.email ?? "",
          email_confirmed_at: data.user?.email_confirmed_at ?? null,
        };
      }));
      return json(200, { owners });
    }

    if (body.action === "list_delivery_partners") {
      const { data: rows, error } = await service
        .from("profiles")
        .select("id, full_name, created_at, delivery_is_approved, delivery_is_available")
        .eq("role", "delivery_partner")
        .order("created_at", { ascending: false });
      if (error) return json(503, { error: "Delivery partner records are unavailable." });
      const partners = await Promise.all((rows ?? []).map(async (row) => {
        const { data, error: authError } = await service.auth.admin.getUserById(row.id);
        if (authError) throw authError;
        return {
          id: row.id,
          full_name: row.full_name,
          created_at: row.created_at,
          email: data.user?.email ?? "",
          email_confirmed_at: data.user?.email_confirmed_at ?? null,
          is_approved: row.delivery_is_approved === true,
          is_available: row.delivery_is_available === true,
        };
      }));
      return json(200, { partners });
    }

    if (body.action === "set_delivery_partner_approval") {
      const partnerId = typeof body.partnerId === "string" ? body.partnerId.trim() : "";
      const approved = body.approved;
      if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(partnerId) ||
          typeof approved !== "boolean") {
        return json(400, { error: "A valid partner and approval decision are required." });
      }
      const { data: partner, error: partnerError } = await service
        .from("profiles")
        .select("role")
        .eq("id", partnerId)
        .maybeSingle();
      if (partnerError) return json(503, { error: "Partner authorization could not be checked." });
      if (partner?.role !== "delivery_partner") {
        return json(404, { error: "The delivery partner profile was not found." });
      }
      const { data: partnerAuth, error: partnerAuthError } =
        await service.auth.admin.getUserById(partnerId);
      const partnerEmail = normalizeEmail(partnerAuth.user?.email);
      if (partnerAuthError || !partnerAuth.user?.email_confirmed_at ||
          !validKiotEmail(partnerEmail)) {
        return json(409, { error: "Only a verified KIOT delivery partner can be approved." });
      }
      const { data: updated, error: updateError } = await caller.rpc(
        "admin_set_delivery_partner_approval",
        { p_partner_id: partnerId, p_approved: approved },
      );
      if (updateError) {
        return json(409, { error: "The server rejected this approval change. Refresh the partner record and retry." });
      }
      if (updated !== true) {
        return json(404, { error: "The server did not confirm a delivery partner change." });
      }
      return json(200, { approved });
    }

    if (body.action === "invite_owner") {
      const fullName = typeof body.fullName === "string" ? body.fullName.trim() : "";
      const email = normalizeEmail(body.email);
      const shopId = typeof body.shopId === "string" ? body.shopId.trim() : "";
      if (fullName.length < 2 || fullName.length > 100) {
        return json(400, { error: "Enter an owner name between 2 and 100 characters." });
      }
      if (!validKiotEmail(email)) {
        return json(400, { error: "Use a valid verified @kiot.ac.in address." });
      }
      if (!shopId) return json(400, { error: "Select a registered shop." });

      const { data: shop, error: shopError } = await service
        .from("shops").select("id, name").eq("id", shopId).maybeSingle();
      if (shopError) return json(503, { error: "Shop assignment could not be verified." });
      if (!shop) return json(400, { error: "The selected shop is not registered." });

      const existing = await findAuthUserByEmail(service, email);
      if (existing) {
        const { data: profile, error: profileError } = await service
          .from("profiles")
          .select("role, assigned_shop_id, full_name")
          .eq("id", existing.id)
          .maybeSingle();
        if (profileError) return json(503, { error: "Existing account status could not be verified." });
        if (profile?.role === "shop_owner" && profile.assigned_shop_id === shopId) {
          return json(200, {
            owner: {
              id: existing.id,
              full_name: profile.full_name,
              email,
              assigned_shop_id: shopId,
              status: existing.email_confirmed_at ? "active" : "pending_verification",
            },
            alreadyExists: true,
          });
        }
        return json(409, { error: "This email already belongs to a KSCOS account. No role or shop assignment was changed." });
      }

      const inviteRedirect = Deno.env.get("OWNER_INVITE_REDIRECT_URL");
      if (!inviteRedirect) {
        return json(503, { error: "The owner invitation redirect is not configured." });
      }
      const { data: invite, error: inviteError } = await service.auth.admin.inviteUserByEmail(
        email,
        { data: { full_name: fullName }, redirectTo: inviteRedirect },
      );
      if (inviteError || !invite.user) {
        return json(409, { error: inviteError?.message ?? "The owner invitation could not be created." });
      }

      const ownerId = invite.user.id;
      const kscosId = `KSCOS-${ownerId.replaceAll("-", "").toUpperCase()}`;
      const { error: profileError } = await service.from("profiles").upsert({
        id: ownerId,
        role: "shop_owner",
        full_name: fullName,
        assigned_shop_id: shopId,
        kscos_id: kscosId,
        updated_at: new Date().toISOString(),
      }, { onConflict: "id" });
      if (profileError) {
        const { error: cleanupError } = await service.auth.admin.deleteUser(ownerId);
        return json(503, {
          error: cleanupError
            ? "The invitation profile failed and account cleanup could not be confirmed. An administrator must review this email before retrying."
            : "The invitation could not be finalized; the temporary account was removed. Its email link will not activate.",
        });
      }

      const { error: auditError } = await service.from("audit_logs").insert({
        user_id: actor.id,
        event: "admin_owner_invited",
        metadata: { owner_user_id: ownerId, shop_id: shopId },
      });
      if (auditError) {
        const { error: cleanupError } = await service.auth.admin.deleteUser(ownerId);
        return json(503, {
          error: cleanupError
            ? "The invitation audit record failed and account cleanup could not be confirmed. An administrator must review this email before retrying."
            : "The invitation could not be finalized; the temporary account was removed. Its email link will not activate.",
        });
      }

      return json(200, {
        owner: {
          id: ownerId,
          full_name: fullName,
          email,
          assigned_shop_id: shopId,
          status: "pending_verification",
        },
        alreadyExists: false,
      });
    }

    return json(400, { error: "Unsupported identity-management operation." });
  } catch {
    console.error("Admin identity operation failed.");
    return json(503, { error: "The identity service could not complete this operation. Refresh before retrying." });
  }
});
