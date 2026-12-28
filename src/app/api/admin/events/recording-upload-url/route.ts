import {NextRequest,NextResponse} from "next/server";
import {getSession} from "@/lib/supabase-server";
const URL=process.env.NEXT_PUBLIC_SUPABASE_URL!;
const KEY=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
const ALLOWED=new Set(["video/mp4","video/webm"]);
export async function POST(req:NextRequest){
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in required."},{status:401});
 try{
  const b=await req.json();const eventId=String(b.event_id||"");const name=String(b.file_name||"").trim();const mime=String(b.mime_type||"");const size=Number(b.file_size_bytes);
  if(!/^[0-9a-f-]{36}$/i.test(eventId)||!name||name.length>240||/[\\/\\\\]/.test(name)||!ALLOWED.has(mime)||!Number.isInteger(size)||size<1||size>262144000)
   return NextResponse.json({error:"Choose a valid event and an MP4 or WebM recording no larger than 250 MB."},{status:400});
  const safe=name.normalize("NFKD").replace(/[^A-Za-z0-9._-]+/g,"-").replace(/^-+|-+$/g,"").slice(0,160)||"event-recording";
  const path="events/"+eventId+"/"+crypto.randomUUID()+"-"+safe;
  const endpoint=URL+"/storage/v1/object/upload/sign/academy-instructor-content/"+path.split("/").map(encodeURIComponent).join("/");
  const response=await fetch(endpoint,{method:"POST",headers:{apikey:KEY,Authorization:"Bearer "+session.access_token,"Content-Type":"application/json"},body:JSON.stringify({})});
  const data=await response.json().catch(()=>({}));
  if(!response.ok)return NextResponse.json({error:data.message||data.error||"Administrator recording upload permission is required."},{status:response.status});
  if(!data.token)return NextResponse.json({error:"Storage did not return a resumable upload token."},{status:502});
  return NextResponse.json({path,token:data.token});
 }catch{return NextResponse.json({error:"Invalid recording upload request."},{status:400});}
}
