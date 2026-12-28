import {NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function GET(){
 if(!(await getSession()))return NextResponse.json({error:"Sign in required."},{status:401});
 const response=await supabaseFetch("rpc/academy_certification_my_entitlements",{method:"POST",body:"{}"});
 if(!response)return NextResponse.json({error:"Sign in required."},{status:401});
 const data=await response.json().catch(()=>null);
 if(!response.ok)return NextResponse.json({error:data?.message||"Unable to load examination entitlements."},{status:response.status});
 return NextResponse.json({entitlements:data||[]});
}
