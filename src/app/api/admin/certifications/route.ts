import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";

async function authorise(){
 if(!(await getSession()))return "unauthenticated";
 const r=await supabaseFetch("rpc/academy_is_staff",{method:"POST",body:"{}"});
 return r?.ok&&(await r.json())?"ok":"forbidden";
}
async function callRpc(name:string,body:Record<string,unknown>){
 const r=await supabaseFetch("rpc/"+name,{method:"POST",body:JSON.stringify(body)});
 const d=await r?.json().catch(()=>null);
 return {ok:!!r?.ok,status:r?.status||500,data:d};
}
function errorResponse(status:string){
 return status==="unauthenticated"
  ?NextResponse.json({error:"Sign in required."},{status:401})
  :NextResponse.json({error:"Academy administrator access required."},{status:403});
}
export async function GET(req:NextRequest){
 const a=await authorise();if(a!=="ok")return errorResponse(a);
 const programs=await callRpc("academy_admin_certification_programs",{});
 if(!programs.ok)return NextResponse.json({error:programs.data?.message||"Unable to load certification programmes."},{status:500});
 const programId=req.nextUrl.searchParams.get("program_id");
 if(!programId)return NextResponse.json({programmes:programs.data||[]});
 if(!/^[0-9a-f-]{36}$/i.test(programId))return NextResponse.json({error:"Invalid certification programme."},{status:400});
 const questions=await callRpc("academy_admin_certification_questions",{p_program_id:programId});
 if(!questions.ok)return NextResponse.json({error:questions.data?.message||"Unable to load question bank."},{status:questions.status});
 return NextResponse.json({programmes:programs.data||[],questions:questions.data||[]});
}
export async function PATCH(req:NextRequest){
 const a=await authorise();if(a!=="ok")return errorResponse(a);
 try{
  const b=await req.json();
  if(typeof b.question_id!=="string"||!/^[0-9a-f-]{36}$/i.test(b.question_id))return NextResponse.json({error:"Invalid question ID."},{status:400});
  const r=await callRpc("academy_admin_review_certification_question",{
   p_question_id:b.question_id,
   p_technical_review_status:b.technical_review_status,
   p_owner_approval_status:b.owner_approval_status,
   p_sme_validation_status:b.sme_validation_status,
   p_sme_reviewer_name:b.sme_reviewer_name||"",
   p_sme_review_reference:b.sme_review_reference||"",
   p_review_notes:b.review_notes||""
  });
  if(!r.ok)return NextResponse.json({error:r.data?.message||"Unable to save review."},{status:r.status});
  return NextResponse.json({review:r.data});
 }catch{return NextResponse.json({error:"Invalid review request."},{status:400});}
}
export async function PUT(req:NextRequest){
 const a=await authorise();if(a!=="ok")return errorResponse(a);
 try{
  const b=await req.json();
  if(typeof b.question_id!=="string"||!/^[0-9a-f-]{36}$/i.test(b.question_id)||!Array.isArray(b.options))return NextResponse.json({error:"Invalid question update."},{status:400});
  const r=await callRpc("academy_admin_update_certification_question",{
   p_question_id:b.question_id,p_prompt:b.prompt,p_options:b.options,p_answer_key:b.answer_key,
   p_explanation:b.explanation,p_domain:b.domain,p_difficulty:b.difficulty
  });
  if(!r.ok)return NextResponse.json({error:r.data?.message||"Unable to update question."},{status:r.status});
  return NextResponse.json({question:r.data});
 }catch{return NextResponse.json({error:"Invalid question update."},{status:400});}
}
export async function POST(req:NextRequest){
 const a=await authorise();if(a!=="ok")return errorResponse(a);
 try{
  const b=await req.json();
  if(typeof b.program_id!=="string"||!/^[0-9a-f-]{36}$/i.test(b.program_id)||typeof b.published!=="boolean")return NextResponse.json({error:"Invalid publication request."},{status:400});
  const r=await callRpc("academy_admin_set_certification_program_published",{p_program_id:b.program_id,p_published:b.published});
  if(!r.ok)return NextResponse.json({error:r.data?.message||"Unable to update programme publication."},{status:r.status});
  return NextResponse.json({programme:r.data});
 }catch{return NextResponse.json({error:"Invalid publication request."},{status:400});}
}
