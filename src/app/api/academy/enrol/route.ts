import {NextRequest,NextResponse} from "next/server";
import {getSession} from "@/lib/supabase-server";
export async function POST(_req:NextRequest){
 const session=await getSession();
 if(!session)return NextResponse.json({error:"Sign in to continue."},{status:401});
 return NextResponse.json({error:"Course enrolment requires a valid training voucher. Checkout will be available after payment activation."},{status:403});
}
