import {NextRequest,NextResponse} from "next/server";
import {supabaseFetch} from "@/lib/supabase-server";

export async function GET(req:NextRequest){
  const courseId=req.nextUrl.searchParams.get("course_id")||"";
  if(!/^[0-9a-f-]{36}$/i.test(courseId)){
    return NextResponse.json({error:"A valid course_id is required."},{status:400});
  }
  try{
    const response=await supabaseFetch("rpc/academy_course_foundation_readiness",{
      method:"POST",
      body:JSON.stringify({p_course_id:courseId})
    });
    if(!response)return NextResponse.json({error:"Sign in to view your foundation readiness."},{status:401});
    const data=await response.json();
    if(!response.ok)return NextResponse.json({error:data.message||"Unable to load foundation readiness."},{status:400});
    const foundations=Array.isArray(data)?data:[];
    return NextResponse.json({
      foundations,
      recommended_for_review:foundations.filter((item:any)=>item.readiness_status==="recommended"||item.readiness_status==="foundation_required").map((item:any)=>item.foundation_slug),
      note:"Foundation pathways are optional. Readiness results are recommendations only and never gate course enrolment, lesson access, course assessments or professional certification."
    });
  }catch{
    return NextResponse.json({error:"Unable to load foundation readiness."},{status:500});
  }
}
