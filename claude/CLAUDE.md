# Personal global guidance

## External service connections — check work-command-center first

When a task requires connecting to an external service or API — e.g. Google
Analytics (GA4), Google Tag Manager, Jira/Confluence, BigCommerce, Hygraph,
Makeswift, Vercel, GitHub, SharePoint, Fabric, FullStory, Bing Webmaster Tools,
TFS, HubSpot, Optimizely, Miro — **first check whether a connection is already set up** in
`~/Documents/work-command-center/connections/` before creating new credentials,
service accounts, or auth flows.

- Read `~/Documents/work-command-center/README.md` and the relevant
  `connections/<service>.md` (or the `connections/` index) first. Existing auth
  (MCP connectors, 1Password-backed tokens via `op run --env-file=.env`, ADC,
  or REST helpers in `scripts/`) is very likely already wired there.
- This prevents duplicate credential setup (e.g. provisioning a new service
  account when a working connection already exists).
- Applies only when a task actually needs an external connection. Never copy
  credential values out of that repo into other repos.
