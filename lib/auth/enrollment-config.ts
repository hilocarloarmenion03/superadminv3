import { site, type AccountRole } from "@/lib/site";
export const origin = "https://superadminv3-hilocarloarmenion03.vercel.app";
export const managerRole: AccountRole = "executive";
export const issuableRoles: AccountRole[] = ["technical_administrator"];
export const selfRoles: AccountRole[] = [];
export const canManage = (role: AccountRole) => role === managerRole;
export const recoveryCookie = "loxada-" + site.slug + "-recovery";
