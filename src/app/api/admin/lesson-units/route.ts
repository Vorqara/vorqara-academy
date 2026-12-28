import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";

export async function GET(request: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const lessonId = request.nextUrl.searchParams.get("lessonId");
  if (!lessonId) return NextResponse.json({ error: "Lesson ID is required." }, { status: 400 });
  const response = await supabaseFetch("rpc/academy_admin_get_lesson_units", {
    method: "POST", body: JSON.stringify({ p_lesson_id: lessonId })
  });
  if (!response) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const data = await response.json().catch(() => null);
  if (!response.ok) return NextResponse.json({ error: data?.message || "Unable to load lesson units." }, { status: response.status });
  return NextResponse.json({ units: data });
}

export async function PATCH(request: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const body = await request.json().catch(() => ({}));
  if (typeof body.unitId !== "string" || !["approve", "return_to_draft"].includes(body.decision)) {
    return NextResponse.json({ error: "A unit and valid review decision are required." }, { status: 400 });
  }
  const response = await supabaseFetch("rpc/academy_admin_review_lesson_unit", {
    method: "POST", body: JSON.stringify({ p_unit_id: body.unitId, p_decision: body.decision })
  });
  if (!response) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const data = await response.json().catch(() => null);
  if (!response.ok) return NextResponse.json({ error: data?.message || "Unable to review lesson unit." }, { status: response.status });
  return NextResponse.json(data);
}

export async function POST(request: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const body = await request.json().catch(() => ({}));
  if (typeof body.lessonId !== "string" || !body.unit || !Array.isArray(body.questions)) {
    return NextResponse.json({ error: "Lesson, unit content and assessment questions are required." }, { status: 400 });
  }
  const response = await supabaseFetch("rpc/academy_admin_save_lesson_unit", {
    method: "POST",
    body: JSON.stringify({ p_lesson_id: body.lessonId, p_unit: body.unit, p_questions: body.questions })
  });
  if (!response) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const data = await response.json().catch(() => null);
  if (!response.ok) return NextResponse.json({ error: data?.message || "Unable to save lesson unit." }, { status: response.status });
  return NextResponse.json(data);
}

export async function PUT(request: NextRequest) {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const body = await request.json().catch(() => ({}));
  if (typeof body.lessonId !== "string") return NextResponse.json({ error: "Lesson ID is required." }, { status: 400 });
  const response = await supabaseFetch("rpc/academy_admin_publish_lesson_units", {
    method: "POST", body: JSON.stringify({ p_lesson_id: body.lessonId })
  });
  if (!response) return NextResponse.json({ error: "Sign in required." }, { status: 401 });
  const data = await response.json().catch(() => null);
  if (!response.ok) return NextResponse.json({ error: data?.message || "Lesson publication gate was not satisfied." }, { status: response.status });
  return NextResponse.json(data);
}
