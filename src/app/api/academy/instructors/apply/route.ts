import { NextRequest, NextResponse } from "next/server";
import { supabaseFetch } from "@/lib/supabase-server";
export async function POST(req:NextRequest){
 try{
  const body=await req.json();
  const display_name=String(body.display_name||"").trim();
  const biography=String(body.biography||"").trim();
  const expertise=Array.isArray(body.expertise)?body.expertise.map((x:unknown)=>String(x).trim()).filter(Boolean).slice(0,12):[];
  const instructor_type=String(body.instructor_type||"product_instructor");
  if(display_name.length<2||display_name.length>100) return NextResponse.json({error:"Enter a display name between 2 and 100 characters."},{status:400});
  const r=await supabaseFetch("rpc/academy_apply_as_instructor",{method:"POST",body:JSON.stringify({p_display_name:display_name,p_biography:biography,p_expertise:expertise,p_instructor_type:instructor_type})});
  if(!r)return NextResponse.json({error:"Please sign in to apply."},{status:401});
  const data=await r.json();if(!r.ok)return NextResponse.json({error:data.message||"Unable to submit application."},{status:400});
  return NextResponse.json({application:data});
 }catch{return NextResponse.json({error:"Invalid application request."},{status:400});}
}