# software-templates

Golden-path templates for the [developer portal](https://github.com/atkaridarshan-org/backstage). A template is a form in the portal's **Create** page that sets up a new service the way the platform expects, so a team starts with working CI, a signed image, a deployment and docs.

Owned by `platform-team` and shared by every project in `atkaridarshan-org`.

## Templates

| Template | Creates |
|---|---|
| [New Node.js service](templates/nodejs-service) | A public repo with a small HTTP service, tests, Dockerfile, CI, docs and `catalog-info.yaml`; a pull request on `platform-gitops` that deploys it to dev; an entry in the catalog |

## New Node.js service

```mermaid
flowchart LR
  form[Form in the portal] --> repo[New repo]
  repo --> pr[Pull request on platform-gitops]
  pr --> catalog[Catalog entry]
  catalog --> manual[Steps for people]
```

The form asks for the project, a name, a description and whether the service gets a public address. Everything else follows from the org's conventions: the repo is `<project>-<name>`, the owner is `<project>-team`, and the image, the Helm release and the catalog entry have the same name as the repo.

Some steps are left to people, and the result page lists them:

1. `platform-team` adds the image to `infra-live/registry` and applies that stack. Until then the new repo's first `publish` job fails, because it has nowhere to push.
2. Re-run that failed job. The deployment pull request already names the image it builds.
3. Allow traffic to the service in the project's network policies.
4. Merge the deployment pull request.
5. `platform-team` adds the image to the project's file in `platform/delivery/` in `platform-gitops`. Kargo updates only the images listed there, so until then dev stays on the first build.

Only dev is set up. Staging and prod run releases, so they are added after the first `vX.Y.Z` tag.

A project must exist first: a `System` with `type: project` in the catalog, a GitHub team `<project>-team`, and its namespaces and Argo CD project in `platform-gitops`.

## What is here

| Path | Holds |
|---|---|
| `templates/all.yaml` | The list of templates the portal loads |
| `templates/<name>/template.yaml` | The form and the steps |
| `templates/<name>/service/` | The new repo's files |
| `templates/<name>/gitops/` | The files added to `platform-gitops` |
| `scripts/test.sh` | Fills in the templates with sample values and checks the result |

In the files, `${{ values.name }}` is replaced when the template runs. The registry and the platform's domain come from the portal's settings, because this repo is public.

## Change a template

```bash
scripts/test.sh           # needs git, node, helm, yq and actionlint
scripts/test.sh --image   # also builds the service's image, as CI does
```

The script does not run the form or the steps. To try those without creating anything, open **Create**, then the menu, then **Manage Templates** in the portal and load the folder into the template editor, which does a dry run.

A merged change is live in the portal within a few minutes. It affects new services only, never existing ones.

To add a template, create its folder and list it in `templates/all.yaml`.

## Decisions

See [docs/adr](docs/adr).
