# Jenkins Release Pipeline: Parallel Checks and Approval Gates

**Scenario:** you are the DevOps engineer for an online shop. Every change to the Shop API must
pass automated checks, be verified on staging, and be approved before it reaches production.

```
                 ┌─ Unit Tests ────┐
Checkout+Build ──┼─ Lint ──────────┼── Staging ── [QA sign-off] ── [Release approval] ── Production
                 └─ Security Scan ─┘    :5001         gate 1             gate 2            :5002
```

## Setup

You need Docker (Docker Desktop on Windows/Mac) and a GitHub account.

1. Push this folder to a **public** GitHub repo with a `main` branch.
2. Start Jenkins: `docker compose up -d --build`
3. Get the unlock password: `docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword`
4. Open http://localhost:8080 and paste it. Choose **Select plugins to install → None → Install**
   (the needed plugins are already in the image), then create your admin user.
5. **New Item → `shop-api` → Pipeline**. Under Pipeline choose **Pipeline script from SCM → Git**,
   enter your repo URL, and set the branch to `*/main`. Save, then **Build Now**.

## Demo

| # | Do this | What it shows |
|---|---------|---------------|
| 1 | Build, and watch **Quality Checks** | Three stages run at once |
| 2 | Open http://localhost:5001 at the QA gate | Orange staging page; production not touched |
| 3 | Approve both gates, open http://localhost:5002 | Green production page, same version; approver and ticket in the log |
| 4 | Build again, click **Abort** at gate 2 | Build is *Aborted*; production keeps the old version |
| 5 | In `app/main.py` change `>= 10` to `> 10`, push, build | Unit Tests fail, Lint and Security still report; nothing is deployed |

## Key ideas

- **Build once, promote the same image.** Production gets exactly the image QA tested.
- **`agent none` at the top.** A pipeline waiting for approval does not hold an executor.
- **Timeouts on gates.** A forgotten approval stops after 1 hour instead of waiting forever.
- **`submitter`.** Only the named user or group (or an admin) can approve production. A new Jenkins
  makes *every* logged-in user an admin, so this has no effect until you do exercise 4.
- **Rollback.** `deploy.sh` restores the previous version if the new one fails its health check.

## Student exercises

1. Add `sleep 20` to each parallel stage. How long does Quality Checks take, and why not 60 seconds?
2. Add `failFast true` above `parallel` and break Lint. What happens to the other stages?
3. Add a fourth parallel stage of your own.
4. Create two users, `developer` and `release-manager`. In **Manage Jenkins → Security →
   Authorization** choose **Matrix-based security**. Add your own admin user with
   **Overall/Administer** first (or you lock yourself out), then give the two users
   Overall/Read, Job/Read and Job/Build. Who can approve gate 2?

## Clean up

```
docker rm -f shop-api-staging shop-api-production
docker compose down -v
```
