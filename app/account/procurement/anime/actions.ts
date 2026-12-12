"use server";
import {createClient} from "@/lib/supabase/server";
import {readCurrentAccount} from "@/lib/auth/account";
import {redirect} from "next/navigation";
import {revalidatePath} from "next/cache";
export async function animeAuthorityAction(form:FormData){
 const op=String(form.get("operation")??"");
 const p:Record<string,string>={};
 for(const k of ["key","label","amount","valid_from","valid_to","id","budget_id","evidence_hash","version","expires_at","findings"]){const v=form.get(k);if(typeof v==="string")p[k]=v.trim();}
 let result="error";
 try{
 const c=await createClient();const {data,error}=await c.auth.getUser();
 if(error||!data.user||data.user.is_anonymous||!data.user.email_confirmed_at||(await readCurrentAccount(c))?.role!=="executive")throw Error("not authorized");
 if(op==="create_budget"){const m=/^(\d{1,10})(?:\.(\d{1,2}))?$/.exec(p.amount??"");if(!m)throw Error("invalid amount");p.amount_minor=String(Number(m[1])*100+Number((m[2]??"").padEnd(2,"0")));}
 else if(op!=="decline_intent"&&(op!=="authorize_intent"||form.get("reviewed")!=="yes"))throw Error("invalid operation");
 for(const k of ["valid_from","valid_to","expires_at"])if(p[k])p[k]=p[k]+":00+08:00";
 const r=op==="decline_intent"?await c.rpc("hq_anime_decline",{p_intent:p.id,p_hash:p.evidence_hash,p_findings:p.findings}):await c.rpc("hq_anime_authority_command",{p_action:op,p_data:p});if(!r.error)result=op==="create_budget"?"budget":op==="decline_intent"?"declined":"authorized";
 }catch{}
 revalidatePath("/account/procurement/anime");revalidatePath("/account/connections");redirect("/account/procurement/anime?result="+result);
}
