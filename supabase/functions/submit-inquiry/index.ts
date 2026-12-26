// POST /submit-inquiry — pertanyaan dari pengunjung (FR-PUB-008).
// Minimal satu kontak (email atau nomor) wajib diisi (ditegakkan juga di tabel inquiries).
import {
  corsHeaders,
  json,
  clientIp,
  serviceClient,
  verifyTurnstile,
  rateLimit,
  mapDbError,
  EMAIL_RE,
  PHONE_RE,
  str,
} from "../_shared/common.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS")
    return new Response(null, { headers: corsHeaders });
  if (req.method !== "POST")
    return json({ error: "Metode tidak diizinkan" }, 405);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return json({ error: "Permintaan tidak valid" }, 400);
  }
  if (typeof body.website === "string" && body.website !== "") {
    return json({ error: "Permintaan tidak valid" }, 400);
  }

  const ip = clientIp(req);
  if (!(await verifyTurnstile(String(body.turnstileToken ?? ""), ip))) {
    return json({ error: "Verifikasi gagal, muat ulang halaman" }, 403);
  }

  const sb = serviceClient();
  // Batas usulan: 5 inquiry per IP per jam
  if (!(await rateLimit(sb, `inquiry:${ip ?? "unknown"}`, 5, "1 hour"))) {
    return json({ error: "Terlalu banyak permintaan, coba lagi nanti" }, 429);
  }

  const name = str(body.name, 100);
  const subject = str(body.subject, 150);
  const message = str(body.message, 2000);
  if (!name || !subject || !message)
    return json({ error: "Nama, subjek, dan pesan wajib diisi" }, 422);

  const email = body.email ? str(body.email, 254) : null;
  const phone = body.phone ? str(body.phone, 20) : null;
  if (email && !EMAIL_RE.test(email))
    return json({ error: "Email tidak valid" }, 422);
  if (phone && !PHONE_RE.test(phone))
    return json({ error: "Nomor kontak tidak valid" }, 422);
  if (!email && !phone)
    return json({ error: "Isi email atau nomor kontak" }, 422);

  const { error } = await sb
    .from("inquiries")
    .insert({ name, subject, message, email, phone });
  if (error) return mapDbError(error);

  return json({ ok: true }, 201);
});
