import {NextResponse} from "next/server";
export async function GET(){
 const u=process.env.NEXT_PUBLIC_SUPABASE_URL!,k=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
 const r=await fetch(u+"/rest/v1/academy_practical_labs?select=id,slug,title,summary,lab_type,difficulty,instructions_md,estimated_minutes,environment_type,products(name,slug),courses(title,slug,track)&published=eq.true&order=title.asc",{headers:{apikey:k,Authorization:"Bearer "+k},cache:"no-store"});
 if(!r.ok)return NextResponse.json({error:"Practical labs are temporarily unavailable."},{status:503});
 return NextResponse.json({labs:await r.json()});
}