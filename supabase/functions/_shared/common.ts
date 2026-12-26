// Utilitas bersama untuk Edge Function publik (pendaftaran dan inquiry).
// Dipanggil dari website publik (Cloudflare Pages), jadi CORS dibatasi ke satu origin.
import {
  createClient,
  type SupabaseClient,
} from "npm:@supabase/supabase-js@2.78.0";

const ALLOWED_ORIGIN = Deno.env.get("ALLOWED_ORIGIN") ?? "";

export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": ALLOWED_ORIGIN,
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "content-type",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "content-type": "application/json" },
  });
}

// Di belakang Cloudflare, IP klien ada di cf-connecting-ip.
// Jika tidak lewat Cloudflare, gunakan x-forwarded-for (perlu dikonfirmasi saat deploy).
export function clientIp(req: Request): string | null {
  const cf = req.headers.get("cf-connecting-ip");
  if (cf) return cf;
  const xff = req.headers.get("x-forwarded-for");
  return xff ? xff.split(",")[0].trim() : null;
}

// Client dengan service_role: hanya dipakai di server, tidak pernah dikirim ke browser.
export function serviceClient(): SupabaseClient {
  return createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
    { auth: { persistSession: false } }
  );
}

// Verifikasi token Cloudflare Turnstile di sisi server (SRS FR-PUB-008).
export async function verifyTurnstile(
  token: string,
  ip: string | null
): Promise<boolean> {
  if (!token) return false;
  const form = new URLSearchParams({
    secret: Deno.env.get("TURNSTILE_SECRET_KEY") ?? "",
    response: token,
  });
  if (ip) form.set("remoteip", ip);
  const res = await fetch(
    "https://challenges.cloudflare.com/turnstile/v0/siteverify",
    {
      method: "POST",
      body: form,
    }
  );
  const data = (await res.json()) as { success?: boolean };
  return data.success === true;
}

// Rate limit lewat fungsi rate_limit_consume (migrasi 0003).
export async function rateLimit(
  sb: SupabaseClient,
  key: string,
  max: number,
  window: string
): Promise<boolean> {
  const { data, error } = await sb.rpc("rate_limit_consume", {
    p_key: key,
    p_max: max,
    p_window: window,
  });
  if (error) {
    console.error("rate_limit_consume gagal", error.message);
    return false; // gagal-tertutup: lebih aman menolak daripada membuka spam
  }
  return data === true;
}

// Terjemahkan error PostgreSQL ke respons yang aman untuk publik.
// Pesan dari fungsi database sudah dalam bahasa Indonesia dan tidak memuat detail internal.
export function mapDbError(error: {
  code?: string;
  message: string;
}): Response {
  switch (error.code) {
    case "23505": // unique_violation: email duplikat, stand terpakai
    case "23514": // check_violation: event tutup, kuota penuh, stand tidak valid
      return json({ error: error.message }, 409);
    case "42501":
      return json({ error: "Akses ditolak" }, 403);
    default:
      console.error("database error", error.code, error.message);
      return json({ error: "Terjadi kesalahan, coba lagi nanti" }, 500);
  }
}

export const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
export const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
export const PHONE_RE = /^\+?[0-9 ()-]{8,20}$/;

export function str(v: unknown, max: number): string | null {
  if (typeof v !== "string") return null;
  const t = v.trim();
  return t.length > 0 && t.length <= max ? t : null;
}
