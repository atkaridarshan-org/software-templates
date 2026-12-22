# 0001: What the Node.js service template does, and what it leaves to people

- Status: accepted
- Date: 2026-12-22
- Deciders: platform-team

## Context

A new service needs a repo, CI, an image repository, a deployment, network access and a catalog entry. These live in several repos with different owners. A template can do all of it or part of it.

## Decision

**Created directly:** the service's own repo and its catalog entry. Nothing depends on them yet.

**Proposed as pull requests:** the image repository in `infra-live`, and the deployment with its Kargo pipeline in `platform-gitops`. Their CI validates the files, and a person decides when the service goes live. Each is a new file, so two services never conflict.

**Left to people:** applying the `registry` stack, because it changes AWS access and runs from a workstation. The template explains it on its result page and in the pull requests.

**The deployment names the image of the first commit** (`main-<short sha>`), which CI builds once the registry entry exists. No second change is needed to start the service.

**The service has no dependencies.** Node's own HTTP server and test runner are enough to prove the path from commit to cluster. A framework in a template goes out of date and suits only some teams.

**Names are derived, not asked for.** Repo, image, Helm release, and catalog entry share one name, because the portal, CI and the push role all rely on that.

**The default branch is protected** with the same rule as the other repos: pull requests only, no approval required while the org has one member.

## Consequences

- The first CI run on `main` of every new repo has a failed `publish` job. The result page says so.
- Services created earlier do not get later template changes. Shared behaviour belongs in `ci-workflows` and the `service` chart, which they do pick up.
- If a step fails halfway, what was already created stays. Delete the new repo before trying again with the same name.
