import {NextRequest,NextResponse} from "next/server";
import {supabaseFetch} from "@/lib/supabase-server";

export async function GET(req:NextRequest){
 const token=req.nextUrl.searchParams.get("token")||"";
 if(!/^[0-9a-f-]{36}$/i.test(token)) return NextResponse.json({error:"A valid verification token is required."},{status:400});
 const publicUrl=process.env.NEXT_PUBLIC_SUPABASE_URL!,key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
 const certification=await fetch(publicUrl+"/rest/v1/rpc/academy_certification_certificate_verify",{
  method:"POST",headers:{apikey:key,Authorization:"Bearer "+key,"Content-Type":"application/json"},
  body:JSON.stringify({p_token:token}),cache:"no-store"
 });
 if(!certification.ok) return NextResponse.json({error:"Credential verification is temporarily unavailable."},{status:503});
 const credential=await certification.json();
 if(credential?.status!=="not_found") return NextResponse.json(credential);
 const legacy=await fetch(publicUrl+"/rest/v1/rpc/academy_verify_certificate",{
  method:"POST",headers:{apikey:key,Authorization:"Bearer "+key,"Content-Type":"application/json"},
  body:JSON.stringify({p_token:token}),cache:"no-store"
 });
 if(!legacy.ok) return NextResponse.json({error:"Credential verification is temporarily unavailable."},{status:503});
 const rows=await legacy.json();
 return NextResponse.json(rows?.[0]||{valid:false,status:"not_found"});
}
