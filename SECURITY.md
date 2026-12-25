# Security policy

## Supported versions

Only the latest release gets security fixes. Siteline is run by each business on its own server, so update the server and the apps to the newest release to get them.

## Reporting a vulnerability

Please don't report security problems in public issues, pull requests or discussions.

Report them privately through GitHub: open the repository's **Security** tab and choose **Report a vulnerability**. Only the maintainer can see the report.

Include what you can of:

- what the problem is and what someone could do with it
- the steps to reproduce it, or a proof of concept
- the version or commit, and the platform, you tested
- any idea for a fix

## What happens next

The report is confirmed, then investigated. If it's a real problem, a fix is prepared in a private advisory and released, and the advisory is published with credit to you, unless you'd rather stay anonymous.

## Scope

In scope: the Laravel server, the Flutter apps for every platform, and the Docker set-up in this repository.

Out of scope: problems in third-party services or dependencies (report those upstream), such as Firebase, OpenStreetMap or Nominatim, and set-ups changed from the documented one, such as a server exposed to the internet without HTTPS or with `APP_DEBUG=true` (see [Security](docs/operations.md#security)).
