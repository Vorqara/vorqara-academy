import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function GET(req:NextRequest){
 if(!(await getSession()))return NextResponse.json({error:"Sign in required."},{status:401});
 const id=req.nextUrl.searchParams.get("organizationId");if(!id)return NextResponse.json({error:"Organisation is required."},{status:400});
 const [coursesRes,historyRes]=await Promise.all([
  supabaseFetch("rpc/academy_org_assignable_courses",{method:"POST",body:JSON.stringify({p_organization_id:id})}),
  supabaseFetch("rpc/academy_org_assignment_history",{method:"POST",body:JSON.stringify({p_organization_id:id})})
 ]);
 if(!coursesRes?.ok||!historyRes?.ok)return NextResponse.json({error:"Unable to load organisation course assignments."},{status:403});
 return NextResponse.json({courses:await coursesRes.json(),assignments:await historyRes.json()});
}
export async function POST(req:NextRequest){
 if(!(await getSession()))return NextResponse.json({error:"Sign in required."},{status:401});
 const b=await req.json().catch(()=>({}));
 if(typeof b.organizationId!=="string"||typeof b.courseId!=="string"||!Array.isArray(b.userIds)||b.userIds.length<1||b.userIds.length>500||!b.userIds.every((x:unknown)=>typeof x==="string"))return NextResponse.json({error:"Select a course and at least one valid employee."},{status:400});
 const r=await supabaseFetch("rpc/academy_org_assign_free_course",{method:"POST",body:JSON.stringify({p_organization_id:b.organizationId,p_course_id:b.courseId,p_user_ids:b.userIds,p_due_at:b.dueAt||null,p_is_mandatory:b.isMandatory!==false})});
 const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to assign course."},{status:r?.status||400});
 return NextResponse.json(d);
}
