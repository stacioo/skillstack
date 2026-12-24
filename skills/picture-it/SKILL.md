---
name: picture-it
description: >-
  Turn what is being discussed in the current conversation into a diagram that
  shows how the pieces relate: GitHub repos and workflows, IAM roles + policies
  + trust relationships, Kubernetes components, request/traffic flows, service
  interactions. Produces Mermaid source the user can paste into markdown, and
  renders it in the chat when a rendering tool is available. Use ONLY when the
  user explicitly asks: "/picture-it", "picture it", "diagram this", "draw
  this", "show me a diagram", "visualise this". Do not trigger on its own or
  offer diagrams unprompted. For ERD/design-doc figures in the Autobots house
  style, use the erd-diagrams skill instead.
---

# picture-it

Replace a wall of text with one diagram that answers one question.

## 1. Decide what the diagram answers

State the question in one line before drawing, e.g. "Which principals can
assume role X, and what can they then reach?". If the user's ask could mean
two quite different diagrams, ask one short question. Otherwise pick the most
useful reading and say which one you chose.

## 2. Gather the facts

- Start from the conversation: everything already said, pasted or read.
- Fill gaps with **read-only** lookups only: reading repo files, `gh api` GET,
  `kubectl get`/`describe`, `aws ... describe-*/get-*/list-*` (with the
  `Auditor-*` profile). Never create, change or delete anything to draw a
  diagram.
- Keep track of what is verified vs inferred. Draw inferred edges dashed
  (`-.->`) and list them under **Unverified**.
- If a fact is unknown and cannot be looked up, leave it out or show it as a
  `?` node. Do not invent names, ARNs or connections.

## 3. Pick the diagram type

| Subject | Mermaid type | Notes |
|---|---|---|
| Things and how they connect (repos, infra, k8s objects) | `flowchart LR` | Subgraphs for boundaries |
| Who calls whom, in what order (auth flows, requests) | `sequenceDiagram` | One lifeline per component |
| IAM: principal, role, trust, policy, resource | `flowchart LR` | Pattern below |
| Lifecycle / states (rollout, cert issuance) | `stateDiagram-v2` | |
| Data model / tables | `erDiagram` | |

### IAM pattern

```mermaid
flowchart LR
  subgraph acctA["Account A (caller)"]
    P["Principal<br/>(pod SA / user / role)"]
  end
  subgraph acctB["Account B"]
    R["IAM role"]
    T["Trust policy"]
    Pol["Permission policy"]
    Res[("Resource")]
  end
  P -- "sts:AssumeRole" --> R
  T -- "allows" --> P
  R --- T
  Pol -- "attached to" --> R
  R -- "s3:GetObject" --> Res
```

### Kubernetes pattern

Subgraph per cluster, then per namespace. Show the traffic path left to right
(ingress/gateway → Service → Deployment/Pods) and config edges (ConfigMap,
Secret, ServiceAccount → IAM role) as dashed or labelled differently from
traffic edges.

## 4. Drawing rules

- **≤ ~15 nodes.** If it needs more, draw an overview plus one detail
  diagram per area, not one giant diagram. Tell the user when the limit is exceeded.
- **Label every edge** with a verb or action (`deploys`, `assumes`,
  `routes /api`, `reads`).
- **Subgraphs for real boundaries:** AWS account, region, cluster, namespace,
  VPC, GitHub org/repo.
- **Use real names** from the conversation (repo, role, namespace names).
- **Keep it GitHub-renderable:** quote labels containing `()[]{}:/` or
  spaces, e.g. `A["paas-eks (prod)"]`; use `<br/>` for line breaks; never use
  `end` as a node id; no `click`, themes, or `%%{init}%%` blocks.
- Node shapes: `[( )]` for data stores, `[ ]` for components, `(( ))` for
  external actors. Keep the shape meaning consistent within a diagram.

## 5. Output

**The Mermaid source is the single source of truth.** Write it completely
first. The rendered drawing is a view of that source, not a second diagram.

In this order:

1. **The question** the diagram answers (one line).
2. **Rendered diagram** when a tool that renders diagrams or SVG inline in the
   chat is available (for example a `show_widget`/visualize tool). Draw it
   from the finished Mermaid source:
   - If the tool can run Mermaid itself (for example an HTML widget that loads
     mermaid.js), render the exact Mermaid source. Prefer this.
   - Otherwise draw it by hand with exactly the same nodes, edges, edge labels
     and subgraphs: nothing added, dropped, renamed or moved to another edge.
     Before sending, compare the two lists of nodes and edges one by one.
   If no such tool exists, skip this step; the Mermaid block is the output.
3. **Mermaid source** in a ```` ```mermaid ```` fenced block, ready to paste.
   If `mmdc` is installed, render it to a scratch file first to check the
   syntax; fix any error before showing it.
4. **Unverified:** inferred edges or assumptions, if any. Do not skip this section; explicitly list assumptions.
5. **Sources:** where the facts came from (conversation, file paths, commands
   run), one line each.

No essay around it. The diagram replaces the explanation; add at most two
sentences of commentary.

## 6. Before it leaves the chat

When the user asks to save the diagram to a file, put it in a PR, or share it,
first list any sensitive identifiers in it (AWS account IDs, ARNs, internal
hostnames, cluster names, IPs) and ask whether to keep or redact them. Redact
with readable placeholders such as `<prod-account>`.

## 7. Iterate

Expect follow-ups like "zoom into X", "add the trust side", "flip to a
sequence diagram". Change only what was asked, in the Mermaid source first,
then re-render the drawing from it and re-output the full Mermaid block so it
stays copy-pasteable.
