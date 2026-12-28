import {NextResponse} from "next/server";
export async function GET(){
 const url=process.env.NEXT_PUBLIC_SUPABASE_URL!,key=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
 const response=await fetch(url+"/rest/v1/rpc/academy_certification_catalog",{
  method:"POST",headers:{apikey:key,Authorization:"Bearer "+key,"Content-Type":"application/json"},
  body:"{}",cache:"no-store"
 });
 if(!response.ok)return NextResponse.json({error:"Certification catalogue is temporarily unavailable."},{status:503});
 return NextResponse.json({programmes:await response.json()});
}
