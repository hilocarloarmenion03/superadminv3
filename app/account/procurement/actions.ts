"use server";
import {createClient} from "@/lib/supabase/server";
import {readCurrentAccount} from "@/lib/auth/account";
import {redirect} from "next/navigation";
import {revalidatePath} from "next/cache";
export async function procurementAction(form:FormData){
 const op=String(form.get("operation")??"");
 const p:Record<string,string>={};
 for(const k of ["key","label","amount","valid_from","valid_to","id","budget_id","evidence_hash","version","expires_at","evidence"]){const v=form.get(k);if(typeof v==="string")p[k]=v.trim();}
 let result="error";
 try{
 const c=await createClient();const {data,error}=await c.auth.getUser();
 if(error||!data.user||data.user.is_anonymous||!data.user.email_confirmed_at||(await readCurrentAccount(c))?.role!=="executive")throw Error("not authorized");
 if(op==="create_budget"){
 const m=/^(\d{1,10})(?:\.(\d{1,2}))?$/.exec(p.amount??"");if(!m)throw Error("invalid amount");
 p.amount_minor=String(Number(m[1])*100+Number((m[2]??"").padEnd(2,"0")));
 }else if(op==="revoke_standing"){if(!p.evidence)throw Error("reason required");}else if(!["authorize_intent","approve_standing","approve_termination","decline_termination"].includes(op)||form.get("reviewed")!=="yes")throw Error("invalid operation");
 for(const k of ["valid_from","valid_to","expires_at"])if(p[k])p[k]=p[k]+":00+08:00";
 const v=await c.rpc("hq_procurement_command",{p_action:op,p_data:p});if(!v.error)result=op==="create_budget"?"budget":op==="approve_standing"?"standing":op==="revoke_standing"?"revoked":"authorized";
 }catch{}
 revalidatePath("/account/procurement");revalidatePath("/account/connections");
 redirect("/account/procurement?result="+result);
}