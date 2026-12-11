export const site = {
  "slug": "headquarters",
  "name": "Headquarters",
  "projectRef": "zoaubnvmlsqkbtuzpuci",
  "accent": "#173f72",
  "background": "#eef3f8",
  "roles": {
    "executive": "Executive",
    "technical_administrator": "Technical Administrator"
  }
} as const;
export type AccountRole = keyof typeof site.roles;
export function isRole(value: unknown): value is AccountRole {
  return typeof value === "string" && Object.hasOwn(site.roles, value);
}
