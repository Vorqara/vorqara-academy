import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";

async function isStaff() {
  const session = await getSession();
  if (!session) return false;
  const check = await supabaseFetch("rpc/academy_is_staff", { method: "POST", body: "{}" });
  return !!check?.ok && !!(await check.json());
}

export async function GET(_request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  if (!(await isStaff())) return NextResponse.json({ error: "Academy administrator access required." }, { status: 403 });
  const { id } = await params;
  const response = await supabaseFetch("rpc/academy_admin_get_course", { method: "POST", body: JSON.stringify({ p_course_id: id }) });
  if (!response?.ok) return NextResponse.json({ error: "Unable to load course." }, { status: 404 });
  return NextResponse.json(await response.json());
}

export async function PUT(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  if (!(await isStaff())) return NextResponse.json({ error: "Academy administrator access required." }, { status: 403 });
  const { id } = await params;
  const body = await request.json();
  if (typeof body.title !== "string" || typeof body.summary !== "string" || !Array.isArray(body.modules)) return NextResponse.json({ error: "Invalid course payload." }, { status: 400 });
  const response = await supabaseFetch("rpc/academy_admin_save_course", {
    method: "POST",
    body: JSON.stringify({ p_course_id: id, p_title: body.title, p_summary: body.summary, p_level: body.level || "Associate", p_estimated_minutes: Number(body.estimated_minutes) || 60, p_modules: body.modules })
  });
  if (!response?.ok) {
    const error = await response?.json().catch(() => ({}));
    return NextResponse.json({ error: error?.message || "Course could not be saved." }, { status: 400 });
  }
  return NextResponse.json(await response.json());
}

export async function POST(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  if (!(await isStaff())) return NextResponse.json({ error: "Academy administrator access required." }, { status: 403 });
  const { id } = await params;
  const { action } = await request.json();
  if (action !== "publish" && action !== "unpublish" && action !== "publish_exam") return NextResponse.json({ error: "Unsupported action." }, { status: 400 });
  const fn = action === "publish_exam" ? "academy_admin_publish_exam_for_course" : action === "publish" ? "academy_admin_publish_course" : "academy_admin_unpublish_course";
  const response = await supabaseFetch("rpc/" + fn, { method: "POST", body: JSON.stringify({ p_course_id: id }) });
  if (!response?.ok) {
    const error = await response?.json().catch(() => ({}));
    return NextResponse.json({ error: error?.message || "Course status could not be changed." }, { status: 400 });
  }
  return NextResponse.json(await response.json());
}
