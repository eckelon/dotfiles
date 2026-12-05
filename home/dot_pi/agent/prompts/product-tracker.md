# product-tracker — GitHub Issues + Projects v2, via raw API

Stack prompt for the product-manager skill: mechanics of the GitHub board.
Load together with SKILL.md when the project's tracker is GitHub.

## Auth reality (do NOT skip)

The `gh project ...` subcommands refuse to run: their preflight demands
`read:org` + `read:discussion` scopes. The stored token already has
`project` + `repo` scopes — **enough for everything below via the raw
API**. Never ask the user for `gh auth refresh` for board work; call the
API directly:

```bash
gh api graphql -f query='...'          # GraphQL — project/field/item ops
gh api <REST-path> [-X POST|PATCH]     # REST — issues, repo-level things
```

Two REST dead-ends for USER-owned projects (verified 404 on 2026-08-29,
don't retry them): `POST /user/projectsV2` (create) and
`PATCH /user/projectsV2/{id}/fields/...` (option edit). Both are
GraphQL-only. REST `/user/projectsV2/{id}/...` paths that worked for the
Pump board may still 404 for user projects — when in doubt, GraphQL.

## CONFIG (per project)

- `REPO` — `owner/name` (e.g. `eckelon/finance-helper`)
- `OWNER_ID` — user node id, from `query{viewer{id}}` (e.g. `MDQ6VXNl...`)
- `PROJ_ID` — ProjectV2 node id (`PVT_...`), reused, never recreated blindly
- Lifecycle columns: `Ideas / Prepping / Ready / Taken / Done` on the
  built-in **Status** single-select field (options replaced once)

## Recipe (proven, finance-helper 2026-08-29)

0. Discover / verify state before creating anything:

```bash
gh api graphql -f query='query{viewer{login id projectsV2(first:10){nodes{id title url}}}}'
```

1. Create the project (GraphQL ONLY):

```bash
gh api graphql -f query='mutation($o:ID!,$t:String!){createProjectV2(input:{ownerId:$o,title:$t}){projectV2{id number url}}}' \
  -f o="$OWNER_ID" -f t="REPO — Product Board"
```

2. Get the built-in Status field id. Guard the parse: non-single-select
   fields serialize as `{}` in this projection.

```bash
gh api graphql -f query='query($p:ID!){node(id:$p){... on ProjectV2{fields(first:20){nodes{... on ProjectV2SingleSelectField{id name}}}}}}' -f p="$PROJ_ID"
```

3. Replace Status options with the lifecycle (one shot; old option ids
   die with the project's items, so only do this on a fresh/empty board).
   `color` AND `description` are REQUIRED on every option (description
   `""` is fine). Colors: `GRAY BLUE GREEN YELLOW ORANGE RED PINK PURPLE`.

```bash
gh api graphql -f query='mutation($f:ID!){updateProjectV2Field(input:{fieldId:$f,singleSelectOptions:[
  {name:"Ideas",color:GRAY,description:""},
  {name:"Prepping",color:YELLOW,description:""},
  {name:"Ready",color:GREEN,description:""},
  {name:"Taken",color:BLUE,description:""},
  {name:"Done",color:PURPLE,description:""}]}){projectV2Field{... on ProjectV2SingleSelectField{options{name id}}}}}' \
  -f f="$STATUS_FIELD"
```

   Capture the returned option ids (that response is the only place they
   come from; `Ready` here was `c865a8bf...`).

4. Create the issue with the DoR body (REST; body via file, never inline):

```bash
gh issue create -R "$REPO" --title "CARD-N: ..." --body-file /tmp/card-body.md --label "enhancement"
gh api "repos/$REPO/issues/1" -q .node_id        # issue node id (I_kwDO...)
```

5. Add the issue to the project + set its Status (GraphQL):

```bash
ITEM=$(gh api graphql -f query='mutation($p:ID!,$c:ID!){addProjectV2ItemById(input:{projectId:$p,contentId:$c}){item{id}}}' \
  -f p="$PROJ_ID" -f c="$NODE_ID" | python3 -c "import sys,json;print(json.load(sys.stdin)['data']['addProjectV2ItemById']['item']['id'])")
gh api graphql -f query='mutation($p:ID!,$i:ID!,$f:ID!,$o:String!){updateProjectV2ItemFieldValue(input:{projectId:$p,itemId:$i,fieldId:$f,value:{singleSelectOptionId:$o}}){projectV2Item{id}}}' \
  -f p="$PROJ_ID" -f i="$ITEM" -f f="$STATUS_FIELD" -f o="$READY_OPT"
```

6. Verify by re-querying (never trust the mutation alone):

```bash
gh api graphql -f query='query($p:ID!){node(id:$p){... on ProjectV2{title url items(first:10){nodes{content{... on Issue{title number}} fieldValues(first:8){nodes{... on ProjectV2ItemFieldSingleSelectValue{name field{... on ProjectV2SingleSelectField{name}}}}}}}}}}' -f p="$PROJ_ID"
```

## State moves (the lifecycle)

| Event | API move |
| --- | --- |
| Card prepped → Ready | `updateProjectV2ItemFieldValue` → `Ready` option |
| User takes the card | → `Taken` option (+ comment "taken by orchestrator") |
| Round closes | → `Done` option (+ closing comment with commit hash) |
| New idea | REST `POST /repos/$REPO/issues` + item-add, Status `Ideas` |

## Mirroring

`docs/product/board.md` mirrors this board (PM skill gate 6). After any
board change, update the mirror in the same turn and commit it. The
board file's header links the live project URL and the open card issues.
