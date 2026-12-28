import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";
export async function GET(request: NextRequest) {
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in required."},{status:401});
 const courseId=request.nextUrl.searchParams.get("courseId");if(!courseId)return NextResponse.json({error:"Course ID is required."},{status:400});
 const response=await supabaseFetch("rpc/academy_admin_list_course_lessons",{method:"POST",body:JSON.stringify({p_course_id:courseId})});
 if(!response)return NextResponse.json({error:"Sign in required."},{status:401});
 const data=await response.json().catch(()=>null);if(!response.ok)return NextResponse.json({error:data?.message||"Unable to load course lessons."},{status:response.status});
 return NextResponse.json({lessons:data});
}
