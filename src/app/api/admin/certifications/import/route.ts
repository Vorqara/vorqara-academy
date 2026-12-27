import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function POST(req:NextRequest){
 if(!(await getSession()))return NextResponse.json({error:"Sign in required."},{status:401});
 const staff=await supabaseFetch("rpc/academy_is_staff",{method:"POST",body:"{}"});
 if(!staff?.ok||!(await staff.json()))return NextResponse.json({error:"Academy administrator access required."},{status:403});
 try{
  const b=await req.json();
  if(typeof b.program_id!=="string"||!/^[0-9a-f-]{36}$/i.test(b.program_id)||!Array.isArray(b.questions))
   return NextResponse.json({error:"A programme and a JSON question array are required."},{status:400});
  const r=await supabaseFetch("rpc/academy_admin_import_certification_questions",{
   method:"POST",body:JSON.stringify({p_program_id:b.program_id,p_questions:b.questions})
  });
  const d=await r?.json().catch(()=>null);
  if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to import questions."},{status:r?.status||400});
  return NextResponse.json({result:d});
 }catch{return NextResponse.json({error:"Invalid import payload."},{status:400});}
}
