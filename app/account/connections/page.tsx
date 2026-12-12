import Link from "next/link";
import {redirect} from "next/navigation";
import {getCurrentAccount} from "@/lib/auth/account";
import {createClient} from "@/lib/supabase/server";
import {canOperateIntegration,peerNames} from "@/lib/integration/scope";
import ConnectionForm from "./connection-form";
export const dynamic="force-dynamic";
type Job={id:string;peer:string;operation:string;state:string;attempts:number;last_status:string|null;created_at:string;next_at:string};
type PeerStatus={peer:string;send_capabilities?:string[];receive_capabilities?:string[];worker_enabled?:boolean;last_ping_state?:string|null;last_ping_status?:string|null};
const names:Record<string,string>={
 ping:"Connection check","warehouse.event":"Warehouse transfer",
 "authority.intent":"Merchandise authorization request","authority.grant":"Merchandise authorization delivery","authority.terminal":"Merchandise authorization outcome",
 "anime.authority.intent":"Anime acquisition request","anime.authority.grant":"Anime acquisition authorization",
 "anime.authority.terminal":"Anime acquisition outcome","anime.authority.cancel":"Anime cancellation",
 "anime.authority.no_grant":"Anime acquisition decline / no-grant",
 "anime.refund.request":"Anime refund request","anime.refund.delegation":"Anime reviewer delegation",
 "anime.refund.grant":"Anime refund grant","anime.refund.no_grant":"Anime refund decline",
 "anime.refund.terminal":"Anime refund outcome","anime.termination.request":"Anime termination request",
 "anime.termination.decision":"Anime termination decision",
 "manga.authority.intent":"Manga Publisher acquisition request","manga.authority.grant":"Manga Publisher acquisition grant",
 "manga.authority.no_grant":"Manga Publisher no-grant","manga.authority.terminal":"Manga Publisher commitment outcome",
 "refund.request":"Refund review request","refund.grant":"Refund authorization",
 "refund.terminal":"Refund outcome","analytics.query":"Scoped analytics request"
};
const statuses:Record<string,string>={pending:"Waiting",inflight:"Awaiting response",done:"Completed",review:"Needs review"};
function capabilitySummary(items?:string[]){return items?.length?items.join(" · "):"none";}
export default async function Connections(){
 const a=await getCurrentAccount();if(!a||!canOperateIntegration(a.role))redirect("/account");
 const client=await createClient(true);const {data,error}=await client.rpc("integration_status");
 if(error)throw new Error("Unable to load connections");
 const jobs=(Array.isArray(data?.jobs)?data.jobs:[]) as Job[];
 const peers=(Array.isArray(data?.peers)?data.peers:[]) as PeerStatus[];
 return <main className="account-frame space-y-4"><Link href="/account" className="text-sm underline">Back to account</Link>
 <h1 className="text-xl font-semibold">System connections</h1>
 <section className="management-card space-y-3"><h2 className="font-semibold">Connected systems</h2>
 {peers.length===0?<p className="text-sm">No active peer credentials.</p>:peers.map(p=><div key={p.peer} className="management-row items-start">
 <div className="min-w-0 flex-1 space-y-1">
 <p className="font-medium">{peerNames[p.peer as keyof typeof peerNames]??"Unknown system"}</p>
 <p className="text-xs text-neutral-600">HQ → system: {capabilitySummary(p.send_capabilities)}</p>
 <p className="text-xs text-neutral-600">System → HQ: {capabilitySummary(p.receive_capabilities)}</p>
 <p className="text-xs text-neutral-600">HQ scheduled sender: {p.worker_enabled?"enabled":"not configured"} · Last check: {p.last_ping_state??"not checked"}{p.last_ping_status?" ("+p.last_ping_status+")":""}</p>
 </div><ConnectionForm peer={p.peer}/>
 </div>)}
 <ConnectionForm/>
 <p className="text-xs text-neutral-600">Manga Publisher requests are initiated from the MangaLightNovel department workflow; this Headquarters sender delivers Executive grants and no-grant decisions.</p>
 </section>
 <section className="management-card"><h2 className="font-semibold mb-3">Recent transfers</h2>
 {jobs.length===0?<p className="text-sm text-neutral-600">No transfers yet.</p>:jobs.map(j=><div className="management-row" key={j.id}><div><p className="text-sm font-semibold">{names[j.operation]??j.operation}</p><p className="text-sm text-neutral-600">{peerNames[j.peer as keyof typeof peerNames]??"Unknown system"} · {new Date(j.created_at).toLocaleString("en-PH",{timeZone:"Asia/Manila"})} · attempts {j.attempts}</p></div><span className="text-sm">{statuses[j.state]??j.state}{j.last_status?" · "+j.last_status:""}</span></div>)}</section>
 </main>;
}
