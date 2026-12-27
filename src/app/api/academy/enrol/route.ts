import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function POST(req:NextRequest){
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in to enrol."},{status:401});
 const body=await req.json().catch(()=>({}));if(typeof body.courseId!=="string")return NextResponse.json({error:"A valid course is required."},{status:400});
 const r=await supabaseFetch("rpc/academy_enrol_self",{method:"POST",body:JSON.stringify({p_course_id:body.courseId})});
 if(!r)return NextResponse.json({error:"Sign in required."},{status:401});
 const data=await r.json().catch(()=>null);if(!r.ok)return NextResponse.json({error:data?.message||"Unable to enrol in this course."},{status:r.status});
 return NextResponse.json({enrollmentId:data});
}
