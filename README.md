# software-templates

Golden-path templates for the [developer portal](https://github.com/atkaridarshan-org/backstage). A template is a form in the portal's **Create** page that sets up a new service the way the platform expects, so a team starts with working CI, a signed image, a deployment and docs.

Owned by `platform-team` and shared by every project in `atkaridarshan-org`.

## Templates

| Template | Creates |
|---|---|
| [New project](templates/new-project) | Pull requests that set up a project: its namespaces, Argo CD and Kargo projects and network rules in `platform-gitops`, and its catalog entry in `.github` |
| [New Node.js service](templates/nodejs-service) | A public repo with a small HTTP service, tests, Dockerfile, CI, docs, an API description and `catalog-info.yaml`; pull requests that add its image repository to `infra-live` and deploy it to dev through `platform-gitops`; an entry in the catalog |
| [Change environment variables](templates/change-env) | A pull request that adds, changes or removes environment variables of a service in one environment |
| [Add an environment](templates/add-environment) | A pull request that brings a service to staging or prod, with the settings of the environment before it |
| [Retire a service](templates/retire-service) | Pull requests that remove a service from every environment and take away its image repository |

## New Node.js service

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/new-service-dark.svg">
  <img src="docs/images/new-service-light.svg" alt="One form in the portal creates a repo with code, CI and docs, opens pull requests on infra-live and platform-gitops, and adds the service to the catalog. The first CI run fails, because the image has no place yet. Then people do three steps in order: platform-team merges the infra-live pull request and applies it, someone runs CI again, and someone merges the platform-gitops pull request. Argo CD then starts the service in dev." width="100%">
</picture>

A project must exist first. **New project** sets one up; see below.

The form asks for the project, a name, a description, whether the service gets a public address and under which name, and its environment variables. Everything else follows from the org's conventions: the repo is `<project>-<name>`, the owner is `<project>-team`, and the image, the Helm release and the catalog entry have the same name as the repo.

Some steps are left to people, and the result page lists them:

1. `platform-team` merges the pull request on `infra-live` and applies the `registry` stack. Until then the new repo's first `publish` job fails, because it has nowhere to push.
2. Re-run that failed job. The deployment pull request already names the image it builds.
3. Merge the deployment pull request. From then on, Kargo deploys every merge to `main`, and every release of the shared chart, to dev.

Only dev is set up. Staging and prod run releases, so they are added after the first `vX.Y.Z` tag, with **Add an environment**. It stops if the version has no GitHub release yet, which CI creates once the image is published.

## New project

Create the project's GitHub team first, because the template stops when the portal does not know `<project>-team`. It then opens two pull requests. `platform-team` merges the one on `platform-gitops`, gives Kargo its Git credentials, and merges the one on `.github` last, because that one makes the other templates offer the project. `docs/add-a-project.md` in `platform-gitops` explains every step.

## Change environment variables

Changes only the variables that are listed, in one environment, and works for every service in `platform-gitops`. Merging the pull request restarts the service with the new values. The pull request says who asked for it.

Values are stored in Git, so the form refuses names that end in `PASSWORD`, `PASSWD`, `PASS`, `SECRET`, `TOKEN`, `KEY` or `CREDENTIALS`. It cannot recognise a secret under another name. Those belong in a Kubernetes Secret.

## Add an environment

Staging copies the settings of dev, and prod those of staging. The form also takes environment variables that should have another value there. The version, the public address and the Kargo pipeline are set for the new environment. The name in the address stays: `<name>-dev.<platform domain>` becomes `<name>-staging`, and in prod only `<name>`. Secrets are never in Git, so they must be created in the new namespace first.

It is for services with their own Kargo pipeline, as created by the template above. The Bookstore backend and frontend share one and already run everywhere.

## Retire a service

Opens two pull requests and changes nothing by itself. The first stops the service, the second removes its image repository once the images are deleted. Archiving the repo and unregistering the service in the portal are left to people. A database is not touched.

## What is here

| Path | Holds |
|---|---|
| `templates/all.yaml` | The list of templates the portal loads |
| `templates/<name>/template.yaml` | The form and the steps |
| `templates/<name>/service/` | The new repo's files |
| `templates/<name>/gitops/`, `delivery/` | The files added to `platform-gitops`. Those of `new-project` are copies of Bookstore's, so change both |
| `templates/<name>/registry/` | The file added to `infra-live` |
| `scripts/test.sh` | Fills in the templates with sample values and checks the result |

In the files, `${{ values.name }}` is replaced when the template runs. The registry and the platform's domain come from the portal's settings, because this repo is public.

## Change a template

```bash
scripts/test.sh           # needs git, node, helm, yq and actionlint
scripts/test.sh --image   # also builds the service's image, as CI does
```

Six steps, `github:repo:subject`, `github:release:check`, `yaml:update`, `yaml:env`, `file:insert` and `file:replace`, are defined in the `backstage` repo. The script does not run the form or the steps. To try those without creating anything, open **Create**, then the menu, then **Manage Templates** in the portal and load the folder into the template editor, which does a dry run.

A merged change is live in the portal within a few minutes. It affects later runs only, never existing services.

To add a template, create its folder and list it in `templates/all.yaml`.

## Decisions

See [docs/adr](docs/adr).
