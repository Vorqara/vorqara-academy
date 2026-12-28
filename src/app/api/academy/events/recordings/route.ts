import {NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function GET(){
 if(!(await getSession()))return NextResponse.json({error:"Sign in to view recordings from events you attended."},{status:401});
 const r=await supabaseFetch("rpc/academy_list_attended_event_recordings",{method:"POST",body:"{}"});
 const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to load event recordings."},{status:r?.status||400});
 return NextResponse.json({recordings:d||[]});
}
