import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
function cell(value:unknown){const s=String(value??"");return '"'+s.replace(/"/g,'""')+'"';}
export async function GET(req:NextRequest){
 if(!(await getSession()))return NextResponse.json({error:"Sign in required."},{status:401});
 const staff=await supabaseFetch("rpc/academy_is_staff",{method:"POST",body:"{}"});
 if(!staff?.ok||!(await staff.json()))return NextResponse.json({error:"Academy administrator access required."},{status:403});
 const id=req.nextUrl.searchParams.get("program_id")||"";
 if(!/^[0-9a-f-]{36}$/i.test(id))return NextResponse.json({error:"A valid certification programme is required."},{status:400});
 const response=await supabaseFetch("rpc/academy_admin_certification_questions",{method:"POST",body:JSON.stringify({p_program_id:id})});
 const data=await response?.json().catch(()=>null);
 if(!response?.ok)return NextResponse.json({error:data?.message||"Unable to export question bank."},{status:response?.status||500});
 const questions=Array.isArray(data)?data:[];
 const header=["question_id","prompt","option_A","option_B","option_C","option_D","answer_key","explanation","domain","difficulty","technical_review_status","owner_approval_status","sme_validation_status","sme_reviewer_name","sme_review_reference","review_notes"];
 const rows=questions.map(q=>[q.id,q.prompt,...(Array.isArray(q.options)?q.options:[]),q.answer_key,q.explanation,q.domain,q.difficulty,q.technical_review_status,q.owner_approval_status,q.sme_validation_status,q.sme_reviewer_name,q.sme_review_reference,q.review_notes].map(cell).join(","));
 const csv="\uFEFF"+[header.map(cell).join(","),...rows].join("\r\n");
 return new NextResponse(csv,{headers:{
  "Content-Type":"text/csv; charset=utf-8",
  "Content-Disposition":'attachment; filename="vorqara-certification-question-review-'+id+'.csv"',
  "Cache-Control":"no-store"
 }});
}
