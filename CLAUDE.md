# Crowdmap

Collaborative mindmapping: PHP (Slim) API with an Angular frontend in `frontend/`. Switched off for now.

Checks before a PR: `vendor/bin/phpunit tests`. CI doesn't build the frontend: run `npx tsc -p tsconfig.app.json` and `npx ng build` in `frontend/`. Write the frontend lockfile with `npx npm@10.9.2`.
