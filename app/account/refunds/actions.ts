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
 if(!["delegate_reviewer","authorize_refund","revoke_reviewer","publish_routine_cancel","revoke_routine_cancel","publish_customer_terms"].includes(action)||form.get("reviewed")!=="yes")throw Error("Review required");
 const p:Record<string,unknown>={};for(const k of ["key","staff","evidence","id","amount_minor","evidence_hash","expires_at","window_minutes","public_terms","per_order","limit","customer_terms_id","routine_cancel_window","sales_allowed"]){const v=form.get(k);if(typeof v==="string")p[k]=v.trim();}
 if(action==="publish_customer_terms"){p.sections=Object.fromEntries(["cancellation","returns","replacements","refunds","delivery","warranty"].map(k=>[k,String(form.get(k)??"").trim()]));}
 if(action==="publish_routine_cancel"){for(const [name,target] of [["per_order","per_order_minor"],["limit","limit_minor"]]){const m=/^(\d{1,10})(?:\.(\d{1,2}))?$/.exec(String(p[name]??""));if(!m)throw Error("invalid amount");p[target]=String(Number(m[1])*100+Number((m[2]??"").padEnd(2,"0")));}}
 if(p.expires_at)p.expires_at=String(p.expires_at)+":00+08:00";
 const res=await c.rpc("hq_refund_command",{p_action:action,p_data:p});if(!res.error)result="saved";
 }catch{}
 revalidatePath("/account/refunds");redirect("/account/refunds?result="+result);
}