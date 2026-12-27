import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";

export async function POST(req:NextRequest){
  if(!(await getSession())) return NextResponse.json({error:"Sign in required."},{status:401});
  const body=await req.json().catch(()=>({}));
  if(typeof body.attemptId!=="string"||!/^[0-9a-f-]{36}$/i.test(body.attemptId)||
     !body.answers||typeof body.answers!=="object"||Array.isArray(body.answers)){
    return NextResponse.json({error:"Invalid certification examination submission."},{status:400});
  }
  const response=await supabaseFetch("rpc/academy_certification_submit",{
    method:"POST",body:JSON.stringify({p_attempt_id:body.attemptId,p_answers:body.answers})
  });
  if(!response) return NextResponse.json({error:"Sign in required."},{status:401});
  const data=await response.json().catch(()=>null);
  if(!response.ok) return NextResponse.json({error:data?.message||"Unable to submit the certification examination."},{status:response.status});
  return NextResponse.json(data);
}
