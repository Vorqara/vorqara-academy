import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";

export async function POST(req:NextRequest){
  if(!(await getSession())) return NextResponse.json({error:"Sign in required."},{status:401});
  const body=await req.json().catch(()=>({}));
  if(typeof body.programId!=="string"||!/^[0-9a-f-]{36}$/i.test(body.programId)){
    return NextResponse.json({error:"A valid certification programme is required."},{status:400});
  }
  const response=await supabaseFetch("rpc/academy_certification_start",{
    method:"POST",body:JSON.stringify({p_program_id:body.programId})
  });
  if(!response) return NextResponse.json({error:"Sign in required."},{status:401});
  const data=await response.json().catch(()=>null);
  if(!response.ok) return NextResponse.json({error:data?.message||"Unable to start the certification examination."},{status:response.status});
  return NextResponse.json(data);
}
