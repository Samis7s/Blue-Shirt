import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type Body = {
  action?: "update_password" | "delete_user" | "delete_self" | "delete_profile_by_admin";
  uid?: string;
  role?: "federation_editor" | "club_editor" | "committee_editor";
  password?: string;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(supabaseUrl, anonKey, {
    global: { headers: { Authorization: authHeader } },
  });
  const adminClient = createClient(supabaseUrl, serviceRoleKey);

  const {
    data: { user },
    error: userError,
  } = await userClient.auth.getUser();

  if (userError || !user) {
    return json({ message: "سجل دخولك ثم أعد المحاولة" }, 401);
  }

  const body = (await req.json().catch(() => ({}))) as Body;

  if (body.action === "delete_self") {
    return deleteSelf(adminClient, user.id);
  }

  const { data: adminRole, error: roleError } = await adminClient
    .from("role_assignments")
    .select("id")
    .eq("profile_id", user.id)
    .eq("role", "admin")
    .maybeSingle();

  if (roleError || !adminRole) {
    return json({ message: "هذه العملية للأدمن فقط" }, 403);
  }

  const uid = body.uid?.trim() ?? "";
  const role = body.role ?? "";

  if (body.action === "delete_profile_by_admin") {
    if (!uid) return json({ message: "بيانات الحساب غير مكتملة" }, 400);
    if (uid === user.id) {
      return json({ message: "لا يمكن للأدمن حذف حسابه الحالي من هنا" }, 403);
    }
    return deleteProfile(adminClient, uid, { protectAdmin: true });
  }

  if (!uid || !["federation_editor", "club_editor", "committee_editor"].includes(role)) {
    return json({ message: "بيانات الموظف غير مكتملة" }, 400);
  }

  const { data: managedRole } = await adminClient
    .from("role_assignments")
    .select("id")
    .eq("profile_id", uid)
    .eq("role", role)
    .maybeSingle();

  if (!managedRole) {
    return json({ message: "لم يتم العثور على حساب الموظف" }, 404);
  }

  if (body.action === "update_password") {
    const password = body.password ?? "";
    if (password.length < 6) {
      return json({ message: "كلمة المرور يجب أن تكون 6 أحرف أو أكثر" }, 400);
    }

    const { error } = await adminClient.auth.admin.updateUserById(uid, {
      password,
    });
    if (error) return json({ message: error.message }, 400);
    return json({ ok: true });
  }

  if (body.action === "delete_user") {
    await adminClient
      .from("role_assignments")
      .delete()
      .eq("profile_id", uid)
      .eq("role", role);
    await adminClient.from("profiles").update({ status: "disabled" }).eq("id", uid);

    const { error } = await adminClient.auth.admin.deleteUser(uid);
    if (error) return json({ message: error.message }, 400);
    return json({ ok: true });
  }

  return json({ message: "نوع العملية غير معروف" }, 400);
});

async function deleteSelf(adminClient: ReturnType<typeof createClient>, uid: string) {
  const { data: profile, error: profileError } = await adminClient
    .from("profiles")
    .select("status")
    .eq("id", uid)
    .maybeSingle();

  if (profileError || !profile) {
    return json({ message: "لم يتم العثور على الحساب" }, 404);
  }

  if (profile.status !== "approved") {
    return json({ message: "حذف الحساب متاح فقط للحسابات المقبولة" }, 403);
  }

  const { data: roles } = await adminClient
    .from("role_assignments")
    .select("role")
    .eq("profile_id", uid);
  const roleNames = (roles ?? []).map((item) => item.role);
  if (roleNames.some((role) => ["admin", "federation_editor", "club_editor", "committee_editor"].includes(role))) {
    return json({ message: "حسابات الإدارة والموظفين لا تحذف من هذه الصفحة" }, 403);
  }

  return deleteProfile(adminClient, uid, { protectAdmin: true, protectManagedEmployees: true });
}

async function deleteProfile(
  adminClient: ReturnType<typeof createClient>,
  uid: string,
  options: { protectAdmin?: boolean; protectManagedEmployees?: boolean } = {},
) {
  const { data: roles } = await adminClient
    .from("role_assignments")
    .select("role")
    .eq("profile_id", uid);
  const roleNames = (roles ?? []).map((item) => item.role);

  if (options.protectAdmin && roleNames.includes("admin")) {
    return json({ message: "لا يمكن حذف حساب أدمن من هذه العملية" }, 403);
  }
  if (
    options.protectManagedEmployees &&
    roleNames.some((role) => ["federation_editor", "club_editor", "committee_editor"].includes(role))
  ) {
    return json({ message: "حسابات الإدارة والموظفين لا تحذف من هذه الصفحة" }, 403);
  }

  const { data: documents } = await adminClient
    .from("documents")
    .select("storage_bucket, storage_path")
    .eq("profile_id", uid);

  const userDocumentPaths = (documents ?? [])
    .filter((item) => item.storage_bucket === "user-documents" && item.storage_path)
    .map((item) => item.storage_path);

  if (userDocumentPaths.length > 0) {
    await adminClient.storage.from("user-documents").remove(userDocumentPaths);
  }

  await adminClient.from("documents").delete().eq("profile_id", uid);
  await adminClient.from("achievements").delete().eq("profile_id", uid);
  await adminClient.from("experience_entries").delete().eq("profile_id", uid);
  await adminClient.from("medical_records").delete().eq("profile_id", uid);
  await adminClient.from("travel_documents").delete().eq("profile_id", uid);
  await adminClient.from("registration_requests").delete().eq("profile_id", uid);
  await adminClient.from("role_assignments").delete().eq("profile_id", uid);
  await adminClient.from("athlete_profiles").delete().eq("profile_id", uid);
  await adminClient.from("profiles").delete().eq("id", uid);

  const { error } = await adminClient.auth.admin.deleteUser(uid);
  if (error) return json({ message: error.message }, 400);

  return json({ ok: true });
}

function json(payload: unknown, status = 200) {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
