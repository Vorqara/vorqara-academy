import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";

export async function GET() {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const check = await supabaseFetch("rpc/academy_is_staff", { method: "POST", body: "{}" });
  if (!check?.ok || !(await check.json())) return NextResponse.json({ error: "Academy administrator access required." }, { status: 403 });
  const response = await supabaseFetch("rpc/academy_admin_overview", { method: "POST", body: "{}" });
  if (!response?.ok) return NextResponse.json({ error: "Unable to load Academy administration." }, { status: 500 });
  return NextResponse.json(await response.json());
}
