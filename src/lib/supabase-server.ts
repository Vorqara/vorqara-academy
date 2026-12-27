import { cookies } from "next/headers";
import type { NextResponse } from "next/server";
const URL=process.env.NEXT_PUBLIC_SUPABASE_URL!;
const KEY=process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!;
const COOKIE="vorqara_academy_session";
export type AcademySession={access_token:string;refresh_token:string;expires_at:number;user:{id:string;email?:string;user_metadata?:Record<string,unknown>}};
export async function getSession():Promise<AcademySession|null>{
 const jar=await cookies(),raw=jar.get(COOKIE)?.value;if(!raw)return null;
 try{let s=JSON.parse(decodeURIComponent(raw)) as AcademySession;if(!s.access_token||!s.user?.id)return null;
 if(s.expires_at<Date.now()/1000+60&&s.refresh_token){const r=await fetch(URL+"/auth/v1/token?grant_type=refresh_token",{method:"POST",headers:{apikey:KEY,"Content-Type":"application/json"},body:JSON.stringify({refresh_token:s.refresh_token}),cache:"no-store"});if(!r.ok)return null;const d=await r.json();s={access_token:d.access_token,refresh_token:d.refresh_token,expires_at:Math.floor(Date.now()/1000)+d.expires_in,user:d.user};jar.set(COOKIE,encodeURIComponent(JSON.stringify(s)),{httpOnly:true,secure:process.env.NODE_ENV==="production",sameSite:"lax",path:"/",maxAge:604800});}
 return s;}catch{return null;}
}
export function setSessionCookie(r:NextResponse,s:AcademySession){r.cookies.set(COOKIE,encodeURIComponent(JSON.stringify(s)),{httpOnly:true,secure:process.env.NODE_ENV==="production",sameSite:"lax",path:"/",maxAge:604800});}
export function clearSessionCookie(r:NextResponse){r.cookies.set(COOKIE,"",{httpOnly:true,secure:process.env.NODE_ENV==="production",sameSite:"lax",path:"/",maxAge:0});}
export async function supabaseFetch(path:string,init:RequestInit={}){const s=await getSession();if(!s)return null;return fetch(URL+"/rest/v1/"+path,{...init,cache:"no-store",headers:{apikey:KEY,Authorization:"Bearer "+s.access_token,"Content-Type":"application/json",...(init.headers||{})}});}
