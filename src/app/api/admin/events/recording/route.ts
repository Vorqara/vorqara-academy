import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
export async function POST(req:NextRequest){
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in required."},{status:401});
 try{
  const b=await req.json();const eventId=String(b.event_id||""),path=String(b.storage_path||"");
  if(!/^[0-9a-f-]{36}$/i.test(eventId)||!path.startsWith("events/"+eventId+"/"))return NextResponse.json({error:"Invalid event recording reference."},{status:400});
  const r=await supabaseFetch("rpc/academy_admin_attach_live_event_recording",{method:"POST",body:JSON.stringify({p_event_id:eventId,p_storage_path:path})});
  const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Unable to attach event recording."},{status:r?.status||400});
  return NextResponse.json({recording:d});
 }catch{return NextResponse.json({error:"Invalid recording attachment request."},{status:400});}
}
