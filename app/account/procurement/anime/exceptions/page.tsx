import Link from "next/link";
import {redirect} from "next/navigation";
import {randomUUID} from "node:crypto";
import {getCurrentAccount} from "@/lib/auth/account";
import {createClient} from "@/lib/supabase/server";
import {animeExceptionalAction} from "./actions";
export const dynamic="force-dynamic";
type Refund={id:string;request:{proposal_id:string;case_id:string;bill_id:string;charge_id:string;amount_minor:string;currency:string;evidence_hash:string;proposer:string;reviewer:string;delegation_id:string};amount_minor:string;evidence_hash:string;delegation_id:string;received_at:string;decision:string|null;decision_evidence:string|null;decided_at:string|null;expires_at:string|null;authority_id:string|null;terminal:{disposition:string}|null;terminal_at:string|null};
type Delegation={id:string;staff_key:string;evidence:string;valid_until:string;granted_at:string;revoked_at:string|null};
type Termination={id:string;hold_id:string;request_payload:{evidence_hash:string;evidence:{commitment_id:string;original_minor:string;surviving_minor:string;release_minor:string;currency:string;reason:string;proposer:string;accepted:{line_no:number;amount_minor:number;delivery_id:string;inspection_id:string}[];remaining:{line_no:number;amount_minor:number}[]}};received_at:string;decision:string|null;decision_evidence:string|null;decided_at:string|null;expires_at:string|null;outcome:string|null;original_minor:string|null;surviving_minor:string|null;released_minor:string|null};
const money=(value:number|string)=>{const n=BigInt(value);const hundred=BigInt(100);const whole=n/hundred;const cents=(n%hundred).toString().padStart(2,"0");return `${new Intl.NumberFormat("en-PH",{style:"currency",currency:"PHP",maximumFractionDigits:0}).format(whole)}.${cents}`;};
const date=(v:string)=>new Date(v).toLocaleString("en-PH",{timeZone:"Asia/Manila"});
export default async function AnimeExceptions({searchParams}:{searchParams:Promise<{result?:string}>}){
 const a=await getCurrentAccount();if(!a||a.role!=="executive")redirect("/account");
 const c=await createClient(true);const {data,error}=await c.rpc("hq_anime_exceptional_workspace");
 const result=(await searchParams).result;
 const delegations=(data?.refund_delegations??[]) as Delegation[];
 const refunds=(data?.refund_requests??[]) as Refund[];
 const terminations=(data?.termination_requests??[]) as Termination[];
 return <main className="account-frame space-y-4">
  <Link className="text-sm underline" href="/account/procurement/anime">Anime acquisition authority</Link>
  <h1 className="text-2xl font-semibold">Anime exceptional authority</h1>
  {result&&<p role="status" className="management-card">{result==="delegated"?"Reviewer delegation queued.":result==="approved"?"Exact refund authority queued.":result==="declined"?"Refund decline queued.":result==="termination"?"Termination decision queued.":"Action failed; refresh and verify the current evidence."}</p>}
  {error?<p role="alert">Unable to load Anime exceptional authority. Refresh to retry.</p>:<>
   <section className="management-card space-y-3">
    <h2 className="font-semibold">Independent refund reviewer delegations</h2>
    <p className="text-sm">Delegate a verified Anime administrator before they assess a customer refund. The reviewer must be different from the refund proposer. Delegation is scoped by staff identity, qualification evidence and expiry.</p>
    <form action={animeExceptionalAction} className="grid gap-3 md:grid-cols-2">
     <input type="hidden" name="operation" value="delegate_reviewer"/><input type="hidden" name="key" value={randomUUID()}/>
     <label className="block text-sm">Anime administrator account ID<input name="staff" required className="field mt-1" placeholder="UUID from Anime account record"/></label>
     <label className="block text-sm">Valid until (Manila)<input name="expires_at" type="datetime-local" required className="field mt-1"/></label>
     <label className="block text-sm md:col-span-2">Qualification / delegation evidence<textarea name="evidence" required maxLength={1000} className="field mt-1" placeholder="Document the independent review qualification and authority scope."/></label>
     <button className="primary-button md:col-span-2">Delegate reviewer to Anime</button>
    </form>
    {delegations.length===0?<p className="text-sm">No Anime reviewer delegations recorded.</p>:<div className="space-y-2">{delegations.map(d=><article key={d.id} className="border-t pt-2 text-sm"><p className="font-medium">Reviewer {d.staff_key}</p><p>{d.evidence}</p><p>Valid until {date(d.valid_until)} · {d.revoked_at?"Revoked":new Date(d.valid_until).getTime()>Date.now()?"Active":"Expired"}</p><p className="text-xs break-all">Delegation {d.id}</p></article>)}</div>}
   </section>
   <section className="management-card space-y-3">
    <h2 className="font-semibold">Customer refund requests</h2>
    {refunds.length===0?<p className="text-sm">No Anime refund requests received.</p>:refunds.map(r=><article key={r.id} className="border-t pt-3 space-y-2">
     <h3 className="font-semibold">{money(r.amount_minor)} · {r.request.currency}</h3>
     <p className="text-sm">{r.decision==="approved"?(r.terminal? "Grant consumed / terminal recorded":"Approved — awaiting signed terminal"):r.decision==="declined"?"Declined": "Awaiting Executive decision"}</p>
     <p className="text-sm">Received {date(r.received_at)} · Reviewer {r.request.reviewer} · Proposer {r.request.proposer}</p>
     <details><summary className="cursor-pointer text-sm font-medium">Exact case and evidence scope</summary><div className="mt-2 space-y-1 text-xs break-all"><p>Case {r.request.case_id}</p><p>Bill {r.request.bill_id} · Charge {r.request.charge_id}</p><p>Proposal {r.id} · Delegation {r.delegation_id}</p><p>Evidence hash {r.evidence_hash}</p></div></details>
     {!r.decision&&<div className="grid gap-3 md:grid-cols-2">
      <form action={animeExceptionalAction} className="space-y-2"><input type="hidden" name="operation" value="authorize_refund"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={r.id}/><input type="hidden" name="evidence_hash" value={r.evidence_hash}/><input type="hidden" name="amount_minor" value={r.amount_minor}/><label className="block text-sm">Grant expires (Manila)<input name="expires_at" type="datetime-local" required className="field mt-1"/></label><label className="block text-sm">Executive approval reason<textarea name="reason" required maxLength={4000} className="field mt-1"/></label><button className="primary-button">Authorize exact refund</button></form>
      <form action={animeExceptionalAction} className="space-y-2"><input type="hidden" name="operation" value="decline_refund"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={r.id}/><input type="hidden" name="evidence_hash" value={r.evidence_hash}/><input type="hidden" name="amount_minor" value={r.amount_minor}/><label className="block text-sm">Reason for declining<textarea name="reason" required maxLength={4000} className="field mt-1"/></label><button className="secondary-button">Decline exact refund</button></form>
     </div>}
     {r.decision_evidence&&<p className="text-xs">Executive reason: {r.decision_evidence}</p>}
     {r.terminal&&<p className="text-sm">Department terminal: {r.terminal.disposition} · {r.terminal_at?date(r.terminal_at):""}</p>}
    </article>)}
   </section>
   <section className="management-card space-y-3">
    <h2 className="font-semibold">Mutually agreed supplier contract terminations</h2>
    {terminations.length===0?<p className="text-sm">No Anime termination requests received.</p>:terminations.map(t=>{const e=t.request_payload.evidence;return <article key={t.id} className="border-t pt-3 space-y-2">
     <h3 className="font-semibold">Release {money(e.release_minor)} · Retain {money(e.surviving_minor)}</h3>
     <p className="text-sm">{t.outcome==="effective"?"Effective — exposure partially released":t.outcome==="stale"?"Stale — source evidence changed or decision expired":t.outcome==="declined"?"Declined":t.decision?"Decision sent — awaiting Anime receipt":"Awaiting Executive decision"}</p>
     <p className="text-sm">Received {date(t.received_at)} · Commitment {e.commitment_id}</p>
     <details><summary className="cursor-pointer text-sm font-medium">Exact accepted / remaining scope and evidence</summary><div className="mt-2 space-y-2 text-sm"><p>{e.reason}</p><p>Original {money(e.original_minor)} · Surviving {money(e.surviving_minor)} · Release {money(e.release_minor)}</p><p>Accepted lines: {e.accepted.map(x=>x.line_no).join(", ")||"None"}</p><p>Remaining lines: {e.remaining.map(x=>x.line_no).join(", ")||"None"}</p><p className="text-xs break-all">Hold {t.hold_id} · Request {t.id} · Evidence {t.request_payload.evidence_hash}</p></div></details>
     {!t.decision&&<div className="grid gap-3 md:grid-cols-2">
      <form action={animeExceptionalAction} className="space-y-2"><input type="hidden" name="operation" value="approve_termination"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={t.id}/><input type="hidden" name="evidence_hash" value={t.request_payload.evidence_hash}/><label className="block text-sm">Decision expires (Manila)<input name="expires_at" type="datetime-local" required className="field mt-1"/></label><label className="block text-sm">Executive decision reason<textarea name="reason" required maxLength={4000} className="field mt-1"/></label><button className="primary-button">Approve exact termination</button></form>
      <form action={animeExceptionalAction} className="space-y-2"><input type="hidden" name="operation" value="decline_termination"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={t.id}/><input type="hidden" name="evidence_hash" value={t.request_payload.evidence_hash}/><label className="block text-sm">Decision expires (Manila)<input name="expires_at" type="datetime-local" required className="field mt-1"/></label><label className="block text-sm">Reason for declining<textarea name="reason" required maxLength={4000} className="field mt-1"/></label><button className="secondary-button">Decline exact termination</button></form>
     </div>}
     {t.decision_evidence&&<p className="text-xs">Executive reason: {t.decision_evidence}</p>}
     {t.released_minor!==null&&<p className="text-sm">Budget release reconciled: {money(t.released_minor)}.</p>}
    </article>})}
   </section>
  </>}
 </main>;
}
