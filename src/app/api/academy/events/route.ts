import { NextRequest,NextResponse } from "next/server";
import { supabaseFetch } from "@/lib/supabase-server";
const URL=process.env.NEXT_PUBLIC_SUPABASE_URL!,KEY=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
export async function GET(){
 const q="academy_live_events?select=id,slug,title,description,event_type,is_free,price_minor,currency,starts_at,ends_at,capacity,status&status=eq.published&ends_at=gt."+encodeURIComponent(new Date().toISOString())+"&order=starts_at.asc";
 const r=await fetch(URL+"/rest/v1/"+q,{headers:{apikey:KEY},cache:"no-store"});
 if(!r.ok)return NextResponse.json({error:"Unable to load Academy Live events."},{status:502});
 return NextResponse.json({events:await r.json()});
}
export async function POST(req:NextRequest){
 try{const body=await req.json();const event_id=String(body.event_id||"");
 if(!/^[0-9a-f-]{36}$/i.test(event_id))return NextResponse.json({error:"Choose a valid event."},{status:400});
 const r=await supabaseFetch("rpc/academy_register_live_event",{method:"POST",body:JSON.stringify({p_event_id:event_id})});
 if(!r)return NextResponse.json({error:"Please sign in to register."},{status:401});
 const data=await r.json();if(!r.ok)return NextResponse.json({error:data.message||"Registration failed."},{status:400});
 return NextResponse.json({registration:data});
 }catch{return NextResponse.json({error:"Invalid registration request."},{status:400});}
}