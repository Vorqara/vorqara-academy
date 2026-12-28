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
  if(b.programme){
   if(typeof b.programme.code!=="string"||typeof b.programme.level!=="string"||typeof b.programme.product!=="string")return NextResponse.json({error:"Certification bank programme metadata is incomplete."},{status:400});
   const catalogue=await supabaseFetch("rpc/academy_admin_certification_programs",{method:"POST",body:"{}"});
   const programmes=catalogue?.ok?await catalogue.json():null;
   const target=Array.isArray(programmes)?programmes.find((p:{id:string;credential_code:string;level:string;product:string})=>p.id===b.program_id):null;
   if(!target)return NextResponse.json({error:"The selected certification programme could not be verified."},{status:400});
   if(target.id!==b.programme.id||target.credential_code!==b.programme.code||target.level!==b.programme.level||target.product!==b.programme.product)return NextResponse.json({error:"The selected JSON bank does not match the selected certification programme."},{status:400});
  }
  const r=await supabaseFetch("rpc/academy_admin_import_certification_questions",{
   method:"POST",body:JSON.stringify({p_program_id:b.program_id,p_questions:b.questions})
  });
  const d=await r?.json().catch(()=>null);
  if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to import questions."},{status:r?.status||400});
  return NextResponse.json({result:d});
 }catch{return NextResponse.json({error:"Invalid import payload."},{status:400});}
}
