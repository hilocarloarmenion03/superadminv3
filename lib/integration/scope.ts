import type {AccountRole} from "@/lib/site";
export const integrationRoles: AccountRole[] = ["executive","technical_administrator"];
export const canOperateIntegration=(role:AccountRole)=>integrationRoles.includes(role);
export const peerNames={
  "manga-v3-classroom": "MangaLightNovel",
  "anime-v3-classroom": "Anime",
  "merch-v3-classroom": "Merchandise"
} as const;
