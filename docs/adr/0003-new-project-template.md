# 0003: A template that sets up a project

- Status: accepted
- Date: 2026-12-22
- Deciders: platform-team

## Context

The service template needs a project to exist. Setting one up meant copying six pieces of configuration between files and renaming them by hand. A forgotten piece shows up late: without the network rule, for example, every request to the first service times out.

## Decision

**The template writes the files and opens pull requests.** Projects get cluster-wide resources, so `platform-team` reviews and merges them.

**A project gets files of its own where the tools allow it:** its namespaces, Argo CD project and Kargo project. Adding a file cannot break another project. The code owners, the gateway's list of namespaces and the catalog are single files, so the template inserts one entry there and stops if it does not find the place.

**The GitHub team is created by hand.** Creating it from the portal would need a GitHub App that may change the org's members, which is too much access for one step a year.

**The name is one word.** `<project>-<environment>` and `<project>-<service>` are then always unambiguous, and names the platform uses itself are refused.

## Consequences

- Kargo's Git credentials are still copied by hand, because Secrets never come from Git.
- The files are copies of Bookstore's. A change to the setup of all projects must be made in both places.
- A database is not included. It needs its own manifests.
