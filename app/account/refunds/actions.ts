"use server";
import {createClient} from "@/lib/supabase/server";
import {readCurrentAccount} from "@/lib/auth/account";
import {redirect} from "next/navigation";
import {revalidatePath} from "next/cache";
export async function refundAction(form:FormData){
 const action=String(form.get("operation")??"");let result="error";
 try{
 const c=await createClient();const {data,error}=await c.auth.getUser();
 if(error||!data.user||data.user.is_anonymous||!data.user.email_confirmed_at||(await readCurrentAccount(c))?.role!=="executive")throw Error("Executive required");
 if(!["delegate_reviewer","authorize_refund","revoke_reviewer"].includes(action)||form.get("reviewed")!=="yes")throw Error("Review required");
 const p:Record<string,string>={};for(const k of ["key","staff","evidence","id","amount_minor","evidence_hash","expires_at"]){const v=form.get(k);if(typeof v==="string")p[k]=v.trim();}
 if(p.expires_at)p.expires_at+=":00+08:00";
 const res=await c.rpc("hq_refund_command",{p_action:action,p_data:p});if(!res.error)result="saved";
 }catch{}
 revalidatePath("/account/refunds");redirect("/account/refunds?result="+result);
}