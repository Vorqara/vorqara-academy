import {NextRequest,NextResponse} from "next/server";
import {getSession} from "@/lib/supabase-server";
const URL=process.env.NEXT_PUBLIC_SUPABASE_URL!;
const KEY=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
const ALLOWED=new Set(["video/mp4","video/webm","application/pdf","application/vnd.openxmlformats-officedocument.presentationml.presentation","application/vnd.openxmlformats-officedocument.wordprocessingml.document","text/vtt","text/plain"]);
export async function POST(req:NextRequest){
 const session=await getSession();if(!session)return NextResponse.json({error:"Sign in required."},{status:401});
 try{
  const body=await req.json();const name=String(body.file_name||"").trim();const mime=String(body.mime_type||"");const size=Number(body.file_size_bytes);
  if(!name||name.length>240||/[\\/\\\\]/.test(name)||!ALLOWED.has(mime)||!Number.isInteger(size)||size<1||size>262144000)return NextResponse.json({error:"Unsupported file or file exceeds the 250 MB limit."},{status:400});
  const safe=name.normalize("NFKD").replace(/[^A-Za-z0-9._-]+/g,"-").replace(/^-+|-+$/g,"").slice(0,160)||"academy-resource";
  const path=session.user.id+"/"+crypto.randomUUID()+"/"+safe;
  const endpoint=URL+"/storage/v1/object/upload/sign/academy-instructor-content/"+path.split("/").map(encodeURIComponent).join("/");
  const response=await fetch(endpoint,{method:"POST",headers:{apikey:KEY,Authorization:"Bearer "+session.access_token,"Content-Type":"application/json"},body:JSON.stringify({})});
  const data=await response.json().catch(()=>({}));
  if(!response.ok)return NextResponse.json({error:data.message||data.error||"Upload permission denied. Approved instructor access is required."},{status:response.status});
  const signed=data.signedURL||data.signedUrl||data.url;
  if(!signed)return NextResponse.json({error:"Storage did not return a signed upload URL."},{status:502});
  const upload_url=String(signed).startsWith("http")?String(signed):URL+"/storage/v1"+String(signed);
  return NextResponse.json({path,upload_url,token:data.token||null});
 }catch{return NextResponse.json({error:"Invalid upload request."},{status:400});}
}
