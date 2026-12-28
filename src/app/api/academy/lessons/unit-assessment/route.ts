import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";

export async function POST(request: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const body = await request.json().catch(() => ({}));
  if (typeof body.unitId !== "string" || !body.answers || typeof body.answers !== "object" || Array.isArray(body.answers)) {
    return NextResponse.json({ error: "A unit and answer selections are required." }, { status: 400 });
  }
  const response = await supabaseFetch("rpc/academy_submit_unit_quiz", {
    method: "POST",
    body: JSON.stringify({ p_unit_id: body.unitId, p_answers: body.answers })
  });
  if (!response) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const data = await response.json().catch(() => null);
  if (!response.ok) return NextResponse.json({ error: data?.message || "Unable to grade this unit assessment." }, { status: response.status });
  return NextResponse.json(data);
}
