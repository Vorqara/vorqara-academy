import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function GET(){
 if(!(await getSession()))return NextResponse.json({error:"Sign in to track foundation progress."},{status:401});
 const r=await supabaseFetch("rpc/academy_get_foundation_progress",{method:"POST",body:"{}"});
 const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to load foundation progress."},{status:r?.status||400});
 return NextResponse.json({progress:d||[]});
}
export async function POST(req:NextRequest){
 if(!(await getSession()))return NextResponse.json({error:"Sign in to track foundation progress."},{status:401});
 try{
  const b=await req.json();const pathId=String(b.path_id||"");const moduleIndex=Number(b.module_index);
  if(!/^[0-9a-f-]{36}$/i.test(pathId)||!Number.isInteger(moduleIndex)||moduleIndex<0||moduleIndex>100)return NextResponse.json({error:"Choose a valid foundation unit."},{status:400});
  const r=await supabaseFetch("rpc/academy_mark_foundation_unit_complete",{method:"POST",body:JSON.stringify({p_path_id:pathId,p_module_index:moduleIndex})});
  const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to save foundation progress."},{status:r?.status||400});
  return NextResponse.json({progress:d});
 }catch{return NextResponse.json({error:"Invalid foundation progress request."},{status:400});}
}
