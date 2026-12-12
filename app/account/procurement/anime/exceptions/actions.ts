"use server";
import {createClient} from "@/lib/supabase/server";
import {readCurrentAccount} from "@/lib/auth/account";
import {redirect} from "next/navigation";
import {revalidatePath} from "next/cache";
export async function animeExceptionalAction(form:FormData){
 const op=String(form.get("operation")??"");
 const p:Record<string,string>={};
 for(const k of ["key","staff","evidence","expires_at","id","evidence_hash","amount_minor","reason"]){const v=form.get(k);if(typeof v==="string")p[k]=v.trim();}
 let result="error";
 try{
  const c=await createClient();const {data,error}=await c.auth.getUser();
  if(error||!data.user||data.user.is_anonymous||!data.user.email_confirmed_at||(await readCurrentAccount(c))?.role!=="executive")throw Error("not authorized");
  if(!["delegate_reviewer","authorize_refund","decline_refund","approve_termination","decline_termination"].includes(op))throw Error("invalid operation");
  if(p.expires_at)p.expires_at=p.expires_at+":00+08:00";
  if(op==="authorize_refund"&&(!/^\d{1,18}$/.test(p.amount_minor??"")||BigInt(p.amount_minor)<=BigInt(0)))throw Error("invalid amount");
  if(op==="delegate_reviewer"&&!/^[0-9a-f-]{36}$/i.test(p.staff??""))throw Error("invalid staff identity");
  const r=await c.rpc("hq_anime_exceptional_command",{p_action:op,p_data:p});
  if(r.error)throw r.error;
  result=op==="delegate_reviewer"?"delegated":op==="authorize_refund"?"approved":op==="decline_refund"?"declined":"termination";
 }catch{}
 revalidatePath("/account/procurement/anime/exceptions");revalidatePath("/account/procurement/anime");revalidatePath("/account/connections");
 redirect("/account/procurement/anime/exceptions?result="+result);
}
