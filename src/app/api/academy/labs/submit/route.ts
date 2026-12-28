import {NextRequest,NextResponse} from "next/server";
import {supabaseFetch} from "@/lib/supabase-server";
export async function POST(req:NextRequest){
 try{const b=await req.json();const lab_id=String(b.lab_id||"");const reflection=String(b.reflection||"").trim();
 if(!/^[0-9a-f-]{36}$/i.test(lab_id))return NextResponse.json({error:"Choose a valid exercise."},{status:400});
 if(reflection.length<80||reflection.length>12000)return NextResponse.json({error:"Your reflection must be between 80 and 12000 characters."},{status:400});
 const r=await supabaseFetch("rpc/academy_submit_lab_reflection",{method:"POST",body:JSON.stringify({p_lab_id:lab_id,p_submission:{reflection}})});
 if(!r)return NextResponse.json({error:"Sign in to submit your work."},{status:401});
 const d=await r.json();if(!r.ok)return NextResponse.json({error:d.message||"Submission failed."},{status:400});
 return NextResponse.json({submission:d});
 }catch{return NextResponse.json({error:"Invalid lab submission."},{status:400});}
}