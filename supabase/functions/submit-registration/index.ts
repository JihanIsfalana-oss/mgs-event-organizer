// POST /submit-registration — pendaftaran tenant dari website publik.
// Alur: honeypot -> Turnstile -> rate limit -> validasi -> create_registration (kuota & stand dikunci di DB).
import {
  corsHeaders,
  json,
  clientIp,
  serviceClient,
  verifyTurnstile,
  rateLimit,
  mapDbError,
  EMAIL_RE,
  UUID_RE,
  PHONE_RE,
  str,
} from "../_shared/common.ts";

const TENANT_TYPES = ["company", "individual"];
const CATEGORIES = [
  "fashion",
  "food_beverage",
  "multi_product",
  "beauty",
  "accessories",
  "handmade",
];

type Valid = {
  p_event_id: string;
  p_tenant_type: string;
  p_business_name: string;
  p_contact_person: string;
  p_contact_email: string;
  p_phone: string;
  p_business_category: string;
  p_business_description: string;
  p_address: string;
  p_stand_id: string | null;
};

function validate(b: Record<string, unknown>): Valid | string {
  const eventId = str(b.event_id, 36);
  if (!eventId || !UUID_RE.test(eventId)) return "Event tidak valid";
  if (!TENANT_TYPES.includes(String(b.tenant_type)))
    return "Tipe tenant tidak valid";
  const businessName = str(b.business_name, 150);
  if (!businessName) return "Nama usaha wajib diisi";
  const contactPerson = str(b.contact_person, 100);
  if (!contactPerson) return "Nama penanggung jawab wajib diisi";
  const email = str(b.contact_email, 254);
  if (!email || !EMAIL_RE.test(email)) return "Email tidak valid";
  const phone = str(b.phone, 20);
  if (!phone || !PHONE_RE.test(phone)) return "Nomor kontak tidak valid";
  if (!CATEGORIES.includes(String(b.business_category)))
    return "Kategori usaha tidak valid";
  const description = str(b.business_description, 1000);
  if (!description) return "Deskripsi usaha wajib diisi";
  const address = str(b.address, 500);
  if (!address) return "Alamat wajib diisi";
  let standId: string | null = null;
  if (b.stand_id !== undefined && b.stand_id !== null && b.stand_id !== "") {
    const s = str(b.stand_id, 36);
    if (!s || !UUID_RE.test(s)) return "Stand tidak valid";
    standId = s;
  }
  return {
    p_event_id: eventId,
    p_tenant_type: String(b.tenant_type),
    p_business_name: businessName,
    p_contact_person: contactPerson,
    p_contact_email: email,
    p_phone: phone,
    p_business_category: String(b.business_category),
    p_business_description: description,
    p_address: address,
    p_stand_id: standId,
  };
}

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

  // Honeypot: field tersembunyi yang hanya diisi bot
  if (typeof body.website === "string" && body.website !== "") {
    return json({ error: "Permintaan tidak valid" }, 400);
  }

  const ip = clientIp(req);
  if (!(await verifyTurnstile(String(body.turnstileToken ?? ""), ip))) {
    return json({ error: "Verifikasi gagal, muat ulang halaman" }, 403);
  }

  const sb = serviceClient();
  // Batas usulan: 10 pendaftaran per IP per jam (dapat diubah setelah uji beban)
  if (!(await rateLimit(sb, `registration:${ip ?? "unknown"}`, 10, "1 hour"))) {
    return json({ error: "Terlalu banyak permintaan, coba lagi nanti" }, 429);
  }

  const v = validate(body);
  if (typeof v === "string") return json({ error: v }, 422);

  const { data, error } = await sb.rpc("create_registration", v);
  if (error) return mapDbError(error);

  const row = Array.isArray(data) ? data[0] : data;
  return json({ registration_code: row.out_registration_code }, 201);
});
