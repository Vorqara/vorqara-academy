import {NextRequest,NextResponse} from "next/server";
import {getSession,supabaseFetch} from "@/lib/supabase-server";
const URL=process.env.NEXT_PUBLIC_SUPABASE_URL!;
const KEY=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
export async function POST(req:NextRequest){
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in to watch this recording."},{status:401});
 try{
  const b=await req.json();const eventId=String(b.event_id||"");
  if(!/^[0-9a-f-]{36}$/i.test(eventId))return NextResponse.json({error:"Choose a valid event."},{status:400});
  const r=await supabaseFetch("rpc/academy_get_live_event_recording_path",{method:"POST",body:JSON.stringify({p_event_id:eventId})});
  const d=await r?.json().catch(()=>null);if(!r?.ok)return NextResponse.json({error:d?.message||"Recording unavailable or attendance not verified."},{status:403});
  const path=String(d?.storage_path||"");if(!path.startsWith("events/"+eventId+"/"))return NextResponse.json({error:"Invalid recording reference."},{status:403});
  const endpoint=URL+"/storage/v1/object/sign/academy-instructor-content/"+path.split("/").map(encodeURIComponent).join("/");
  const signed=await fetch(endpoint,{method:"POST",headers:{apikey:KEY,Authorization:"Bearer "+session.access_token,"Content-Type":"application/json"},body:JSON.stringify({expiresIn:900})});
  const result=await signed.json().catch(()=>({}));
  if(!signed.ok)return NextResponse.json({error:result.message||"Unable to create secure recording link."},{status:signed.status});
  const value=result.signedURL||result.signedUrl||result.url;if(!value)return NextResponse.json({error:"Storage did not return a playback link."},{status:502});
  const playback_url=String(value).startsWith("http")?String(value):URL+"/storage/v1"+String(value);
  return NextResponse.json({playback_url,expires_in:900});
 }catch{return NextResponse.json({error:"Invalid recording request."},{status:400});}
}
