import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";

export async function POST(req:NextRequest){
 const session=await getSession();
 if(!session)return NextResponse.json({error:"Sign in to enrol in free Academy training."},{status:401});
 let body:{courseId?:string};
 try{body=await req.json()}catch{return NextResponse.json({error:"A valid course is required."},{status:400})}
 if(!body.courseId||!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(body.courseId)){
  return NextResponse.json({error:"A valid course is required."},{status:400});
 }
 const response=await supabaseFetch("rpc/academy_enrol_free_course",{
  method:"POST",
  body:JSON.stringify({p_course_id:body.courseId})
 });
 if(!response)return NextResponse.json({error:"Sign in to continue."},{status:401});
 const data=await response.json().catch(()=>({}));
 if(!response.ok)return NextResponse.json({error:data.message||"Unable to enrol in this course."},{status:response.status===401?401:400});
 return NextResponse.json({enrollment:data,success:true});
}
