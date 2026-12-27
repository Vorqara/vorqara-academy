import {NextResponse} from "next/server";
export async function GET(){
 const u=process.env.NEXT_PUBLIC_SUPABASE_URL!,k=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
 const r=await fetch(u+"/rest/v1/academy_foundation_paths?select=id,slug,title,summary,target_tracks,modules,readiness_required,sort_order&published=eq.true&order=sort_order.asc",{headers:{apikey:k,Authorization:"Bearer "+k},cache:"no-store"});
 if(!r.ok)return NextResponse.json({error:"Foundation pathways are temporarily unavailable."},{status:503});
 return NextResponse.json({foundations:await r.json()});
}