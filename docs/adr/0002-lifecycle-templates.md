# 0002: Templates for the rest of a service's life

- Status: accepted
- Date: 2026-12-22
- Deciders: platform-team

## Context

Creating a service was a form, but bringing it to staging and prod, or removing it, meant editing several files in two repos by hand. Forgetting one leaves a service that is never updated, or an unused image repository that can still be pushed to.

## Decision

**Two more templates:** "Add an environment" and "Retire a service". Both only open pull requests, so the normal review decides, and any member of a project's team can start one.

**A new environment copies the one before it.** Settings that were added since the service was created come along. Asking for them again in the form would lose some.

**A version must be released before it can be deployed.** The cluster refuses an image it cannot verify, so a missing one leaves an environment without pods and no hint in the portal. The template checks for the GitHub release, because CI creates it only after the image.

**Retiring removes every environment at once.** Leaving a service in one environment is a one-folder change and needs no template.

**Nothing is deleted by a template.** Images, databases and repos cannot be brought back, so people remove them, following a list.

## Consequences

- The copied settings can be wrong for prod, such as one replica. The pull request says what to look at.
- Both rely on one folder per service and environment, and on one file per image and pipeline. Services set up differently, such as the Bookstore backend and frontend with their shared pipeline, must be changed by hand.

## Later additions

"Change environment variables" follows the same rules: it only opens a pull request, and any member of a project's team can start one.

"Add an environment" also asks for environment variables that differ. It still copies all others, so none is lost.
