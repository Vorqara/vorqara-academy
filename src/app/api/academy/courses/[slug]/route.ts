import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";
const URL = process.env.NEXT_PUBLIC_SUPABASE_URL!;
const KEY = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;

export async function GET(_req: NextRequest, { params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  const session = await getSession();
  if (!session) return NextResponse.json({ error: "Sign in to access course lessons." }, { status: 401 });

  const courseRes = await fetch(
    URL + "/rest/v1/courses?select=id,slug,title,summary,track,level,estimated_minutes,products(name,slug),course_modules(id,title,description,sort_order,lessons(id,title,content_md,sort_order,estimated_minutes,is_preview,academy_lesson_units(id,title,unit_order,learning_objectives,content_md,sources,estimated_minutes,academy_unit_questions(id,question_order,prompt,options,difficulty))))&slug=eq." + encodeURIComponent(slug) + "&status=eq.published",
    { headers: { apikey: KEY, Authorization: "Bearer " + session.access_token }, cache: "no-store" }
  );
  if (!courseRes.ok) return NextResponse.json({ error: "Course catalogue unavailable." }, { status: 502 });
  const rows = await courseRes.json();
  if (!rows.length) return NextResponse.json({ error: "Course not found or not yet published." }, { status: 404 });
  const course = rows[0];

  const enrollmentRes = await supabaseFetch("enrollments?select=id,status,progress_percent&course_id=eq." + encodeURIComponent(course.id) + "&learner_id=eq." + encodeURIComponent(session.user.id));
  const enrollments = enrollmentRes?.ok ? await enrollmentRes.json() : [];
  const enrolled = enrollments.length > 0;
  const progressRes = await supabaseFetch("lesson_progress?select=lesson_id,completed_at&learner_id=eq." + encodeURIComponent(session.user.id));
  const progress = progressRes?.ok ? await progressRes.json() : [];
  const completed = progress.filter((p: { completed_at: string | null }) => !!p.completed_at).map((p: { lesson_id: string }) => p.lesson_id);

  const allLessonIds=(course.course_modules||[]).flatMap((m:any)=>(m.lessons||[]).map((l:any)=>l.id));
  let lessonResources:any[]=[];
  if(enrolled&&allLessonIds.length){const rr=await supabaseFetch("rpc/academy_learner_lesson_resources",{method:"POST",body:JSON.stringify({p_lesson_ids:allLessonIds})});lessonResources=rr?.ok?await rr.json():[];
    for(const resource of lessonResources){const signed=await fetch(URL+"/storage/v1/object/sign/academy-instructor-content/"+String(resource.storage_path).split("/").map(encodeURIComponent).join("/"),{method:"POST",headers:{apikey:KEY,Authorization:"Bearer "+session.access_token,"Content-Type":"application/json"},body:JSON.stringify({expiresIn:1800})});const sd=await signed.json().catch(()=>({}));const path=sd.signedURL||sd.signedUrl||sd.url;resource.signed_url=signed.ok&&path?(String(path).startsWith("http")?path:URL+"/storage/v1"+path):null;}
  }
  course.course_modules = (course.course_modules || []).map((module: { lessons: Array<{ id:string; is_preview: boolean }> }) => ({
    ...module,
    lessons: (module.lessons || []).filter((lesson) => enrolled || lesson.is_preview).map((lesson:any)=>({...lesson,resources:lessonResources.filter((resource:any)=>resource.lesson_id===lesson.id&&!!resource.signed_url)}))
  }));
  const examRes = await supabaseFetch("exams?select=id,title,duration_minutes,pass_mark,question_count&course_id=eq." + encodeURIComponent(course.id) + "&is_published=eq.true");
  const exams = examRes?.ok ? await examRes.json() : [];
  return NextResponse.json({ course, enrolled, progress_percent: enrollments[0]?.progress_percent || 0, completed_lesson_ids: completed, exam: exams[0] || null });
}
