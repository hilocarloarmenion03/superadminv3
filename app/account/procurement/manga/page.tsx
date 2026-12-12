import Link from "next/link";
import {redirect} from "next/navigation";
import {randomUUID} from "node:crypto";
import {getCurrentAccount} from "@/lib/auth/account";
import {createClient} from "@/lib/supabase/server";
import {mangaAuthorityAction} from "./actions";
export const dynamic="force-dynamic";
type Budget={id:string;label:string;limit_minor:number;reserved_minor:number;bound_minor:number;available_minor:number;valid_from:string;valid_to:string};
type Line={publication_id:string;title:string;format:string;edition:string;language:string;scope:string;quantity:string;method:string;amount_minor:string;advance_minor:string;holder:string;evidence:string;delivery:string;due_trigger:string;rights?:{territory:string;rights_start:string;rights_end:string;promotion:boolean;restrictions:string}};
type Request={id:string;source_intent:string;source_inquiry_id:string;quote_revision:number;version:number;supplier_role:string;medium:string;amount_minor:number;evidence_hash:string;quote_valid_until:string;payload:{terms:string;lines:Line[];payment_schedule:{trigger:string;advance_by_line:string[]}};received_at:string;hold_id:string|null;state:string|null;expires_at:string|null;terminal:unknown;no_grant_reason:string|null};
const money=(n:number|string)=>new Intl.NumberFormat("en-PH",{style:"currency",currency:"PHP"}).format(Number(n)/100);
const date=(v:string)=>new Date(v).toLocaleString("en-PH",{timeZone:"Asia/Manila"});
export default async function MangaAuthority({searchParams}:{searchParams:Promise<{result?:string}>}){
 const a=await getCurrentAccount();if(!a||a.role!=="executive")redirect("/account");
 const c=await createClient(true);const {data,error}=await c.rpc("hq_manga_authority_workspace");const status=(await searchParams).result;
 const budgets=(data?.budgets??[]) as Budget[],requests=(data?.requests??[]) as Request[];
 return <main className="account-frame space-y-4">
  <Link href="/account/procurement" className="text-sm underline">Back to procurement</Link>
  <h1 className="text-2xl font-semibold">MangaLightNovel acquisition authority</h1>
  <p className="text-sm text-neutral-600">Review the exact mutually agreed Publisher quotation. Only an Executive-approved MangaLightNovel budget can reserve the requested amount. Authorization is single-use and does not itself create the department commitment.</p>
  {status&&<p role="status" className="management-card">{status==="budget"?"MangaLightNovel budget recorded.":status==="authorized"?"Exact acquisition authority reserved; grant delivery is pending.":status==="declined"?"No-grant decision recorded; delivery is pending.":"Unable to complete the operation. Refresh and review the current request."}</p>}
  {error?<p role="alert" className="management-card">Unable to load MangaLightNovel authority.</p>:<>
   <section className="management-card space-y-3"><h2 className="font-semibold">MangaLightNovel budgets</h2>
    <details><summary className="cursor-pointer font-medium">Create approved budget</summary><form action={mangaAuthorityAction} className="space-y-3 pt-3">
     <input type="hidden" name="operation" value="create_budget"/><input type="hidden" name="key" value={randomUUID()}/>
     <label className="block text-sm">Purpose<input name="label" required maxLength={150} className="field mt-1"/></label>
     <label className="block text-sm">Limit (₱)<input name="amount" type="number" min="0.01" step="0.01" required className="field mt-1"/></label>
     <label className="block text-sm">Valid from (Manila)<input name="valid_from" type="datetime-local" required className="field mt-1"/></label>
     <label className="block text-sm">Valid until (Manila)<input name="valid_to" type="datetime-local" required className="field mt-1"/></label>
     <button className="primary-button">Approve budget</button>
    </form></details>
    {!budgets.length?<p className="text-sm">No approved MangaLightNovel budgets.</p>:budgets.map(b=><article key={b.id} className="border-t pt-3 space-y-1"><h3 className="font-medium">{b.label}</h3><p className="text-sm">{date(b.valid_from)} – {date(b.valid_to)}</p><p className="text-sm">Limit {money(b.limit_minor)} · Available {money(b.available_minor)}</p><p className="text-sm">Reserved {money(b.reserved_minor)} · Bound {money(b.bound_minor)}</p></article>)}
   </section>
   <section className="management-card space-y-4"><h2 className="font-semibold">Publisher acquisition requests</h2>
    {!requests.length&&<p className="text-sm">No MangaLightNovel Publisher requests received.</p>}
    {requests.map(r=><article key={r.id} className="border-t pt-3 space-y-2">
     <h3 className="font-semibold">{money(r.amount_minor)} · {r.medium==="digital"?"Digital license":"Finished physical books"}</h3>
     <p className="text-sm">Inquiry {r.source_inquiry_id.slice(0,8)} · Quote revision {r.quote_revision} · Received {date(r.received_at)}</p>
     <p className="text-sm">{r.no_grant_reason?"Declined without grant":r.state==="bound"?"Department commitment reconciled":r.state==="released"?"Authorization released":r.hold_id?"Reserved · awaiting department outcome":"Awaiting Executive decision"}</p>
     <p className="text-sm">Quote valid until {date(r.quote_valid_until)}</p>
     <details><summary className="cursor-pointer text-sm font-medium">Exact title, edition, rights and delivery scope</summary>
      {r.payload.lines.map((line,i)=><div key={line.publication_id} className="border-t pt-2 mt-2 text-sm space-y-1">
       <p className="font-medium">{line.title} · {line.format} · {line.edition} · {line.language}</p>
       <p>{line.scope} · Quantity {line.quantity} · {line.method==="fixed"?"Fixed compensation":"Per accepted unit"}</p>
       <p>Line amount {money(line.method==="per_accepted_unit"?Number(line.amount_minor)*Number(line.quantity):line.amount_minor)} · Advance {money(line.advance_minor)}</p>
       <p>Source {line.holder} · {line.evidence}</p>
       {line.rights&&<p>Rights: {line.rights.territory} · {line.rights.rights_start} to {line.rights.rights_end} · Promotion {line.rights.promotion?"permitted":"not permitted"} · {line.rights.restrictions}</p>}
       <p>Delivery: {line.delivery} · Payment trigger: {line.due_trigger}</p>
      </div>)}
      <p className="text-sm mt-2 whitespace-pre-wrap">Agreed terms: {r.payload.terms}</p>
      <p className="text-xs break-all mt-2">Supplier {r.payload.lines[0]?.holder} · Evidence hash {r.evidence_hash}</p>
     </details>
     {r.expires_at&&<p className="text-sm">Authority expires {date(r.expires_at)}. Expiry alone does not release a reservation.</p>}
     {!r.hold_id&&!r.no_grant_reason&&Date.parse(r.quote_valid_until)>Date.now()&&<form action={mangaAuthorityAction} className="space-y-3">
      <input type="hidden" name="operation" value="authorize_intent"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={r.id}/><input type="hidden" name="version" value={r.version}/><input type="hidden" name="evidence_hash" value={r.evidence_hash}/>
      <label className="block text-sm">Approved MangaLightNovel budget<select name="budget_id" required className="field mt-1"><option value="">Choose budget</option>{budgets.filter(b=>Date.parse(b.valid_from)<=Date.now()&&Date.parse(b.valid_to)>Date.now()&&b.available_minor>=r.amount_minor).map(b=><option key={b.id} value={b.id}>{b.label} · {money(b.available_minor)}</option>)}</select></label>
      <label className="block text-sm">Grant expiry (Manila)<input name="expires_at" type="datetime-local" required className="field mt-1"/></label>
      <label className="flex gap-2 text-sm"><input type="checkbox" name="reviewed" value="yes" required/>I reviewed the exact mutually agreed quotation, rights evidence, delivery scope and compensation terms.</label>
      <button className="primary-button">Authorize exact acquisition</button>
     </form>}
     {!r.hold_id&&!r.no_grant_reason&&<form action={mangaAuthorityAction} className="space-y-2 border-t pt-2">
      <input type="hidden" name="operation" value="decline_intent"/><input type="hidden" name="key" value={randomUUID()}/><input type="hidden" name="id" value={r.id}/><input type="hidden" name="evidence_hash" value={r.evidence_hash}/>
      <label className="block text-sm">Reason for declining<textarea name="findings" required maxLength={4000} className="field mt-1"/></label>
      <button className="secondary-button">Decline exact request</button>
     </form>}
    </article>)}
   </section>
  </>}
  <Link className="secondary-button inline-flex" href="/account/connections">System connections</Link>
 </main>;
}
