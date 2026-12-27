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
      all_exemptions_eligible:foundations.length>0&&foundations.every((item:any)=>!item.is_required||item.exemption_eligible),
      note:"Readiness results are advisory until course progression enforcement is enabled. A qualifying result records eligibility to bypass the mapped foundation pathway."
    });
  }catch{
    return NextResponse.json({error:"Unable to load foundation readiness."},{status:500});
  }
}
