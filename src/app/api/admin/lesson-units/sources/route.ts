import { NextRequest, NextResponse } from "next/server";
import { getSession, supabaseFetch } from "@/lib/supabase-server";
export async function POST(request: NextRequest) {
 const session=await getSession(); if(!session)return NextResponse.json({error:"Sign in required."},{status:401});
 const body=await request.json().catch(()=>({}));
 if(typeof body.unitId!=="string"||!Array.isArray(body.sources))return NextResponse.json({error:"Unit ID and source references are required."},{status:400});
 const response=await supabaseFetch("rpc/academy_admin_save_unit_sources",{method:"POST",body:JSON.stringify({p_unit_id:body.unitId,p_sources:body.sources})});
 if(!response)return NextResponse.json({error:"Sign in required."},{status:401});
 const data=await response.json().catch(()=>null);if(!response.ok)return NextResponse.json({error:data?.message||"Unable to save references."},{status:response.status});
 return NextResponse.json(data);
}
